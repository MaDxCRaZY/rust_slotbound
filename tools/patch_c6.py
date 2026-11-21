import io
NL = chr(10)
p = 'render.rs'
lines = io.open(p, encoding='utf-8').read().split('\n')
start = next(i for i, l in enumerate(lines) if 'fn render_text(' in l)
end = None
for j in range(start + 1, len(lines)):
    if lines[j].strip() != '}':
        continue
    k = j + 1
    while k < len(lines) and lines[k].strip() == '':
        k += 1
    if k < len(lines) and lines[k].strip().startswith('fn draw('):
        end = j
        break
assert end is not None, 'render_text end not found'

new_fn = """        /// Rasterise ONE queued text draw INLINE at its print command (C6).
        /// `m` is the transform recorded at the print; glyphs land in the
        /// currently-bound framebuffer exactly where LÖVE would have drawn
        /// them, so the game's own canvas composites (scene -> master ->
        /// screen, main.lua:18473-18500) carry the text with every canvas
        /// scale/fade applied. This replaces both the Agent E
        /// `text_target_canvas()` default-framebuffer hack and the
        /// post-stream rasterisation that exempted text from canvas
        /// animations and drew it above all art.
        fn raster_text(&mut self, td: &TextDraw, m: Mat) {
            let font = {
                let store = font_store().lock().unwrap();
                let key = if store.fonts.contains_key(&td.font) {
                    td.font
                } else {
                    // Fall back to any loaded font when the capture could not
                    // map one; visible text beats silently dropped labels.
                    store.fonts.keys().copied().next().unwrap_or(0)
                };
                store.fonts.get(&key).cloned()
            };
            let Some(font) = font else { return; };
            let atlas_tex = {
                let h = font.atlas_handles.first().copied().unwrap_or(0);
                if h == 0 { 0 } else {
                    let store = texture_store().lock().unwrap();
                    store.textures.get(&h).map(|t| t.gl_tex).unwrap_or(0)
                }
            };
            if atlas_tex == 0 { return; }
            let (aw, ah) = (font.scale_w as f32, font.scale_h as f32);
            let mut pen_x = 0.0f32;
            // LÖVE print block transform: T(x,y) * R(rot) * S(sx,sy) * T(-ox,-oy),
            // then glyphs advance inside that block. Origin applies to the whole
            // text run (mainmenu.lua:911 centres labels with ox = rawTextW*0.5).
            let block = Mat::translate(td.x, td.y)
                .mul(if td.rot != 0.0 { Mat::rotate(td.rot) } else { Mat::identity() })
                .mul(if td.sx != 1.0 || td.sy != 1.0 { Mat::scale(td.sx, td.sy) } else { Mat::identity() })
                .mul(if td.ox != 0.0 || td.oy != 0.0 { Mat::translate(-td.ox, -td.oy) } else { Mat::identity() });
            let block_m = m.mul(block);
            for ch in td.text.chars() {
                let cp = ch as u32;
                if let Some(g) = font.glyphs.get(&cp) {
                    if g.width > 0 && g.height > 0 {
                        let gx = g.x as f32;
                        let gy = g.y as f32;
                        let uv = [
                            gx / aw,
                            1.0 - (gy + g.height as f32) / ah,
                            g.width as f32 / aw,
                            g.height as f32 / ah,
                        ];
                        let local = Mat::translate(pen_x + g.xoffset as f32,
                                                   g.yoffset as f32);
                        let gm = block_m.mul(local);
                        self.draw_glyph(g.width as f32, g.height as f32, atlas_tex,
                                        gm, td.color, uv);
                    }
                    pen_x += g.xadvance as f32;
                } else {
                    // Unknown glyph (e.g. an uncovered CJK codepoint): skip it
                    // but keep a plausible advance and report the count.
                    TEXT_UNKNOWN_GLYPHS.fetch_add(1, Ordering::Relaxed);
                    pen_x += font.size.max(1) as f32 * 0.6;
                }
            }
        }

        /// Drain captures whose print command never appeared in the parsed
        /// stream (recorder/parse mismatch would otherwise leak captures into
        /// the next frame). Mismatched counts are logged as a bug signal.
        fn drain_text_leftovers(&mut self) {
            let leftovers: Vec<TextDraw> = {
                let mut q = text_queue().lock().unwrap();
                std::mem::take(&mut *q)
            };
            if !leftovers.is_empty() && self.frame_no % 300 == 1 {
                eprintln!(
                    "render: frame {} drained {} text capture(s) without a matching print command",
                    self.frame_no, leftovers.len()
                );
            }
        }"""

