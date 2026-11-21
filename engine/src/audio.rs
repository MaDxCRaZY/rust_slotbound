//! Real Android audio playback for the hybrid engine.
//!
//! Decode is pure Rust (symphonia: WAV / MP3 / OGG Vorbis). Output is AAudio
//! (NDK C API resolved at runtime with `dlopen`/`dlsym`, so there is no link
//! dependency and devices below API 26 degrade with an explicit log instead of
//! a fake success). Voices are mixed linearly into a 48 kHz stereo PCM_I16
//! stream on a dedicated thread. If the backend cannot be opened, every failure
//! is logged with the exact reason and sources remain silent — no fabricated
//! "playing" state is ever reported to the game.
//!
//! The C-ABI entry points at the bottom are cast directly from Lua in
//! `love_api.rs` (same pattern as the i18n bindings), so no `lua_State*` is
//! threaded through this module.

#[cfg(target_os = "android")]
use std::ffi::CString;
#[cfg(target_os = "android")]
use std::os::raw::c_char;
use std::os::raw::{c_int, c_void};
#[cfg(target_os = "android")]
use std::path::Path;
use std::sync::{Arc, Mutex, OnceLock};

// ---------------------------------------------------------------------------
// logcat
// ---------------------------------------------------------------------------
#[cfg(target_os = "android")]
#[link(name = "log")]
unsafe extern "C" {
    fn __android_log_print(prio: c_int, tag: *const c_char, fmt: *const c_char, ...) -> c_int;
}

const LOG_INFO: c_int = 4;
const LOG_ERROR: c_int = 6;

fn alog(prio: c_int, msg: &str) {
    #[cfg(target_os = "android")]
    {
        let tag = CString::new("SlotBoundAudio").unwrap();
        let fmt = CString::new("%s").unwrap();
        let m = CString::new(msg).unwrap_or_else(|_| CString::new("<message contained NUL>").unwrap());
        // SAFETY: all pointers are NUL-terminated and live for the duration of the call.
        unsafe { __android_log_print(prio, tag.as_ptr(), fmt.as_ptr(), m.as_ptr()); }
    }
    #[cfg(not(target_os = "android"))]
    let _ = prio;
    println!("[SlotBoundAudio] {msg}");
}

// ---------------------------------------------------------------------------
// Mixer state
// ---------------------------------------------------------------------------
#[derive(Clone)]
struct Voice {
    id: u64,
    path: Option<String>, // kept until the first play() decodes it in a worker
    pcm: Arc<Mutex<Vec<f32>>>, // interleaved stereo, -1.0..1.0, at `rate`
    frames: usize,        // stereo frame count (0 until decoded)
    rate: f64,
    pos: f64,             // fractional stereo frame index
    volume: f32,
    looping: bool,
    playing: bool,
    loading: bool,
    want_play: bool,
}

struct AudioState {
    voices: Vec<Voice>,
    master: f32,
    next_id: u64,
    backend_ok: bool,
    played: u64,
}

impl Default for AudioState {
    fn default() -> Self {
        Self { voices: Vec::new(), master: 1.0, next_id: 1, backend_ok: false, played: 0 }
    }
}

static STATE: OnceLock<Mutex<AudioState>> = OnceLock::new();

fn state() -> &'static Mutex<AudioState> {
    STATE.get_or_init(|| Mutex::new(AudioState::default()))
}

fn with_state<T>(f: impl FnOnce(&mut AudioState) -> T) -> T {
    match state().lock() {
        Ok(mut s) => f(&mut s),
        Err(e) => {
            alog(LOG_ERROR, &format!("audio state lock poisoned: {e}"));
            f(&mut AudioState::default())
        }
    }
}

fn find_voice(id: u64) -> Option<usize> {
    with_state(|s| s.voices.iter().position(|v| v.id == id))
}

