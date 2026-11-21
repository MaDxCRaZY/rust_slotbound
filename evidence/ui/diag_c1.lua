-- C1 functional probe (lead): font chain, print args, printf align, state restore.
local out = {}
local function check(name, cond, detail)
  out[#out + 1] = (cond and 'PASS ' or 'FAIL ') .. name .. (detail and (' | ' .. detail) or '')
end

-- 1. FileData shim
local fs = love.filesystem
check('newFileData exists', type(fs.newFileData) == 'function')
local fd = fs.newFileData('info face=t\n', 'src/data/font/Galmuri9W.fnt')
check('FileData getFilename', fd and fd:getFilename() == 'src/data/font/Galmuri9W.fnt')

-- 2. newFont(FileData) resolves to a real atlas handle with real widths
local f = love.graphics.newFont(fd)
check('FileData font handle ~= 0', f and tonumber(f.__sb_font) ~= 0,
  'handle=' .. tostring(f and f.__sb_font))
if f then
  local w100 = f:getWidth('100%')
  check('getWidth real (not #str*9=36)', w100 > 0 and w100 ~= 36, 'w(100%)=' .. tostring(w100))
  local lh = f:getHeight()
  check('getHeight = BMFont lineHeight 8', lh == 8, 'h=' .. tostring(lh))
  check('getLineHeight = 1', f:getLineHeight() == 1)
end

-- 3. print with scale/origin args reaches the capture queue
love.graphics.setCanvas(nil)
love.graphics.setColor(1, 0.5, 0.25, 0.9)
love.graphics.setFont(f)
love.graphics.print('MenuLabel', 40, 60, 0, 1.1, 1.1, 25, 0)
local q = rawget(_G, '')
-- drain via the draw recorder text queue? The renderer queue is C-side; verify
-- through the CSV command stream instead (print record present).
local csv = __sb_drain_draws()
check('print captured in CSV', csv:find('print,40,60') ~= nil, (csv:match('print,[^\n]*') or 'nil'))

-- 4. printf center alignment
love.graphics.setColor(1, 1, 1, 1)
love.graphics.printf('Centered', 100, 200, 200, 'center')
local csv2 = __sb_drain_draws()
local px = tonumber(csv2:match('print,([%-%d%.]+),200'))
-- width of 'Centered' at this font; expected x = 100 + floor((200-w)/2)
local w = f:getWidth('Centered')
local expected = 100 + math.floor((200 - w) * 0.5 + 0.5)
check('printf center aligns via real width', px == expected,
  'px=' .. tostring(px) .. ' expected=' .. tostring(expected) .. ' w=' .. tostring(w))

-- 5. printf left passes through
love.graphics.printf('Lefty', 10, 220, 200, 'left')
local csv3 = __sb_drain_draws()
check('printf left keeps x', csv3:find('print,10,220') ~= nil)

-- 6. newline splits into separate lines at line height
love.graphics.print('A\nB', 5, 5)
local csv4 = __sb_drain_draws()
local n = 0
for _ in csv4:gmatch('print,5,') do n = n + 1 end
check('newline -> two print records (8px apart)', n == 2, 'records=' .. n)

-- 7. push/pop restores colour+font
love.graphics.setFont(f)
local f0 = love.graphics.getFont()
love.graphics.push('all')
love.graphics.setColor(0, 0, 1, 1)
love.graphics.print('inside', 0, 0)
love.graphics.pop()
check('pop restores colour', __SB_CUR_COLOR and __SB_CUR_COLOR[1] == 1 and __SB_CUR_COLOR[3] == 1,
  tostring(__SB_CUR_COLOR and __SB_CUR_COLOR[1]))
check('pop restores font', love.graphics.getFont() == f0)

-- 8. text_fit no longer scrolls for short labels (the UI-01 fix end-state)
local ok, widgets = pcall(require, 'src.ui.widgets')
if ok and widgets and widgets.text_fit then
  local r = widgets.text_fit.fit('Max FPS', 100, f, {})
  check('text_fit fits short label', r and not r.scroll, 'scroll=' .. tostring(r and r.scroll)
    .. ' scale=' .. tostring(r and r.scale))
  local r2 = widgets.text_fit.fit('General SFX', 60, f, {})
  -- 60px may legitimately scroll or wrap depending on real width; report only
  out[#out + 1] = 'INFO text_fit(General SFX,60) scroll=' .. tostring(r2 and r2.scroll)
    .. ' scale=' .. tostring(r2 and r2.scale) .. ' width=' .. tostring(r2 and r2.width)
else
  out[#out + 1] = 'FAIL text_fit unavailable: ' .. tostring(widgets)
end

return table.concat(out, '\n')
