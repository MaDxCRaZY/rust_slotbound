import io, sys
p = r"D:\NativePort2\Slotbound\port\game\main.lua"
s = io.open(p, 'r', encoding='utf-8').read()

def rep(old, new, label, count=1):
    global s
    n = s.count(old)
    if n < count:
        print('MISS %s (found %d)' % (label, n))
        sys.exit(1)
    s = s.replace(old, new, count)
    print('OK   %s' % label)

# 1) Hide desktop-style cursor on Android (touch supplies its own targeting).
rep('''\tif not love.filesystem.getInfo(var_234_7) then
\t\tlove.mouse.setVisible(true)
\telse''',
'''\tif love.system and love.system.getOS and love.system.getOS() == "Android" then
\t\tlove.mouse.setVisible(false)
\telseif not love.filesystem.getInfo(var_234_7) then
\t\tlove.mouse.setVisible(true)
\telse''', 'hide custom cursor on Android')

# 2) Dynamic virtual height: fill any display aspect ratio without stretching.
rep('''\tif var_315_2 <= 0 or var_315_3 <= 0 then
\t\treturn false
\tend

\tlocal var_315_4 = ui.virtual.W''',
'''\tif var_315_2 <= 0 or var_315_3 <= 0 then
\t\treturn false
\tend

\t-- Android port: adapt the virtual canvas height to the native display
\t-- aspect ratio so the game fills the screen without distortion or crop.
\tif ui and ui.virtual and ui.virtual.W and ui.virtual.W > 0 then
\t\tlocal _targetH = math.floor(ui.virtual.W * var_315_3 / var_315_2 + 0.5)

\t\tif _targetH > 0 and math.abs(_targetH - (ui.virtual.H or 0)) >= 1 then
\t\t\tui.virtual.H = _targetH
\t\tend
\tend

\tlocal var_315_4 = ui.virtual.W''', 'dynamic virtual aspect ratio')

# 3) Touch swipe -> wheel scroll for the options / collection / ranking lists.
rep('function love.wheelmoved(arg_545_0, arg_545_1)',
'''local _portTouchScroll = { id = nil, y = 0, acc = 0 }

function love.touchpressed(id, x, y)
\tif _portTouchScroll.id == nil then
\t\t_portTouchScroll.id, _portTouchScroll.y, _portTouchScroll.acc = id, y, 0
\tend
end

function love.touchmoved(id, x, y, dx, dy)
\tif _portTouchScroll.id ~= id then
\t\treturn
\tend

\t_portTouchScroll.acc = _portTouchScroll.acc + (_portTouchScroll.y - y)

\tif math.abs(_portTouchScroll.acc) >= 36 then
\t\tlocal steps = math.floor(math.abs(_portTouchScroll.acc) / 36)
\t\tlocal dir = _portTouchScroll.acc > 0 and 1 or -1

\t\t_portTouchScroll.acc = _portTouchScroll.acc - dir * steps * 36

\t\tif love.wheelmoved then
\t\t\tfor _ = 1, steps do
\t\t\t\tlove.wheelmoved(0, dir)
\t\t\tend
\t\tend
\tend

\t_portTouchScroll.y = y
end

function love.touchreleased(id)
\tif _portTouchScroll.id == id then
\t\t_portTouchScroll.id = nil
\tend
end

function love.wheelmoved(arg_545_0, arg_545_1)''', 'touch swipe scrolling')

# 4) Remove desktop-only settings rows on Android.
rep('\treturn var_374_1\n',
'''\tif love and love.system and love.system.getOS and love.system.getOS() == "Android" then
\t\tlocal _filtered = {}

\t\tfor _, row in ipairs(var_374_1) do
\t\t\tif row.key ~= "displayMode" and row.key ~= "vsyncEnabled" and row.key ~= "windowScale" then
\t\t\t\t_filtered[#_filtered + 1] = row
\t\t\tend
\t\tend

\t\tvar_374_1 = _filtered
\tend

\treturn var_374_1
''', 'hide desktop-only options on Android')

io.open(p, 'w', encoding='utf-8', newline='\n').write(s)
print('patched', p)