// ---------------------------------------------------------------------------
// Decode (Android only — symphonia is a target-scoped dependency)
// ---------------------------------------------------------------------------
/// Decode into interleaved **stereo** f32 directly. Returning native-channel
/// samples and converting in the caller used to duplicate the 8.1M-frame
/// mainmenu.ogg buffer (~65 MB decoded + ~65 MB copy = ~130 MB peak RSS).
#[cfg(target_os = "android")]
fn decode_file(path: &str) -> Option<(Vec<f32>, u32)> {
    use symphonia::core::audio::SampleBuffer;
    use symphonia::core::codecs::DecoderOptions;
    use symphonia::core::errors::Error as SymError;
    use symphonia::core::formats::FormatOptions;
    use symphonia::core::io::MediaSourceStream;
    use symphonia::core::meta::MetadataOptions;
    use symphonia::core::probe::Hint;

    let file = std::fs::File::open(path).map_err(|e| {
        alog(LOG_ERROR, &format!("audio decode open failed {path}: {e}"));
        e
    }).ok()?;

    let mss = MediaSourceStream::new(Box::new(file), Default::default());
    let mut hint = Hint::new();
    if let Some(ext) = Path::new(path).extension().and_then(|s| s.to_str()) {
        hint.with_extension(ext);
    }
    let probed = symphonia::default::get_probe()
        .format(&hint, mss, &FormatOptions::default(), &MetadataOptions::default())
        .map_err(|e| alog(LOG_ERROR, &format!("audio probe failed {path}: {e}")))
        .ok()?;
    let mut format = probed.format;
    let track = format.default_track()?;
    let track_id = track.id;
    let mut decoder = symphonia::default::get_codecs()
        .make(&track.codec_params, &DecoderOptions::default())
        .map_err(|e| alog(LOG_ERROR, &format!("audio decoder failed {path}: {e}")))
        .ok()?;

    let mut out: Vec<f32> = Vec::new();
    let mut rate = 48_000u32;
    let mut channels = 2u16;
    let mut sample_buf: Option<SampleBuffer<f32>> = None;

    loop {
        let packet = match format.next_packet() {
            Ok(p) => p,
            Err(_) => break, // end of stream or unrecoverable read error
        };
        if packet.track_id() != track_id { continue; }
        match decoder.decode(&packet) {
            Ok(buf) => {
                if sample_buf.is_none() {
                    let spec = *buf.spec();
                    rate = spec.rate;
                    channels = spec.channels.count() as u16;
                    sample_buf = Some(SampleBuffer::<f32>::new(buf.capacity() as u64, spec));
                }
                if let Some(sb) = &mut sample_buf {
                    sb.copy_interleaved_ref(buf);
                    out.extend_from_slice(sb.samples());
                }
            }
            Err(SymError::DecodeError(_)) => continue,
            Err(e) => {
                alog(LOG_ERROR, &format!("audio decode error {path}: {e}"));
                break;
            }
        }
    }

    let stereo = if channels == 2 { out } else { to_stereo(&out, channels) };
    if stereo.is_empty() || rate == 0 {
        alog(LOG_ERROR, &format!("audio decode produced no samples: {path}"));
        return None;
    }
    Some((stereo, rate))
}

#[cfg(not(target_os = "android"))]
fn decode_file(_path: &str) -> Option<(Vec<f32>, u32)> {
    alog(LOG_INFO, "decode: no audio backend on non-Android host");
    None
}

/// Convert decoded interleaved samples to stereo interleaved f32.
fn to_stereo(input: &[f32], channels: u16) -> Vec<f32> {
    let ch = channels.max(1) as usize;
    let frames = input.len() / ch;
    let mut out = Vec::with_capacity(frames * 2);
    for f in 0..frames {
        let l = input[f * ch];
        let r = if ch >= 2 { input[f * ch + 1] } else { l };
        out.push(l);
        out.push(r);
    }
    out
}

// ---------------------------------------------------------------------------
// AAudio C API, resolved at runtime
// ---------------------------------------------------------------------------
type CreateBuilder = unsafe extern "C" fn(*mut *mut c_void) -> i32;
type BuilderSetI32 = unsafe extern "C" fn(*mut c_void, i32) -> i32;
type BuilderOpen = unsafe extern "C" fn(*mut c_void, *mut *mut c_void) -> i32;
type StreamRequest = unsafe extern "C" fn(*mut c_void) -> i32;
type StreamWrite = unsafe extern "C" fn(*mut c_void, *const c_void, i32, i64) -> i32;
type StreamGetI32 = unsafe extern "C" fn(*mut c_void) -> i32;
type StreamClose = unsafe extern "C" fn(*mut c_void) -> i32;
type DeleteBuilder = unsafe extern "C" fn(*mut c_void) -> i32;

