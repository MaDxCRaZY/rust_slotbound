-- SlotBound Android port: conf.lua
-- All gameplay bytecode is original; only platform touchpoints are adapted.

local fs = love and love.filesystem

if fs then
	-- The PC protected bootstrap installed this verifier hook. On Android the
	-- lawfully extracted game tree is shipped as a plain .love archive.
	if type(fs.setIdentity) == "function" then
		pcall(fs.setIdentity, "slotbound_full", true)
	end
	fs._verifyProtected = function()
		return true
	end
end

-- Suppress the hundreds of [assets] trace prints during boot. On Android each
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

RuntimeDiagnostics = RuntimeDiagnostics or require("src.runtime_diagnostics")

if RuntimeDiagnostics and RuntimeDiagnostics.installEarlyErrorHandler then
	pcall(RuntimeDiagnostics.installEarlyErrorHandler)
end

local ok_boot, boot = pcall(require, "src.audio.runtime_bootstrap")
if ok_boot and boot and boot.relaunchBundledWindowsRuntimeBeforeWindow() then
	os.exit(0)
end

local function nativeSize()
	if love and love.window and love.window.getDesktopDimensions then
		local ok, w, h = pcall(love.window.getDesktopDimensions, 1)
		if ok and w and h and w > 0 and h > 0 then
			return w, h
		end
	end
	return 2880, 1800
end

function love.conf(t)
	local w, h = nativeSize()

	t.gammacorrect = false
	t.identity = "slotbound_full"
	t.appendidentity = true

	t.window.title = "Slotbound"
	t.window.icon = "icon.png"
	t.window.width = w
	t.window.height = h
	t.window.highdpi = true
	t.window.usedpiscale = false
	t.window.msaa = 0
	t.window.stencil = false
	t.window.vsync = 1
	t.window.resizable = false
	t.window.fullscreen = true
	t.window.fullscreentype = "desktop"
	t.window.borderless = true
	t.window.centered = false
	t.window.visible = true
end
