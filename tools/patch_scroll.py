import io, sys
p = r"D:\NativePort2\Slotbound\port\game\main.lua"
s = io.open(p, 'r', encoding='utf-8', errors='surrogateescape').read()

# Diagnostic inside the touch handler.
old = '''function love.touchmoved(id, x, y, dx, dy)
\tif _portTouchScroll.id ~= id then
\t\treturn
\tend
'''
new = '''function love.touchmoved(id, x, y, dx, dy)
\tif _portTouchScroll.id ~= id then
\t\treturn
\tend

\tprint("[PORTDIAG] touchmoved " .. tostring(y))
'''
if old not in s:
    print('MISS touch diag anchor'); sys.exit(1)
s = s.replace(old, new, 1)
print('OK touch diagnostic')

# Mouse-motion fallback: SDL synthesizes mouse moves from touch on Android.
anchor = 'function var_0_37(arg_492_0)'
wrap = '''do
	local _baseMouseMoved = love.mousemoved
	local _scrollAcc = 0

	love.mousemoved = function(x, y, dx, dy, ...)
		if ui and ui.menuSettingsOverlayState and ui.menuSettingsOverlayState.open == true then
			_scrollAcc = _scrollAcc + (dy or 0)

			if math.abs(_scrollAcc) >= 28 then
				local steps = math.floor(math.abs(_scrollAcc) / 28)
				local dir = _scrollAcc > 0 and 1 or -1

				_scrollAcc = _scrollAcc - dir * steps * 28

				for _ = 1, steps do
					love.wheelmoved(0, dir)
				end
			end
		else
			_scrollAcc = 0
		end

		return _baseMouseMoved(x, y, dx, dy, ...)
	end
end

function var_0_37(arg_492_0)'''
if anchor not in s:
    print('MISS mouse wrap anchor'); sys.exit(1)
s = s.replace(anchor, wrap, 1)
print('OK mouse-move scroll fallback')

io.open(p, 'w', encoding='utf-8', errors='surrogateescape', newline='\n').write(s)
