import io, shutil, sys
src = r"D:\NativePort2\Slotbound\Slotbound_analysis\extracted"
game = r"D:\NativePort2\Slotbound\port\game"

# Restore originals that cannot be used as decompiled source.
for rel in (r'src\ui\flow.lua', r'src\data\language.lua'):
    shutil.copyfile(src + '\\' + rel, game + '\\' + rel)
    print('restored bytecode ' + rel)

p = game + r'\main.lua'
s = io.open(p, 'r', encoding='utf-8', errors='surrogateescape').read()
old = 'StartupSplash = StartupSplash or require("src.ui.flow").startup_splash\n'
if old not in s:
    print('MISS splash anchor')
    sys.exit(1)
new = old + '''
-- Android port branding: keep the original splash and menu logic, add credit.
do
	local _lang = require("src.data.language")

	if _lang and _lang.getText then
		local _baseGetText = _lang.getText

		_lang.getText = function(key, lang, ...)
			if key == "menu_discord" then
				return "Telegram"
			end

			return _baseGetText(key, lang, ...)
		end
	end

	if StartupSplash and StartupSplash.draw then
		local _baseSplashDraw = StartupSplash.draw

		StartupSplash.draw = function(...)
			_baseSplashDraw(...)

			if StartupSplash.isActive and StartupSplash.isActive() then
				local _w, _h = love.graphics.getDimensions()
				local _font = love.graphics.newFont(math.max(14, math.floor(_h * 0.032)))

				love.graphics.push("all")
				love.graphics.origin()
				love.graphics.setFont(_font)
				love.graphics.setColor(0.95, 0.82, 0.45, 0.9)
				love.graphics.printf("Port by MaDxCRaZY", 0, math.floor(_h * 0.88), _w, "center")
				love.graphics.pop()
			end
		end
	end
end
'''
s = s.replace(old, new, 1)
io.open(p, 'w', encoding='utf-8', errors='surrogateescape', newline='\n').write(s)
print('patched main.lua branding wrappers')
