-- SlotBound Android port: platform window policy.
-- The desktop build exposes windowed/borderless/fullscreen options. On Android
-- the game always runs fullscreen at the device's native resolution.

local M = {}

local function desktopSize()
	if love and love.window and love.window.getDesktopDimensions then
		local ok, w, h = pcall(love.window.getDesktopDimensions, 1)
		if ok and w and h and w > 0 and h > 0 then
			return w, h
		end
	end
	return 2880, 1800
end

function M.isFullscreenMode()
	return true
end

function M.isBorderlessWindowMode()
	return false
end

function M.fullscreenTypeForMode()
	return "desktop"
end

function M.isWindowsPlatform()
	return false
end

function M.vsyncForMode()
	return 1
end

function M.getPrimaryDesktopArea()
	return nil
end

function M.getBorderlessWindowBounds(x, y, w, h)
	return x, y, w, h
end

M.WINDOW_BASE_W, M.WINDOW_BASE_H = 640, 360
M.WINDOW_SCALE_DEFAULT, M.WINDOW_SCALE_MAX = 1, 12

function M.windowSizeForScale()
	return desktopSize()
end

function M.windowUsableArea()
	return desktopSize()
end

function M.clampWindowScale(scale)
	return 1
end

function M.windowScales()
	return { 1 }
end

function M.isInteractiveDesktopAvailable()
	return nil
end

return M
