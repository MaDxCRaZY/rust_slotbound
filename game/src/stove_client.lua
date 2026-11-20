-- SlotBound Android port: STOVE service shim.
-- Original module uses the Windows-only SbStove* native ABI and WinHTTP FFI.
-- present() == false is the module's documented unavailable state, which makes
-- the leaderboard fall back to its no-service path.

local M = {}

function M.present() return false end
function M.start() return false end
function M.available() return false end
function M.poll() end
function M.takeNotice() return nil end
function M.get(url, callback)
	if callback then callback(nil, nil) end
	return false
end
function M.post(url, body, contentType, callback)
	if callback then callback(nil, nil) end
	return false
end
function M.credential() return nil end
function M.cancelTicket() end
function M.steamId() return nil end
function M.personaName() return nil end
function M.shutdown() end

return M
