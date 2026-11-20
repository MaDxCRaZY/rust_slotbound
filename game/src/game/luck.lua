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

function var_0_1.flag(arg_2_0)
	return arg_2_0 == true and 1 or 0
end

function var_0_1.number(arg_3_0, arg_3_1)
	local var_3_0 = tonumber(arg_3_0)

	if not var_3_0 or var_3_0 ~= var_3_0 or var_3_0 == math.huge or var_3_0 == -math.huge then
		return arg_3_1 or 0
	end

	return var_3_0
end

function var_0_1.result(arg_4_0)
	local var_4_0 = tonumber(arg_4_0)

	if not var_4_0 or var_4_0 < 0 then
		error("SB_NATIVE_LUCK_INPUT", 0)
	end

	return var_4_0
end

local var_0_7 = var_0_1
local var_0_8
local var_0_9 = {}
local var_0_10 = require("src.data.constants")
local var_0_11 = {
	"W",
	"A",
	"S",
	"M",
	"H",
	"D"
}
local var_0_12 = {
	Joker = true,
	J = true
}
local var_0_13

local function var_0_14()
	return {
		probabilityMiss = 0,
		noCandidate = 0,
		longTermCorrections = 0,
		wave3Corrections = 0,
		wave2Corrections = 0,
		correctionWins = 0,
		nudgeWins = 0,
		automaticCoreWins = 0,
		naturalWins = 0,
		totalEligibleSpins = 0,
		totalPaidSpins = 0
	}
end

function var_0_9.reset()
	var_0_13 = {
		totalEligibleSpins = 0,
		totalCorrections = 0,
		permanentUnitsEarnedThisRun = 0,
		wonThisWave = false,
		paidSpinsThisWave = 0,
		earlyCorrectionUsedThisWave = false,
		luckDebt = 0,
		paidLossStreak = 0,
		telemetry = var_0_14()
	}

	return var_0_13
end

var_0_9.reset()

local function var_0_15()
	return var_0_10 and var_0_10.hiddenLuck or {}
end

local function var_0_16(arg_8_0, arg_8_1, arg_8_2)
	return math.max(arg_8_1, math.min(arg_8_2, arg_8_0))
end

local function var_0_17(arg_9_0)
	local var_9_0 = {}

	for iter_9_0 = 1, #arg_9_0 do
		var_9_0[iter_9_0] = {}

		for iter_9_1 = 1, #(arg_9_0[iter_9_0] or {}) do
			var_9_0[iter_9_0][iter_9_1] = arg_9_0[iter_9_0][iter_9_1]
		end
	end

	return var_9_0
end

