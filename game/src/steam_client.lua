-- SlotBound Android port: Steam service shim.
-- The original module uses steam_api64.dll FFI and hard-errors on any OS that
-- is not 64-bit Windows/macOS. The game already has a documented "Steam is not
-- available" path (leaderboard.enabled() == false); this shim returns exactly
-- that state. Achievements remain local (src/game/achievements.lua).

local M = {}

M.APP_ID = 4459590
M.IDENTITY = "slotbound-lb"
M.REQUEST = { global = 0, friends = 2, around = 1 }
M.STATS_WAIT = 30

local reason = "not available on Android"

function M.declare() end
function M.start() return false end
function M.available() return false end
function M.reason() return reason end
function M.steamId() return nil end
function M.webTicket() return nil end
function M.cancelTicket() end
function M.post(url, body, contentType, callback)
	if callback then callback(nil, nil) end
	return false
end
function M.get(url, callback)
	if callback then callback(nil, nil) end
	return false
end
function M.findLeaderboard(name, callback)
	if callback then callback(nil, "unavailable") end
	return false
end
function M.downloadEntries() return false end
function M.downloadEntriesForUsers() return false end
function M.ipCountry() return nil end
function M.leaderboardEntryCount() return 0 end
function M.personaName() return nil end
function M.statsReady() return false end
function M.setAchievement() return false end
function M.storeStats() return false end
function M.poll() end
function M.busy() return false end
function M.shutdown() end
function M.toHex(value) return tostring(value):gsub(".", function(c)
	return ("%02x"):format(c:byte())
end) end

return M