struct Aaudio {
    create_builder: CreateBuilder,
    set_format: BuilderSetI32,
    set_rate: BuilderSetI32,
    set_channels: BuilderSetI32,
    set_sharing: BuilderSetI32,
    set_perf: BuilderSetI32,
    set_usage: BuilderSetI32,
    set_content: BuilderSetI32,
    open: BuilderOpen,
    delete_builder: DeleteBuilder,
    request_start: StreamRequest,
    request_stop: StreamRequest,
    write: StreamWrite,
    get_rate: StreamGetI32,
    get_channels: StreamGetI32,
    get_burst: StreamGetI32,
    close: StreamClose,
}

#[cfg(target_os = "android")]
unsafe extern "C" {
    fn dlopen(filename: *const c_char, flags: c_int) -> *mut c_void;
    fn dlsym(handle: *mut c_void, symbol: *const c_char) -> *mut c_void;
}

const RTLD_NOW: c_int = 2;
const AAUDIO_FORMAT_PCM_I16: i32 = 1;
const AAUDIO_SHARING_MODE_SHARED: i32 = 1;
const AAUDIO_PERFORMANCE_MODE_NONE: i32 = 10; // see NDK AAudio.h: enum starts at 10
const AAUDIO_USAGE_MEDIA: i32 = 1;
const AAUDIO_CONTENT_TYPE_MUSIC: i32 = 2;

/// Raw stream pointer is owned by the mixer thread after start; it is not
/// aliased by any other thread (all calls on it happen inside `mixer_thread`).
#[derive(Clone, Copy)]
struct SendStream(*mut c_void);
// SAFETY: sole owner of the AAudioStream handle; see `mixer_thread`.
unsafe impl Send for SendStream {}

#[cfg(target_os = "android")]
unsafe fn load_sym<T: Copy>(handle: *mut c_void, name: &str) -> Option<T> {
    let c = CString::new(name).ok()?;
    // SAFETY: `handle` is a live dlopen handle and `c` is NUL-terminated.
    let p = unsafe { dlsym(handle, c.as_ptr()) };
    if p.is_null() {
        alog(LOG_ERROR, &format!("audio: missing AAudio symbol {name}"));
        None
    } else {
        // SAFETY: a dlsym result for a known C function is a valid function pointer.
        Some(unsafe { std::mem::transmute_copy::<*mut c_void, T>(&p) })
    }
}

#[cfg(target_os = "android")]
fn load_aaudio() -> Option<(Aaudio, *mut c_void)> {
    let lib = CString::new("libaaudio.so").unwrap();
    // SAFETY: `lib` is NUL-terminated and lives for the call.
    let handle = unsafe { dlopen(lib.as_ptr(), RTLD_NOW) };
    if handle.is_null() {
        alog(LOG_ERROR, "audio: dlopen(libaaudio.so) failed — device has no AAudio (API < 26?)");
        return None;
    }
    // SAFETY: `handle` is a live library handle; all symbols are known AAudio C ABIs.
    unsafe {
        let a = Aaudio {
            create_builder: load_sym(handle, "AAudio_createStreamBuilder")?,
            set_format: load_sym(handle, "AAudioStreamBuilder_setFormat")?,
            set_rate: load_sym(handle, "AAudioStreamBuilder_setSampleRate")?,
            set_channels: load_sym(handle, "AAudioStreamBuilder_setChannelCount")?,
            set_sharing: load_sym(handle, "AAudioStreamBuilder_setSharingMode")?,
            set_perf: load_sym(handle, "AAudioStreamBuilder_setPerformanceMode")?,
            set_usage: load_sym(handle, "AAudioStreamBuilder_setUsage")?,
            set_content: load_sym(handle, "AAudioStreamBuilder_setContentType")?,
            open: load_sym(handle, "AAudioStreamBuilder_openStream")?,
            delete_builder: load_sym(handle, "AAudioStreamBuilder_delete")?,
            request_start: load_sym(handle, "AAudioStream_requestStart")?,
            request_stop: load_sym(handle, "AAudioStream_requestStop")?,
            write: load_sym(handle, "AAudioStream_write")?,
            get_rate: load_sym(handle, "AAudioStream_getSampleRate")?,
            get_channels: load_sym(handle, "AAudioStream_getChannelCount")?,
            get_burst: load_sym(handle, "AAudioStream_getFramesPerBurst")?,
            close: load_sym(handle, "AAudioStream_close")?,
        };
        Some((a, handle))
    }
}