local function var_0_18(arg_10_0)
	local var_10_0 = {}

	for iter_10_0 = 1, #arg_10_0 do
		for iter_10_1 = 1, #(arg_10_0[iter_10_0] or {}) do
			var_10_0[#var_10_0 + 1] = tostring(arg_10_0[iter_10_0][iter_10_1])
		end
	end

	return table.concat(var_10_0, "\x1F")
end

local function var_0_19(arg_11_0)
	local var_11_0 = {}

	for iter_11_0 = 1, #arg_11_0 do
		var_11_0[iter_11_0] = table.concat(arg_11_0[iter_11_0], ",")
	end

	return table.concat(var_11_0, "/")
end

local function var_0_20(arg_12_0)
	if arg_12_0 <= 3 then
		return "horizontal"
	end

	if arg_12_0 <= 5 then
		return "diagonal"
	end

	return "vertical"
end

function var_0_9.getState()
	return var_0_13
end

function var_0_9.importState(arg_14_0)
	var_0_9.reset()

	if type(arg_14_0) ~= "table" then
		return false
	end

	for iter_14_0, iter_14_1 in pairs(arg_14_0) do
		if type(iter_14_1) ~= "function" and type(iter_14_1) ~= "userdata" and type(iter_14_1) ~= "thread" then
			var_0_13[iter_14_0] = iter_14_1
		end
	end

	var_0_13.telemetry = type(var_0_13.telemetry) == "table" and var_0_13.telemetry or var_0_14()

	return true
end

function var_0_9.onWaveStart()
	var_0_13.earlyCorrectionUsedThisWave = false
	var_0_13.paidSpinsThisWave = 0
	var_0_13.wonThisWave = false
end

function var_0_9.resetDebtAfterWave1Guarantee()
	var_0_13.paidLossStreak = 0
	var_0_13.luckDebt = 0
end

function var_0_9.recordPermanentUnits(arg_17_0)
	local var_17_0 = math.max(0, math.floor(tonumber(arg_17_0 or 0) or 0))

	var_0_13.permanentUnitsEarnedThisRun = var_0_13.permanentUnitsEarnedThisRun + var_17_0
end

function var_0_9.beginPaidSpin(arg_18_0, arg_18_1)
	var_0_13.telemetry.totalPaidSpins = var_0_13.telemetry.totalPaidSpins + 1

	local var_18_0 = {
		finalized = false,
		eligible = arg_18_0 == true,
		waveId = math.max(1, math.floor(tonumber(arg_18_1 or 1) or 1)),
		prospectiveLossStreak = var_0_13.paidLossStreak + 1,
		prospectiveLuckDebt = var_0_13.luckDebt + (tonumber(var_0_15().naturalWinProbability) or 0.2274)
	}

	if var_18_0.eligible then
		var_0_13.totalEligibleSpins = var_0_13.totalEligibleSpins + 1
		var_0_13.telemetry.totalEligibleSpins = var_0_13.telemetry.totalEligibleSpins + 1
		var_0_13.paidSpinsThisWave = (tonumber(var_0_13.paidSpinsThisWave) or 0) + 1
		var_18_0.waveSpinIndex = var_0_13.paidSpinsThisWave
	end

	return var_18_0
end

function var_0_9.getRoundChance(arg_19_0)
	local var_19_0 = var_0_15().round

	if type(var_19_0) ~= "table" or not arg_19_0 or not arg_19_0.eligible then
		return nil
	end

	local var_19_1 = tonumber(var_19_0.chances and var_19_0.chances[tonumber(arg_19_0.waveId) or 0])

	if not var_19_1 then
		return nil
	end

	if var_0_13.wonThisWave then
		return 0
	end

	if math.floor(tonumber(arg_19_0.waveSpinIndex) or 0) < (tonumber(var_19_0.fromSpin) or 3) then
		return 0
	end

	return var_0_16(var_19_1, 0, 1)
end

function var_0_9.getStreakChance(arg_20_0)
	local var_20_0 = var_0_15().streak

	if type(var_20_0) ~= "table" or not arg_20_0 then
		return nil
	end

	local var_20_1 = tonumber(arg_20_0.waveId) or 0

	if var_20_1 < (tonumber(var_20_0.minWave) or 4) or var_0_15().early and var_0_15().early[var_20_1] then
		return nil
	end

	local var_20_2 = math.floor(tonumber(arg_20_0.prospectiveLossStreak) or 0)

	if var_20_2 >= (tonumber(var_20_0.certainAt) or math.huge) then
		return 1
	end

	return math.max(0, math.min(1, tonumber(var_20_0.chances and var_20_0.chances[var_20_2]) or 0))
end

function var_0_9.noteWin()
	var_0_13.paidLossStreak = 0
	var_0_13.wonThisWave = true
end

function var_0_9.getCorrectionChance(arg_22_0)
	local var_22_0, var_22_1 = var_0_9.getWaveRuleChance(arg_22_0)
	local var_22_2 = var_0_9.getRoundChance(arg_22_0)

	if var_22_2 and var_22_2 > (tonumber(var_22_0) or 0) then
		return var_22_2, "round"
	end

	return var_22_0, var_22_1
end

function var_0_9.getWaveRuleChance(arg_23_0)
	if arg_23_0 and arg_23_0.eligible then
		local var_23_0 = var_0_9.getStreakChance(arg_23_0)

		if var_23_0 ~= nil then
			return var_23_0, var_23_0 > 0 and "streak" or nil
		end
	end

	if var_0_7.api then
		if not arg_23_0 or not arg_23_0.eligible then
			return 0, nil
		end

		local var_23_1 = arg_23_0.waveId
		local var_23_2 = var_0_15().early and var_0_15().early[var_23_1]

		if not var_23_2 then
			return 0, nil
		end

		local var_23_3 = var_0_7.ffi.new("double[6]")

		for iter_23_0 = 1, 6 do
			var_23_3[iter_23_0 - 1] = var_0_7.number(var_23_2.chances and var_23_2.chances[iter_23_0])
		end

		local var_23_4 = tonumber(var_0_7.api.SbLuckChance(var_23_1, arg_23_0.prospectiveLossStreak, var_0_7.flag(var_0_13.earlyCorrectionUsedThisWave), var_0_13.permanentUnitsEarnedThisRun, var_0_7.number(var_23_2.maxPermanentUnits, -1), var_23_3, 6))

		if var_23_4 == -2 then
			return 0, nil
		end

		return var_0_7.result(var_23_4), "wave" .. tostring(var_23_1)
	end
end

function var_0_9.collectSingleCellCorrectionCandidates(arg_24_0, arg_24_1, arg_24_2, arg_24_3)
	local var_24_0 = {}
	local var_24_1 = {}

	if not arg_24_0 or not arg_24_1 or not arg_24_2 then
		return var_24_0
	end

	local var_24_2 = arg_24_2(arg_24_0)

	if var_24_2 and #var_24_2 > 0 then
		return var_24_0
	end

	for iter_24_0, iter_24_1 in ipairs(arg_24_1) do
		local var_24_3 = {}
		local var_24_4 = false

		for iter_24_2, iter_24_3 in ipairs(iter_24_1) do
			local var_24_5 = arg_24_0[iter_24_3[1]] and arg_24_0[iter_24_3[1]][iter_24_3[2]]

			if var_0_12[var_24_5] then
				var_24_4 = true
			end

			var_24_3[var_24_5] = (var_24_3[var_24_5] or 0) + 1
		end

		if not var_24_4 then
			for iter_24_4, iter_24_5 in pairs(var_24_3) do
				if iter_24_5 == 2 and not var_0_12[iter_24_4] and iter_24_4 ~= "Blank" then
					for iter_24_6, iter_24_7 in ipairs(iter_24_1) do
						local var_24_6 = iter_24_7[1]
						local var_24_7 = iter_24_7[2]
						local var_24_8 = arg_24_0[var_24_6] and arg_24_0[var_24_6][var_24_7]
						local var_24_9 = arg_24_3 and arg_24_3[tostring(var_24_6) .. ":" .. tostring(var_24_7)]

						if var_24_8 ~= iter_24_4 and var_24_8 ~= "Blank" and not var_0_12[var_24_8] and not var_24_9 then
							local var_24_10 = var_0_17(arg_24_0)

							var_24_10[var_24_6][var_24_7] = iter_24_4

							local var_24_11, var_24_12 = arg_24_2(var_24_10)

							if var_24_11 and #var_24_11 == 1 then
								local var_24_13 = var_0_18(var_24_10)

								if not var_24_1[var_24_13] then
									var_24_1[var_24_13] = true
									var_24_0[#var_24_0 + 1] = {
										row = var_24_6,
										col = var_24_7,
										from = var_24_8,
										symbol = iter_24_4,
										lineId = var_24_11[1],
										lineKind = var_0_20(var_24_11[1]),
										grid = var_24_10,
										winSymbol = var_24_12 or iter_24_4
									}
								end
							end
						end
					end
				end
			end
		end
	end

	return var_24_0
end

function var_0_9.chooseWeightedCorrectionCandidate(arg_25_0, arg_25_1)
	if var_0_7.api then
		if not arg_25_0 or #arg_25_0 == 0 then
			return nil
		end

		arg_25_1 = arg_25_1 or math.random

		local var_25_0 = var_0_10 and var_0_10.slot and var_0_10.slot.symbolWeights or {}
		local var_25_1 = var_0_7.ffi.new("double[6]")
		local var_25_2 = var_0_7.ffi.new("double[?]", #arg_25_0)

		for iter_25_0, iter_25_1 in ipairs(var_0_11) do
			var_25_1[iter_25_0 - 1] = math.max(0, var_0_7.number(var_25_0[iter_25_1]))
		end

		for iter_25_2, iter_25_3 in ipairs(arg_25_0) do
			var_25_2[iter_25_2 - 1] = math.max(0, var_0_7.number(var_25_0[iter_25_3.symbol]))
		end

		local var_25_3 = var_0_7.result(var_0_7.api.SbLuckChoose(var_25_1, 6, var_25_2, #arg_25_0, arg_25_1()))

		if var_25_3 == 0 then
			error("SB_NATIVE_LUCK_INPUT", 0)
		end

		return arg_25_0[var_25_3]
	end
end

function var_0_9.tryCorrection(arg_26_0)
	local var_26_0 = arg_26_0 and arg_26_0.context
	local var_26_1, var_26_2 = var_0_9.getCorrectionChance(var_26_0)

	if var_26_1 <= 0 then
		return nil
	end

	local var_26_3 = arg_26_0 and arg_26_0.random or math.random

	if var_26_1 <= var_26_3() then
		var_0_13.telemetry.probabilityMiss = var_0_13.telemetry.probabilityMiss + 1

		return nil
	end

	local var_26_4 = var_0_17(arg_26_0.grid)
	local var_26_5 = var_0_9.collectSingleCellCorrectionCandidates(arg_26_0.grid, arg_26_0.lines, arg_26_0.evaluate, arg_26_0.protectedCells)
	local var_26_6 = var_0_9.chooseWeightedCorrectionCandidate(var_26_5, var_26_3)

	if not var_26_6 then
		var_0_13.telemetry.noCandidate = var_0_13.telemetry.noCandidate + 1

		return nil
	end

	for iter_26_0 = 1, #var_26_6.grid do
		for iter_26_1 = 1, #var_26_6.grid[iter_26_0] do
			arg_26_0.grid[iter_26_0][iter_26_1] = var_26_6.grid[iter_26_0][iter_26_1]
		end
	end

	if var_26_2 == "wave2" or var_26_2 == "wave3" then
		var_0_13.earlyCorrectionUsedThisWave = true
	end

	var_0_13.totalCorrections = var_0_13.totalCorrections + 1
	var_0_13.telemetry.correctionWins = var_0_13.telemetry.correctionWins + 1

	if var_26_2 == "wave2" then
		var_0_13.telemetry.wave2Corrections = var_0_13.telemetry.wave2Corrections + 1
	elseif var_26_2 == "wave3" then
		var_0_13.telemetry.wave3Corrections = var_0_13.telemetry.wave3Corrections + 1
	elseif var_26_2 == "round" then
		var_0_13.telemetry.roundCorrections = (var_0_13.telemetry.roundCorrections or 0) + 1
	else
		var_0_13.telemetry.longTermCorrections = var_0_13.telemetry.longTermCorrections + 1
	end

	var_0_13.telemetry.lastCorrection = {
		lossStreak = var_26_0.prospectiveLossStreak,
		luckDebt = var_26_0.prospectiveLuckDebt,
		symbol = var_26_6.symbol,
		lineId = var_26_6.lineId,
		lineKind = var_26_6.lineKind,
		beforeGrid = var_0_19(var_26_4),
		afterGrid = var_0_19(var_26_6.grid),
		correctionType = var_26_2
	}

	if var_0_15().debugLogs then
		print(("[hidden-luck] %s streak=%d debt=%.4f symbol=%s line=%d before=%s after=%s"):format(var_26_2, var_26_0.prospectiveLossStreak, var_26_0.prospectiveLuckDebt, var_26_6.symbol, var_26_6.lineId, var_0_13.telemetry.lastCorrection.beforeGrid, var_0_13.telemetry.lastCorrection.afterGrid))
	end

	return var_26_6
end

function var_0_9.finalizePaidSpinOutcome(arg_27_0, arg_27_1, arg_27_2)
	if not arg_27_0 or arg_27_0.finalized then
		return false
	end

	arg_27_0.finalized = true

	if arg_27_0.eligible then
		local var_27_0 = var_0_15()
		local var_27_1 = tonumber(var_27_0.naturalWinProbability) or 0.2274
		local var_27_2 = tonumber(var_27_0.debtMin) or -3
		local var_27_3 = tonumber(var_27_0.debtMax) or 3

		if not arg_27_1 then
			var_0_13.paidLossStreak = var_0_13.paidLossStreak + 1
			var_0_13.luckDebt = var_0_16(var_0_13.luckDebt + var_27_1, var_27_2, var_27_3)
		else
			var_0_13.paidLossStreak = 0
			var_0_13.luckDebt = var_0_16(var_0_13.luckDebt - (1 - var_27_1), var_27_2, var_27_3)
		end
	elseif arg_27_1 then
		var_0_13.paidLossStreak = 0
	end

	if arg_27_1 then
		var_0_13.wonThisWave = true

		if arg_27_2 == "nudge" then
			var_0_13.telemetry.nudgeWins = var_0_13.telemetry.nudgeWins + 1
		elseif arg_27_2 == "core" then
			var_0_13.telemetry.automaticCoreWins = var_0_13.telemetry.automaticCoreWins + 1
		elseif arg_27_2 == "natural" then
			var_0_13.telemetry.naturalWins = var_0_13.telemetry.naturalWins + 1
		end
	end

	return true
end

local var_0_21 = var_0_9
local var_0_22
local var_0_23 = {}

if not var_0_7.api then
	if not var_0_23.reset then
		error("SB_NATIVE_LUCK_UNAVAILABLE", 0)
	end
else
	local var_0_24 = var_0_7.ffi
	local var_0_25 = var_0_7.api
	local var_0_26 = var_0_24.new("SbPityState[1]")

	function var_0_23.reset()
		var_0_25.SbPityReset(var_0_26)
	end

	function var_0_23.noteSpinResult(arg_29_0, arg_29_1, arg_29_2)
		return var_0_7.result(var_0_25.SbPityNote(var_0_26, var_0_7.number(arg_29_0), var_0_7.flag(arg_29_1), var_0_7.flag(arg_29_2 and arg_29_2.exclude))) == 1
	end

	function var_0_23.finishWave(arg_30_0)
		local var_30_0 = var_0_26[0].currentWavePresent ~= 0 and tonumber(var_0_26[0].currentWave) or 0

		return var_0_7.result(var_0_25.SbPityFinish(var_0_26, var_0_7.number(arg_30_0 or var_30_0))) == 1
	end

	function var_0_23.shouldForceSpin(arg_31_0)
		arg_31_0 = arg_31_0 or {}

		if var_0_7.result(var_0_25.SbPityEligible(var_0_26, var_0_7.number(arg_31_0.waveId), var_0_7.flag(arg_31_0.excluded), var_0_7.flag(arg_31_0.alreadyForced))) ~= 1 then
			return false
		end

		local var_31_0 = math.max(0, math.floor(var_0_7.number(arg_31_0.futureSpins)))
		local var_31_1 = arg_31_0.random or love and love.math and love.math.random or math.random
		local var_31_2 = var_31_0 > 0 and var_31_1() or 0

		return var_0_7.result(var_0_25.SbPityForce(var_0_26, var_31_0, var_31_2)) == 1
	end

	function var_0_23.getState()
		local var_32_0 = var_0_26[0]

		return {
			minWave = 4,
			missedWavesRequired = 3,
			missedWaves = tonumber(var_32_0.missedWaves),
			guaranteePending = var_32_0.guaranteePending ~= 0,
			currentWave = var_32_0.currentWavePresent ~= 0 and tonumber(var_32_0.currentWave) or nil,
			currentWaveHadSpin = var_32_0.currentWaveHadSpin ~= 0,
			currentWaveWon = var_32_0.currentWaveWon ~= 0
		}
	end

	function var_0_23.importState(arg_33_0)
		var_0_23.reset()

		if type(arg_33_0) ~= "table" then
			return false
		end

		local var_33_0 = tonumber(arg_33_0.currentWave)

		var_0_7.result(var_0_25.SbPityImport(var_0_26, var_0_7.number(arg_33_0.missedWaves), var_0_7.flag(arg_33_0.guaranteePending), var_0_7.number(var_33_0), var_33_0 and 1 or 0, var_0_7.flag(arg_33_0.currentWaveHadSpin), var_0_7.flag(arg_33_0.currentWaveWon)))

		return true
	end

	var_0_23.reset()
end

local var_0_27 = var_0_23

return {
	hidden = var_0_21,
	pity = var_0_27
}