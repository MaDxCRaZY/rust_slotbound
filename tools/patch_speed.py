import io, sys
conf = r"D:\NativePort2\Slotbound\port\game\conf.lua"
s = io.open(conf, 'r', encoding='utf-8').read()
anchor = "RuntimeDiagnostics = RuntimeDiagnostics or require(\"src.runtime_diagnostics\")\n"
if anchor not in s:
    print('MISS conf anchor'); sys.exit(1)
inject = '''-- Suppress the hundreds of [assets] trace prints during boot. On Android each
-- print is a logcat round-trip and dominated the cold-start time.
do
	local _basePrint = print
	_G.__slotOriginalPrint = _basePrint

	print = function(...)
		local first = ...

		if type(first) == "string" and first:find("[assets]", 1, true) then
			return
		end

		return _basePrint(...)
	end
end

'''
s = s.replace(anchor, inject + anchor, 1)
io.open(conf, 'w', encoding='utf-8', newline='\n').write(s)
print('patched conf.lua boot log suppression')

main = r"D:\NativePort2\Slotbound\port\game\main.lua"
s = io.open(main, 'r', encoding='utf-8', errors='surrogateescape').read()
anchor = '	if var_0_35 ~= nil and StartupSplash and StartupSplash.load then\n'
if anchor not in s:
    print('MISS main anchor'); sys.exit(1)
diag = '''	print(string.format("[PORTDIAG] dims=%dx%d full=%s virtual=%dx%d scale=%s",
		love.graphics.getWidth(), love.graphics.getHeight(),
		tostring(love.window.getFullscreen and love.window.getFullscreen()),
		ui and ui.virtual and ui.virtual.W or 0, ui and ui.virtual and ui.virtual.H or 0,
		tostring(screenScale)))
'''
s = s.replace(anchor, diag + anchor, 1)
io.open(main, 'w', encoding='utf-8', errors='surrogateescape', newline='\n').write(s)
print('patched main.lua diagnostic')