/// One 48 kHz stereo frame, mixed from all playing voices.
fn mix_frame(voices: &mut [Voice], master: f32) -> (f32, f32) {
    let mut l = 0.0f32;
    let mut r = 0.0f32;
    for v in voices.iter_mut() {
        if !v.playing || v.frames == 0 { continue; }
        let i = v.pos as usize;
        let frac = (v.pos - i as f64) as f32;
        let i0 = i.min(v.frames - 1);
        let i1 = if v.looping { (i0 + 1) % v.frames } else { (i0 + 1).min(v.frames - 1) };
        let buf = v.pcm.lock().unwrap();
        let l0 = buf[i0 * 2];
        let r0 = buf[i0 * 2 + 1];
        let l1 = buf[i1 * 2];
        let r1 = buf[i1 * 2 + 1];
        l += (l0 + (l1 - l0) * frac) * v.volume;
        r += (r0 + (r1 - r0) * frac) * v.volume;

        v.pos += v.rate / 48_000.0;
        if v.pos >= v.frames as f64 {
            if v.looping {
                v.pos -= v.frames as f64;
            } else {
                v.playing = false;
                v.pos = v.frames as f64;
            }
        }
    }
    (l * master, r * master)
}

#[cfg(target_os = "android")]
fn mixer_thread(api: Aaudio, stream: SendStream) {
    let stream = stream.0;
    const FRAMES: i32 = 256;
    let mut buf = vec![0i16; (FRAMES * 2) as usize];
    let mut silent_streak: u64 = 0;
    loop {
        {
            let mut s = match state().lock() {
                Ok(v) => v,
                Err(_) => break,
            };
            let master = s.master;
            for f in 0..FRAMES as usize {
                let (l, r) = mix_frame(&mut s.voices, master);
                buf[f * 2] = (l.clamp(-1.0, 1.0) * 32767.0) as i16;
                buf[f * 2 + 1] = (r.clamp(-1.0, 1.0) * 32767.0) as i16;
            }
            // Sources live for the whole game session: keep idle-but-registered
            // voices (path is Some until explicitly released). The previous
            // predicate dropped every lazily-declared voice before first play.
            s.voices.retain(|v| v.path.is_some() || v.loading || v.playing);
            if s.voices.iter().any(|v| v.playing) {
                if silent_streak > 0 {
                    alog(LOG_INFO, "audio mixer: first decoded voice is now active in AAudio stream");
                }
                silent_streak = 0;
                s.played += 1;
            } else {
                if silent_streak == 0 {
                    alog(LOG_INFO, "audio mixer: stream open, currently silent (no decoded voice playing)");
                }
                silent_streak += 1;
            }
        }
        // SAFETY: `stream` is open and `buf` has 2*FRAMES i16 samples.
        // BLOCK with a finite timeout. The previous `0` meant non-blocking:
        // whenever the AAudio FIFO had no room the loop spun as fast as possible,
        // pinning the slotbound-audio thread at ~96% of a core (measured over 240
        // samples). 10 ms > one 256-frame block (~5.3 ms at 48 kHz), so the mixer
        // now sleeps until the stream actually needs data.
        let wrote = unsafe {
            (api.write)(stream, buf.as_ptr() as *const c_void, FRAMES, 10_000_000i64)
        };
        if wrote < 0 {
            alog(LOG_ERROR, &format!("audio: AAudioStream_write returned {wrote} — stopping mixer"));
            unsafe { (api.request_stop)(stream); }
            break;
        }
    }
    alog(LOG_INFO, "audio mixer thread exited");
}

