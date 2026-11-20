if jit then
	jit.off(true, true)
end

local var_0_0
local var_0_1 = {}
local var_0_2 = true

-- ---------------------------------------------------------------------------
-- Pure Lua port of the native SbLuck* ABI exposed by Slotbound.exe.
-- Ground truth: Slotbound_analysis/decompiled/functions/0x140005250.c
--   (SbLuckAbi), 0x140005270.c (SbLuckChance), 0x140005420.c (SbLuckChoose),
--   0x140005620.c (SbPityEligible), 0x1400056c0.c (SbPityFinish),
--   0x1400057f0.c (SbPityForce), 0x1400058d0.c (SbPityImport),
--   0x1400059c0.c (SbPityNote), 0x140005a90.c (SbPityReset).
-- DAT_140023930 (native luck enabled) is nonzero in the shipped executable.
-- The finite helpers (FUN_140005ac0) are reproduced exactly.
-- ---------------------------------------------------------------------------

local floor = math.floor

local function finite(x)
	return type(x) == "number" and x == x and x ~= math.huge and x ~= -math.huge
end

local function flag(x)
	return x == true and 1 or 0
end

local function num(x, default)
	local n = tonumber(x)
	if not n or n ~= n or n == math.huge or n == -math.huge then
		return default or 0
	end
	return n
end

local function result(x)
	local n = tonumber(x)
	if not n or n < 0 then
		error("SB_NATIVE_LUCK_INPUT", 0)
	end
	return n
end

local api = {}

-- ffi.new("SbPityState[1]") yields an array; the C ABI receives &array[0].
local function pity(s)
	return s[0] or s
end

function api.SbLuckAbi(size)
	return (finite(size) and size == 32) and 1 or 0
end

-- double SbLuckChance(double wave, double streak, int used,
--                     double earned, double maxPermanent,
--                     const double *chances, unsigned count)
function api.SbLuckChance(wave, streak, used, earned, maxPermanent, chances, count)
	if not finite(wave) or not finite(streak) or not finite(earned)
		or not finite(maxPermanent) or not chances or count ~= 6 then
		return -1.0
	end

	if ((wave ~= 2.0 and wave ~= 3.0) or used ~= 0 or maxPermanent < earned) then
		return -2.0
	end

	local index = 5
	if wave ~= 2.0 then
		index = 6
	end

	if streak < index then
		if streak < 1.0 or floor(streak) ~= streak then
			return 0.0
		end
		index = floor(streak)
	end

	local chance = chances[index - 1]
	if finite(chance) and chance >= 0.0 and chance <= 1.0 then
		return chance
	end

	return -1.0
end

-- unsigned SbLuckChoose(const double *weights, unsigned weightCount,
--                       const double *candidates, unsigned count, double roll)
local function chooseTerm(value, total)
	if total <= 0.0 or value <= 0.0 then
		return 0.0
	end
	local ratio = value / total
	if ratio >= 1.0 then
		return 0.0
	end
	return ratio / (1.0 - ratio)
end

function api.SbLuckChoose(weights, weightCount, candidates, count, roll)
	if not weights or not candidates or weightCount ~= 6
		or not (count - 1 < 0x1000) or not finite(roll) or roll < 0.0 then
		return 0
	end

	local total = 0.0
	for i = 1, 6 do
		local value = weights[i - 1]
		if not finite(value) or value < 0.0 then
			return 0
		end
		total = total + value
	end
	if not finite(total) then
		return 0
	end

	local weightSum = 0.0
	for i = 1, count do
		local value = candidates[i - 1]
		if not finite(value) or value < 0.0 then
			return 0
		end
		weightSum = weightSum + chooseTerm(value, total)
	end
	if not finite(weightSum) then
		return 0
	end

	if weightSum <= 0.0 then
		return floor(count * roll) + 1
	end

	local target = weightSum * roll
	for i = 1, count do
		local term = chooseTerm(candidates[i - 1], total)
		if target < term then
			return i
		end
		target = target - term
	end
	return count
end

