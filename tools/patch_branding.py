import io, sys
base = r"D:\NativePort2\Slotbound\Slotbound_analysis\decompiled_lua"
game = r"D:\NativePort2\Slotbound\port\game"

def load(path):
    return io.open(path, 'r', encoding='utf-8', errors='surrogateescape').read()

def save(path, s):
    io.open(path, 'w', encoding='utf-8', errors='surrogateescape', newline='\n').write(s)

# Bring in the decompiled sources for the modules being edited.
import shutil
for rel in (r'src\ui\mainmenu.lua', r'src\ui\flow.lua', r'src\data\language.lua'):
    shutil.copyfile(base + '\\' + rel, game + '\\' + rel)
    print('copied ' + rel)

def rep(s, old, new, label):
    if old not in s:
        print('MISS ' + label)
        sys.exit(1)
    print('OK   ' + label)
    return s.replace(old, new, 1)

# mainmenu.lua: Telegram URL + on-menu credit line.
p = game + r'\src\ui\mainmenu.lua'
s = load(p)
s = rep(s, 'local var_0_79 = "https://discord.com/invite/XthPFC9thw"',
           'local var_0_79 = "https://t.me/MaDxPortHub"', 'telegram link')
s = rep(s, 'function var_0_4.drawMessageWindow(arg_167_0, arg_167_1, arg_167_2, arg_167_3, arg_167_4)',
'''	if not var_0_4._portCreditFont then
		local _ok, _font = pcall(love.graphics.newFont, math.max(10, math.floor((ui and ui.virtual and ui.virtual.H or 360) * 0.05)))

		if _ok and _font then
			var_0_4._portCreditFont = _font
		end
	end

	if var_0_4._portCreditFont then
		local _h = ui and ui.virtual and ui.virtual.H or 360
		local _w = ui and ui.virtual and ui.virtual.W or 640

		love.graphics.setFont(var_0_4._portCreditFont)
		love.graphics.setColor(1, 1, 1, 0.55)
		love.graphics.printf("Port by MaDxCRaZY", 0, _h - var_0_4._portCreditFont:getHeight() - 2, _w, "center")
	end
end

function var_0_4.drawMessageWindow(arg_167_0, arg_167_1, arg_167_2, arg_167_3, arg_167_4)''', 'menu credit line')
save(p, s)

# flow.lua: show the credit during the startup splash as well.
p = game + r'\src\ui\flow.lua'
s = load(p)
s = rep(s, '''		love.graphics.draw(var_0_16.logo, math.floor((var_21_8 - var_21_13) * 0.5 + 0.5), math.floor((var_21_9 - var_21_14) * 0.5 + 0.5), 0, var_21_12, var_21_12)
	end

	love.graphics.pop()
end

local var_0_19 = var_0_12''', '''		love.graphics.draw(var_0_16.logo, math.floor((var_21_8 - var_21_13) * 0.5 + 0.5), math.floor((var_21_9 - var_21_14) * 0.5 + 0.5), 0, var_21_12, var_21_12)
	end

	do
		local _font = love.graphics.newFont(math.max(14, math.floor(var_21_9 * 0.032)))

		love.graphics.setFont(_font)
		love.graphics.setColor(0.95, 0.82, 0.45, var_21_2)
		love.graphics.printf("Port by MaDxCRaZY", 0, var_21_9 - math.floor(var_21_9 * 0.12), var_21_8, "center")
	end

	love.graphics.pop()
end

local var_0_19 = var_0_12''', 'splash credit line')
save(p, s)

# language.lua: Telegram label.
p = game + r'\src\data\language.lua'
s = load(p)
n = s.count('menu_discord = "Discord"')
if n < 1:
    print('MISS telegram label')
    sys.exit(1)
s = s.replace('menu_discord = "Discord"', 'menu_discord = "Telegram"')
print('OK   telegram label (%d)' % n)
save(p, s)