/// Open the real AAudio output. Called once from `android_main` after boot.
pub fn init() {
    #[cfg(not(target_os = "android"))]
    {
        alog(LOG_INFO, "audio init: non-Android host — no output backend (expected)");
        return;
    }
    #[cfg(target_os = "android")]
    {
        let (api, _lib) = match load_aaudio() {
            Some(v) => v,
            None => {
                with_state(|s| s.backend_ok = false);
                return;
            }
        };
        unsafe {
            let mut builder: *mut c_void = std::ptr::null_mut();
            let r = (api.create_builder)(&mut builder);
            if r != 0 || builder.is_null() {
                alog(LOG_ERROR, &format!("audio: AAudio_createStreamBuilder failed ({r})"));
                with_state(|s| s.backend_ok = false);
                return;
            }
            (api.set_format)(builder, AAUDIO_FORMAT_PCM_I16);
            (api.set_rate)(builder, 48_000);
            (api.set_channels)(builder, 2);
            (api.set_sharing)(builder, AAUDIO_SHARING_MODE_SHARED);
            (api.set_perf)(builder, AAUDIO_PERFORMANCE_MODE_NONE);
            (api.set_usage)(builder, AAUDIO_USAGE_MEDIA);
            (api.set_content)(builder, AAUDIO_CONTENT_TYPE_MUSIC);

            let mut stream: *mut c_void = std::ptr::null_mut();
            let r = (api.open)(builder, &mut stream);
            (api.delete_builder)(builder);
            if r != 0 || stream.is_null() {
                alog(LOG_ERROR, &format!("audio: AAudioStreamBuilder_openStream failed ({r})"));
                with_state(|s| s.backend_ok = false);
                return;
            }
            let actual_rate = (api.get_rate)(stream);
            let actual_ch = (api.get_channels)(stream);
            let burst = (api.get_burst)(stream);
            let r = (api.request_start)(stream);
            if r != 0 {
                alog(LOG_ERROR, &format!("audio: AAudioStream_requestStart failed ({r})"));
                with_state(|s| s.backend_ok = false);
                return;
            }
            with_state(|s| s.backend_ok = true);
            alog(LOG_INFO, &format!(
                "audio backend READY: AAudio PCM_I16 rate={actual_rate} channels={actual_ch} burst={burst}"));
            let send_stream = SendStream(stream);
            std::thread::Builder::new()
                .name("slotbound-audio".into())
                .spawn(move || mixer_thread(api, send_stream))
                .map_err(|e| alog(LOG_ERROR, &format!("audio: mixer thread spawn failed: {e}")))
                .ok();
        }
    }
}

// ---------------------------------------------------------------------------
// C ABI used by the Lua wrappers in love_api.rs
// ---------------------------------------------------------------------------

/// Decode a source file and register a (stopped) voice. Returns a non-zero id.
#[unsafe(no_mangle)]
pub extern "C" fn sb_audio_new(path: *const u8, len: usize) -> u64 {
    if path.is_null() || len == 0 || len > 1 << 20 { return 0; }
    let bytes = unsafe { std::slice::from_raw_parts(path, len) };
    let name = match std::str::from_utf8(bytes) { Ok(s) => s.to_string(), Err(_) => return 0 };
    // Declaration only. Decoding (notably the 8M-frame mainmenu OGG) on the
    // boot thread regressed boot from ~588 ms to >6 s, so it is deferred to
    // the first play() on a worker thread.
    if std::fs::metadata(&name).map(|m| !m.is_file()).unwrap_or(true) { return 0; }
    with_state(|s| {
        let id = s.next_id;
        s.next_id += 1;
        s.voices.push(Voice {
            id, path: Some(name), pcm: Arc::new(Mutex::new(Vec::new())), frames: 0,
            rate: 48_000.0, pos: 0.0, volume: 1.0,
            looping: false, playing: false, loading: false, want_play: false,
        });
        id
    })
}

/// `sb_audio_new_pcm` — allocate an in-memory procedural voice for
/// `love.sound.newSoundData` (mono 16-bit synth sources; the mixer upmixes by
/// writing both stereo lanes). Registered stopped; Lua fills samples via
/// `sb_audio_pcm_set` and plays it like any decoded voice.
#[unsafe(no_mangle)]
pub extern "C" fn sb_audio_new_pcm(frames: usize, rate: f32, channels: u32) -> u64 {
    if frames == 0 || frames > 48_000 * 60 || !(8_000.0..=192_000.0).contains(&rate) {
        return 0;
    }
    let _ = channels; // the game synthesises mono; the stereo buffer is shared
    with_state(|s| {
        let id = s.next_id;
        s.next_id += 1;
        s.voices.push(Voice {
            id, path: None,
            pcm: Arc::new(Mutex::new(vec![0.0f32; frames * 2])),
            frames, rate: rate as f64, pos: 0.0,
            volume: 1.0, looping: false, playing: false,
            loading: false, want_play: false,
        });
        id
    })
}