lines[start:end] = new_fn.split('\n')
s = '\n'.join(lines)

# draw_frame: remove text_ctx accumulation + raster inline at print
old = """                let mut text_ctx: Vec<TextCtx> = Vec::new();"""
assert s.count(old) == 1
s = s.replace(old, """                // C6: text captures are rasterised inline at each print
                // command, into the canvas bound at that moment (see
                // raster_text). The queue is fully populated before the frame
                // runs: print_line records the CSV command and queues the
                // capture 1:1 during love.draw(), before __sb_drain_draws.
                let mut text_queue_missing = 0usize;""")

old = """                                "print" => {
                                    // The recorder only carries the string length; the
                                    // actual UTF-8 text is queued by `sb_text_capture`.
                                    // Remember the render state so glyphs land where
                                    // LÖVE's print would have drawn them.
                                    let _ = (payload, x, y, h);
                                    text_ctx.push(TextCtx {
                                        m: self.transform,
                                        canvas: self.bound_canvas,
                                    });
                                }"""
assert s.count(old) == 1
s = s.replace(old, """                                "print" => {
                                    // The recorder only carries the string length; the
                                    // actual UTF-8 text was queued by `sb_text_capture`
                                    // at the same call site. Rasterise it now, into
                                    // the bound canvas with the live transform.
                                    if let Ok(mut q) = text_queue().lock() {
                                        if q.is_empty() {
                                            text_queue_missing += 1;
                                        } else {
                                            let td = q.remove(0);
                                            self.raster_text(&td, self.transform);
                                        }
                                    }
                                }""")

old = """                // Dynamic LÖVE text (version, labels, credits) is rasterised after
                // the recorded command stream, using the captured print transforms.
                self.render_text(&text_ctx);"""
assert s.count(old) == 1
s = s.replace(old, """                // C6: anything still queued had no matching print command
                // (recorder/parse mismatch) — drain it so captures never leak
                // into the next frame, and report if that ever happens.
                if text_queue_missing > 0 && self.frame_no % 300 == 1 {
                    eprintln!(
                        "render: frame {} had {} print command(s) without a queued capture",
                        self.frame_no, text_queue_missing
                    );
                }
                self.drain_text_leftovers();""")

# remove the now-dead TextCtx struct + text_target_canvas helper
old = """    /// Transform + framebuffer in effect when a `print` command was recorded.
    #[derive(Clone, Copy)]
    struct TextCtx {
        m: Mat,
        canvas: u64,
    }

"""
assert s.count(old) == 1, 'TextCtx struct'
s = s.replace(old, "")

old = """/// Framebuffer that LÖVE text glyphs are presented to. The game composites its
/// two offscreen canvases (`scene` -> `master` -> default framebuffer) within
/// the same `love.draw()`, while the engine rasterises captured text AFTER
/// the whole recorded stream. Drawing into the print-time canvas therefore
/// wrote glyphs into an already-composited target and made every dynamic label
/// vanish (settings labels / menu credits); only text printed after the final
/// `setCanvas()` was visible. Always present text to the default framebuffer.
fn text_target_canvas(_print_canvas: u64) -> u64 {
    0
}

"""
if s.count(old) == 1:
    s = s.replace(old, "")
    print('text_target_canvas removed')
else:
    print('text_target_canvas anchor not found — check manually')

io.open(p, 'w', encoding='utf-8', newline=NL).write(s)
print('C6 patch applied')