function api.SbPityReset(_state)
	local state = pity(_state)
	state.missedWaves = 0
	state.currentWaveWon = 0
	state.currentWave = 0
	state.currentWavePresent = 0
end

function api.SbPityNote(_state, wave, won, excluded)
	local state = pity(_state)
	if not finite(wave) then
		return 0xffffffff
	end
	local w = floor(wave)
	if w >= 4.0 and excluded == 0 then
		state.currentWave = w
		state.currentWavePresent = 1
		state.currentWaveHadSpin = 1
		if won ~= 0 then
			state.currentWaveWon = 1
			state.missedWaves = 0
		end
		return 1
	end
	return 0
end

function api.SbPityFinish(_state, wave)
	local state = pity(_state)
	if not finite(wave) or not finite(state.missedWaves) then
		return 0xffffffff
	end
	local w = floor(wave)
	if w >= 4.0 then
		if state.currentWavePresent ~= 0 and state.currentWave == w
			and state.currentWaveHadSpin ~= 0 then
			if state.currentWaveWon == 0 then
				local missed = state.missedWaves
				if missed < 0.0 then
					missed = 0.0
				end
				missed = missed + 1.0
				if missed > 3.0 then
					missed = 3.0
				end
				state.missedWaves = missed
				if missed >= 3.0 then
					state.guaranteePending = 1
				end
			else
				state.missedWaves = 0.0
				state.guaranteePending = 0
			end
		end
		state.currentWave = 0
		state.currentWavePresent = 0
		state.currentWaveWon = 0
		return state.guaranteePending ~= 0 and 1 or 0
	end
	state.currentWave = 0
	state.currentWavePresent = 0
	state.currentWaveWon = 0
	return 0
end

function api.SbPityEligible(_state, wave, excluded, alreadyForced)
	local state = pity(_state)
	if not finite(wave) then
		return 0xffffffff
	end
	if floor(wave) >= 4.0 and state.guaranteePending ~= 0
		and excluded == 0 and alreadyForced == 0 then
		return 1
	end
	return 0
end

function api.SbPityForce(_state, futureSpins, roll)
	local state = pity(_state)
	if not finite(futureSpins) or not finite(roll) or roll < 0.0 or roll > 1.0 then
		return 0xffffffff
	end
	if state.guaranteePending == 0
		or (futureSpins >= 0.0 and floor(futureSpins) > 0.0
			and 1.0 / (floor(futureSpins) + 1.0) <= roll) then
		return 0
	end
	state.guaranteePending = 0
	return 1
end

function api.SbPityImport(_state, missed, pending, current, present, hadSpin, won)
	local state = pity(_state)
	if not finite(missed) or not finite(current) then
		return 0xffffffff
	end
	local initial = 0.0
	if missed >= 0.0 and missed <= 3.0 then
		initial = floor(missed)
	end
	state.missedWaves = initial
	state.currentWave = current
	state.guaranteePending = pending ~= 0 and 1 or 0
	state.currentWavePresent = present ~= 0 and 1 or 0
	state.currentWaveHadSpin = hadSpin ~= 0 and 1 or 0
	state.currentWaveWon = won ~= 0 and 1 or 0
	return 1
end

-- Minimal ffi stand-in: the untouched game logic allocates arrays and the
-- pity struct through this interface only.
local fakeffi = {}

function fakeffi.new(kind, count)
	if kind == "SbPityState[1]" then
		return setmetatable({ [0] = {
			missedWaves = 0, currentWave = 0,
			currentWavePresent = 0, currentWaveHadSpin = 0,
			currentWaveWon = 0, guaranteePending = 0
		} }, {})
	end
	if kind == "double[6]" then
		return { [0] = 0, [1] = 0, [2] = 0, [3] = 0, [4] = 0, [5] = 0 }
	end
	if kind == "double[?]" then
		local t = {}
		for i = 0, (count or 0) - 1 do
			t[i] = 0
		end
		return t
	end
	error("unsupported fakeffi allocation: " .. tostring(kind), 0)
end

var_0_1.api = api
var_0_1.ffi = fakeffi
var_0_1.flag = flag
var_0_1.number = num
var_0_1.result = result