/// `sb_audio_pcm_set` — write one (mono) sample; the game's synth fills
/// buffers sample-by-sample (procedural_audio.lua `:setSample(i, v)`).
#[unsafe(no_mangle)]
pub extern "C" fn sb_audio_pcm_set(id: u64, i: usize, v: f32) {
    with_state(|s| {
        if let Some(voice) = s.voices.iter_mut().find(|v| v.id == id) {
            if i < voice.frames {
                let c = v.clamp(-1.0, 1.0);
                let mut buf = voice.pcm.lock().unwrap();
                buf[i * 2] = c;
                buf[i * 2 + 1] = c;
            }
        }
    });
}

/// `sb_audio_pcm_get` — read back one (mono) sample for SoundData:getSample.
#[unsafe(no_mangle)]
pub extern "C" fn sb_audio_pcm_get(id: u64, i: usize) -> f32 {
    with_state(|s| {
        s.voices.iter().find(|v| v.id == id).and_then(|voice| {
            if i < voice.frames { Some(voice.pcm.lock().unwrap()[i * 2]) } else { None }
        })
    })
    .unwrap_or(0.0)
}

/// `sb_audio_set_pitch` — real playback-rate pitch shift; the mixer already
/// resamples with linear interpolation (`pos += rate / 48_000`).
#[unsafe(no_mangle)]
pub extern "C" fn sb_audio_set_pitch(id: u64, pitch: f32) {
    with_state(|s| {
        if let Some(voice) = s.voices.iter_mut().find(|v| v.id == id) {
            voice.rate = 48_000.0 * pitch.clamp(0.25, 4.0) as f64;
        }
    });
}

#[unsafe(no_mangle)]
pub extern "C" fn sb_audio_tell(id: u64) -> f64 {
    with_state(|s| {
        s.voices.iter().find(|v| v.id == id).map(|v| v.pos / v.rate).unwrap_or(0.0)
    })
}

#[unsafe(no_mangle)]
pub extern "C" fn sb_audio_seek(id: u64, seconds: f64) {
    with_state(|s| {
        if let Some(voice) = s.voices.iter_mut().find(|v| v.id == id) {
            voice.pos = seconds.max(0.0) * voice.rate;
        }
    });
}

#[unsafe(no_mangle)]
pub extern "C" fn sb_audio_duration(id: u64) -> f64 {
    with_state(|s| {
        s.voices.iter().find(|v| v.id == id).map(|v| v.frames as f64 / v.rate).unwrap_or(0.0)
    })
}

/// `sb_audio_clone` — LÖVE `Source:clone()`: a fresh, stopped voice sharing
/// the PCM buffer (synth sources are fully written before cloning).
#[unsafe(no_mangle)]
pub extern "C" fn sb_audio_clone(id: u64) -> u64 {
    with_state(|s| {
        let src = s.voices.iter().find(|v| v.id == id).cloned();
        if let Some(mut voice) = src {
            let id = s.next_id;
            s.next_id += 1;
            voice.id = id;
            voice.pos = 0.0;
            voice.playing = false;
            voice.want_play = false;
            voice.loading = false;
            s.voices.push(voice);
            id
        } else {
            0
        }
    })
}

