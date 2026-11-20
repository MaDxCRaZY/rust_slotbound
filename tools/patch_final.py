import io, sys
p = r"D:\NativePort2\Slotbound\port\game\main.lua"
s = io.open(p, 'r', encoding='utf-8', errors='surrogateescape').read()

# Make synthesized wheel events land where the finger actually is.
old = '''\t_portTouchScroll.acc = _portTouchScroll.acc + (_portTouchScroll.y - y)

\tif math.abs(_portTouchScroll.acc) >= 36 then'''
new = '''\t_portTouchScroll.acc = _portTouchScroll.acc + (_portTouchScroll.y - y)

\tif love.mouse and love.mouse.setPosition then
\t\tpcall(love.mouse.setPosition, x, y)
\tend

\tif math.abs(_portTouchScroll.acc) >= 36 then'''
if old not in s:
    print('MISS touch anchor'); sys.exit(1)
s = s.replace(old, new, 1)
print('OK touch position sync')

# Screen-space credit line on the start menu.
old = 'function var_0_37(arg_492_0)'
new = '''do
	local _creditFont = nil

	local _baseDraw = love.draw

	love.draw = function(...)
		_baseDraw(...)

		if phase == "menu" then
			if not _creditFont then
				local _ok, _font = pcall(love.graphics.newFont, math.max(12, math.floor(love.graphics.getHeight() * 0.022)))

				if _ok and _font then
					_creditFont = _font
				end
			end

			if _creditFont then
				local _w, _h = love.graphics.getDimensions()

				love.graphics.push("all")
				love.graphics.origin()
				love.graphics.setFont(_creditFont)
				love.graphics.setColor(1, 1, 1, 0.7)
				love.graphics.printf("Port by MaDxCRaZY", 0, _h - _creditFont:getHeight() * 2.4, _w, "center")
				love.graphics.pop()
			end
		end
	end
end

function var_0_37(arg_492_0)'''
if old not in s:
    print('MISS draw anchor'); sys.exit(1)
s = s.replace(old, new, 1)
print('OK menu credit draw wrapper')

io.open(p, 'w', encoding='utf-8', errors='surrogateescape', newline='\n').write(s)
