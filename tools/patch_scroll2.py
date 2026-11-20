import io, sys
p = r"D:\NativePort2\Slotbound\port\game\main.lua"
s = io.open(p, 'r', encoding='utf-8', errors='surrogateescape').read()

old = '''\tif love.mouse and love.mouse.setPosition then
\t\tpcall(love.mouse.setPosition, x, y)
\tend

'''
if old not in s:
    print('MISS warp block'); sys.exit(1)
s = s.replace(old, '', 1)
print('OK removed mouse warp')

start = s.find('do\n\tlocal _baseMouseMoved = love.mousemoved')
end = s.find('function var_0_37(arg_492_0)', start)
if start < 0 or end < 0:
    print('MISS fallback wrapper'); sys.exit(1)
s = s[:start] + s[end:]
print('OK removed mouse fallback')

old = '\tprint("[PORTDIAG] touchmoved " .. tostring(y))\n\n'
s = s.replace(old, '', 1)
print('OK removed touch diagnostic')

io.open(p, 'w', encoding='utf-8', errors='surrogateescape', newline='\n').write(s)
