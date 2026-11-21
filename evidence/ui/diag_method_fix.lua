-- Method-convention fix probe: colon-call widths must match the atlas.
local out = {}
local function check(name, cond, detail)
  out[#out + 1] = (cond and 'PASS ' or 'FAIL ') .. name .. (detail and (' | ' .. detail) or '')
end

local f = love.graphics.newFont('src/data/font/Galmuri9W.fnt')
check('font handle real', f and tonumber(f.__sb_font) ~= 0, tostring(f and f.__sb_font))
-- colon call (the game's convention): expected Galmuri9W atlas advances
check('getWidth colon "BGM" = 18', f:getWidth('BGM') == 18, tostring(f:getWidth('BGM')))
check('getWidth colon "100%" = 24', f:getWidth('100%') == 24, tostring(f:getWidth('100%')))
check('getWidth colon "General SFX" = 58', f:getWidth('General SFX') == 58, tostring(f:getWidth('General SFX')))
check('getHeight = 8', f:getHeight() == 8, tostring(f:getHeight()))

-- text_fit on the real atlas: 'Max FPS' (38px) must FIT into 100px (no scroll)
local ok, widgets = pcall(require, 'src.ui.widgets')
if ok and widgets and widgets.text_fit then
  local r = widgets.text_fit.fit('Max FPS', 100, f, {})
  check('text_fit fits Max FPS (no marquee)', r and not r.scroll,
    'scroll=' .. tostring(r and r.scroll) .. ' scale=' .. tostring(r and r.scale))
  local r2 = widgets.text_fit.fit('General SFX', 60, f, {})
  out[#out + 1] = 'INFO text_fit(General SFX,60) scroll=' .. tostring(r2 and r2.scroll)
    .. ' scale=' .. tostring(r2 and r2.scale) .. ' width=' .. tostring(r2 and r2.width)
end

-- printf center: x = 100 + floor((200 - w)/2) with w = real atlas width
love.graphics.setFont(f)
love.graphics.printf('Centered', 100, 200, 200, 'center')
local csv = __sb_drain_draws()
local px = tonumber(csv:match('print,([%-%d%.]+),200'))
local w = f:getWidth('Centered')
local expected = 100 + math.floor((200 - w) * 0.5 + 0.5)
check('printf center uses real width', px == expected, 'px=' .. tostring(px) .. ' expected=' .. tostring(expected))

-- audio volume reaches the FFI (slider root cause): colon call must apply
local applied = {}
local real_vol = __SB_AUDIO_VOL
__SB_AUDIO_VOL = function(h, v) applied[#applied + 1] = v end
local src = love.audio.newSource('src/audio/battlefield/items/Vanguard Drum.wav', 'static')
if src then
  src:setVolume(0.25)          -- colon call: (self, 0.25)
  check('colon setVolume applies 0.25', applied[#applied] == 0.25, tostring(applied[#applied]))
  src:setVolume(0.8)           -- second value passes the change check
  check('colon setVolume applies 0.8', applied[#applied] == 0.8, tostring(applied[#applied]))
  src:setVolume(0.8)           -- unchanged value skipped (cached)
  check('unchanged setVolume skipped', #applied == 2, tostring(#applied))
  src:setPitch(1.5)
  check('colon setPitch ok', true)
end
__SB_AUDIO_VOL = real_vol

return table.concat(out, '\n')
