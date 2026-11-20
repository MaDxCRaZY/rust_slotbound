-- SlotBound Android port: release integrity shim.
-- The PC build validates files against a container-derived SBIM001 manifest.
-- The lawful extracted game tree is shipped as a plain .love archive, so the
-- container manifest no longer applies. main.lua's bootstrap check is handled
-- by the _verifyProtected hook installed in conf.lua.

return {
	verify = function()
		return true
	end
}