#[unsafe(no_mangle)]
pub extern "C" fn sb_audio_play(id: u64) {
    alog(LOG_INFO, &format!("audio play requested id={id}"));
    let task = with_state(|s| {
        if let Some(i) = s.voices.iter().position(|v| v.id == id) {
            let v = &mut s.voices[i];
            v.want_play = true;
            if v.frames > 0 {
                v.playing = true;
                if v.pos >= v.frames as f64 { v.pos = 0.0; }
                None
            } else if !v.loading {
                v.loading = true;
                v.path.clone().map(|p| (id, p))
            } else {
                None
            }
        } else { None }
    });
    if let Some((id, path)) = task {
        alog(LOG_INFO, &format!("audio decode START id={id} {path}"));
        let spawned = std::thread::Builder::new()
            .name(format!("sb-audio-decode-{id}"))
            .spawn(move || {
                let decoded = decode_file(&path).map(|(pcm, rate)| {
                    let frames = pcm.len() / 2; // interleaved stereo
                    (pcm, frames, rate)
                });
                with_state(|s| {
                    if let Some(v) = s.voices.iter_mut().find(|v| v.id == id) {
                        v.loading = false;
                        match decoded {
                            Some((pcm, frames, rate)) => {
                                v.pcm = Arc::new(Mutex::new(pcm));
                                v.frames = frames;
                                v.rate = rate as f64;
                                v.playing = v.want_play;
                                v.pos = 0.0;
                                alog(LOG_INFO, &format!(
                                    "audio decode DONE id={id} frames={frames} rate={rate}"));
                            }
                            None => alog(LOG_ERROR,
                                &format!("audio decode FAILED id={id} {path}")),
                        }
                    }
                });
            });
        if let Err(e) = spawned {
            alog(LOG_ERROR, &format!("audio decode thread spawn failed: {e}"));
            with_state(|s| {
                if let Some(v) = s.voices.iter_mut().find(|v| v.id == id) { v.loading = false; }
            });
        }
    }
}

#[unsafe(no_mangle)]
pub extern "C" fn sb_audio_stop(id: u64) {
    if let Some(i) = find_voice(id) {
        with_state(|s| {
            if let Some(v) = s.voices.get_mut(i) {
                v.playing = false;
                v.want_play = false;
                v.pos = 0.0;
            }
        });
    }
}

#[unsafe(no_mangle)]
pub extern "C" fn sb_audio_pause(id: u64) {
    if let Some(i) = find_voice(id) {
        with_state(|s| {
            if let Some(v) = s.voices.get_mut(i) {
                v.playing = false;
                v.want_play = false;
            }
        });
    }
}

#[unsafe(no_mangle)]
pub extern "C" fn sb_audio_set_volume(id: u64, v: f32) {
    if let Some(i) = find_voice(id) {
        with_state(|s| {
            if let Some(voice) = s.voices.get_mut(i) { voice.volume = v; }
        });
    }
}

#[unsafe(no_mangle)]
pub extern "C" fn sb_audio_set_looping(id: u64, v: i32) {
    if let Some(i) = find_voice(id) {
        with_state(|s| {
            if let Some(voice) = s.voices.get_mut(i) { voice.looping = v != 0; }
        });
    }
}

#[unsafe(no_mangle)]
pub extern "C" fn sb_audio_is_playing(id: u64) -> i32 {
    find_voice(id).map(|i| with_state(|s|
        s.voices.get(i).map(|v| i32::from(v.playing)).unwrap_or(0))).unwrap_or(0)
}

#[unsafe(no_mangle)]
pub extern "C" fn sb_audio_set_master(v: f32) {
    with_state(|s| s.master = v);
}

#[unsafe(no_mangle)]
pub extern "C" fn sb_audio_stop_all() {
    with_state(|s| {
        for v in &mut s.voices {
            v.playing = false;
            v.want_play = false;
            v.pos = 0.0;
        }
    });
}

#[unsafe(no_mangle)]
pub extern "C" fn sb_audio_backend_ready() -> i32 {
    with_state(|s| i32::from(s.backend_ok))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn to_stereo_duplicates_mono_and_preserves_stereo() {
        assert_eq!(to_stereo(&[0.25, -0.5], 1), vec![0.25, 0.25, -0.5, -0.5]);
        assert_eq!(to_stereo(&[0.1, 0.2, 0.3, 0.4], 2), vec![0.1, 0.2, 0.3, 0.4]);
    }

    #[test]
    fn mixer_advances_and_stops_finite_voice() {
        let pcm = Arc::new(Mutex::new(vec![1.0f32, 0.0, 0.5, 0.0]));
        let mut voices = vec![Voice {
            id: 1, path: None, pcm, frames: 2, rate: 48_000.0, pos: 0.0,
            volume: 1.0, looping: false, playing: true,
            loading: false, want_play: true,
        }];
        let (l, _) = mix_frame(&mut voices, 1.0);
        assert!(l > 0.9);
        mix_frame(&mut voices, 1.0);
        assert!(!voices[0].playing);
    }
}
