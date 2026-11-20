-- SlotBound Android port: container reader removed.
-- The SBDAT008 container was lawfully unpacked during P0; content ships as a
-- plain .love archive. No caller in main.lua requires this module, but the shim
-- keeps third-party tooling from failing with an FFI error.

return {
	decrypt = function()
		return nil
	end,
	boot = function()
		return false
	end
}
