if jit then
	jit.off(true, true)
end

local var_0_0 = require("src.data.constants")
local var_0_1 = require("src.ui.config")
local var_0_2 = require("src.data.language")
local var_0_3 = require("src.data.font_resolver")
local var_0_4 = {}
local var_0_5
local var_0_6
local var_0_7
local var_0_8
local var_0_9 = "src/data/font/Chinese/arkpixel10.ttf"
local var_0_10 = 10
local var_0_11 = "normal"

function var_0_4.setUI(arg_1_0)
	var_0_5 = arg_1_0
end

function var_0_4.setAssets(arg_2_0)
	var_0_6 = arg_2_0
end

var_0_4.collection = require("src.ui.collection")

function var_0_4.reloadFonts()
	if not love or not love.graphics or not love.graphics.newFont then
		return
	end

	local function var_3_0(arg_4_0)
		if type(arg_4_0) ~= "string" or arg_4_0 == "" or not love.filesystem.getInfo(arg_4_0) then
			return false, "missing font"
		end

		local var_4_0 = tostring(arg_4_0):lower()

		if var_4_0:match("%.ttf$") or var_4_0:match("%.otf$") then
			return pcall(love.graphics.newFont, arg_4_0, var_0_10, var_0_11)
		end

		local var_4_1, var_4_2 = pcall(love.graphics.newFont, arg_4_0)

		if var_4_1 and var_4_2 then
			var_0_3.attachFallbacks(var_4_2, arg_4_0)
		end

		return var_4_1, var_4_2
	end

	local function var_3_1(arg_5_0)
		if type(arg_5_0) ~= "string" or arg_5_0 == "" or not love.filesystem.getInfo(arg_5_0) then
			return nil
		end

		local var_5_0, var_5_1 = var_3_0(arg_5_0)

		if var_5_0 and var_5_1 then
			var_5_1:setFilter("nearest", "nearest")

			return var_5_1
		end

		return nil
	end

	local var_3_2 = var_0_3.isChinese() and var_0_9 or var_0_3.resolve("src/data/font/Galmuri9WS.fnt")
	local var_3_3, var_3_4 = var_3_0(var_3_2)

	if var_3_3 and var_3_4 then
		var_3_4:setFilter("nearest", "nearest")

		if var_0_3.isChinese() and _G.registerChineseShadowFont then
			_G.registerChineseShadowFont(var_3_4)
		end

		if var_0_3.isChinese() and _G.registerChineseLatinFallbackFont then
			local var_3_5 = _G.resolveChineseLatinFallbackPath and _G.resolveChineseLatinFallbackPath("src/data/font/Galmuri9WS.fnt") or "src/data/font/Galmuri9WS.fnt"

			_G.registerChineseLatinFallbackFont(var_3_4, var_3_1(var_3_5))
		end

		var_0_7 = var_3_4
	end

	local var_3_6 = var_0_3.isChinese() and var_0_9 or var_0_3.resolve("src/data/font/Galmuri9WSLine.fnt")
	local var_3_7, var_3_8 = var_3_0(var_3_6)

	if var_3_7 and var_3_8 then
		var_3_8:setFilter("nearest", "nearest")

		if var_0_3.isChinese() and _G.registerChineseShadowFont then
			_G.registerChineseShadowFont(var_3_8)
		end

		if _G.maybeRegisterSLineTtfTextEffect then
			_G.maybeRegisterSLineTtfTextEffect(var_3_8, "src/data/font/Galmuri9WSLine.fnt", var_3_6, _G.currentGameLang or "ko")
		end

		if var_0_3.isChinese() and _G.registerChineseLatinFallbackFont then
			local var_3_9 = _G.resolveChineseLatinFallbackPath and _G.resolveChineseLatinFallbackPath("src/data/font/Galmuri9WSLine.fnt") or "src/data/font/Galmuri9WSLine.fnt"

			_G.registerChineseLatinFallbackFont(var_3_8, var_3_1(var_3_9))
		end

		var_0_8 = var_3_8
	end
end

local var_0_12 = {}
local var_0_13
local var_0_14
local var_0_15
local var_0_16
local var_0_17
local var_0_18
local var_0_19
local var_0_20
local var_0_21
local var_0_22 = 0
local var_0_23 = 0
local var_0_24
local var_0_25
local var_0_26
local var_0_27
local var_0_28
local var_0_29
local var_0_30
local var_0_31

local function var_0_32()
	local var_6_0 = var_0_6 and var_0_6.audio and var_0_6.audio.woodDrop

	if not var_6_0 then
		return
	end

	local var_6_1 = var_0_5 and var_0_5.menuSettings and var_0_5.menuSettings.sfxVolume or 1
	local var_6_2 = var_0_6 and var_0_6.audioBaseGain and var_0_6.audioBaseGain.woodDrop or 1

	if var_6_0.setVolume then
		var_6_0:setVolume(var_6_1 * var_6_2)
	end

	if var_6_0.isPlaying and var_6_0:isPlaying() then
		var_6_0:stop()
	end

	var_6_0:play()
end

local function var_0_33()
	local var_7_0 = var_0_6 and var_0_6.audio and var_0_6.audio.woodDropUp

	if not var_7_0 then
		return
	end

	local var_7_1 = var_0_5 and var_0_5.menuSettings and var_0_5.menuSettings.sfxVolume or 1
	local var_7_2 = var_0_6 and var_0_6.audioBaseGain and var_0_6.audioBaseGain.woodDropUp or 1

	if var_7_0.setVolume then
		var_7_0:setVolume(var_7_1 * var_7_2)
	end

	if var_7_0.isPlaying and var_7_0:isPlaying() then
		var_7_0:stop()
	end

	var_7_0:play()
end

local var_0_34
local var_0_35
local var_0_36
local var_0_37 = {}
local var_0_38
local var_0_39
local var_0_40
local var_0_41
local var_0_42
local var_0_43
local var_0_44
local var_0_45 = {}
local var_0_46 = {}
local var_0_47
local var_0_48
local var_0_49
local var_0_50
local var_0_51
local var_0_52
local var_0_53
local var_0_54
local var_0_55
local var_0_56
local var_0_57
local var_0_58
local var_0_59 = "    extern number time;\n\n    vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {\n        vec4 texColor = Texel(texture, texture_coords);\n        vec2 uv = screen_coords / love_ScreenSize.xy;\n\n        // Continuous low-frequency waves replace the old lattice/hash FBM.\n        // Some low-precision fragment GPUs evaluated the hash in blocks, making\n        // the cloud shade expose square cell boundaries. These inputs remain in\n        // a small numeric range and contain no floor-based grid at all.\n        const float TAU = 6.28318530718;\n        float phase = time * (TAU / 100.0);\n        float cloudField = 0.50;\n        cloudField += 0.22 * sin(TAU * dot(uv, vec2(0.72, 0.31)) + phase);\n        cloudField += 0.14 * sin(TAU * dot(uv, vec2(-0.38, 0.83)) - phase * 2.0 + 1.70);\n        cloudField += 0.08 * sin(TAU * dot(uv, vec2(1.16, -0.54)) + phase * 3.0 + 0.60);\n        float shadow = smoothstep(0.12, 0.88, cloudField);\n\n        vec3 shadowTint = vec3(0.9, 0.9, 1.0);\n        vec3 sunTint = vec3(1.05, 1.02, 0.98);\n\n        vec3 finalRGB = texColor.rgb;\n        // Apply the cloud over the full image. A separate screen-region cutoff,\n        // however soft, can become a visible contour after driver quantization.\n        float shadowAmt = shadow * 0.72;\n        finalRGB = mix(finalRGB * sunTint, finalRGB * shadowTint * 0.7, shadowAmt);\n\n        // Sub-pixel interleaved noise breaks up 8/10-bit gradient bands without\n        // reading as grain at the virtual resolution or after integer scaling.\n        float dither = fract(52.9829189\n            * fract(dot(screen_coords, vec2(0.06711056, 0.00583715)))) - 0.5;\n        finalRGB += vec3(dither * (1.0 / 255.0));\n\n        return vec4(clamp(finalRGB, vec3(0.0), vec3(1.0)), texColor.a) * color;\n    }\n"
local var_0_60
local var_0_61 = "    extern number mixFactor;\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n        vec4 texcolor = Texel(tex, tc);\n        vec3 finalRGB = mix(texcolor.rgb, vec3(1.0, 1.0, 1.0), mixFactor);\n        return vec4(finalRGB, texcolor.a) * color;\n    }\n"
local var_0_62
local var_0_63 = "    extern number time;\n    extern vec4 tintColor;\n\n    float colorDist(vec3 c1, vec3 c2) {\n        return length(c1 - c2);\n    }\n\n    vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {\n        // 1. Get original pixel to enforce strict alpha mask boundary\n        vec4 originalColor = Texel(texture, texture_coords);\n        if (originalColor.a < 0.01) {\n            return vec4(0.0);\n        }\n\n        // 2. Sample texture at native resolution for perfectly sharp, crisp pixel art\n        vec4 texColor = Texel(texture, texture_coords);\n        vec3 rgb = texColor.rgb;\n        vec3 finalRGB = rgb;\n\n        // 3. Pixel-perfect original color groups from stage2.png & stage3.png\n        // Group 1: Sky & Pale Highlights (Stage 3 and Stage 2 cave background wall)\n        vec3 sky1 = vec3(178.0/255.0, 165.0/255.0, 146.0/255.0); // B2A592\n        vec3 sky2 = vec3(207.0/255.0, 192.0/255.0, 171.0/255.0); // CFC0AB\n        vec3 sky3 = vec3(228.0/255.0, 204.0/255.0, 183.0/255.0); // E4CCB7\n        vec3 sky4 = vec3(194.0/255.0, 174.0/255.0, 152.0/255.0); // C2AE98\n        vec3 sky5 = vec3(55.0/255.0, 46.0/255.0, 63.0/255.0);    // 372E3F (Stage 2 dominant back wall)\n        vec3 sky6 = vec3(30.0/255.0, 28.0/255.0, 46.0/255.0);    // 1E1C2E (Stage 2 dark back wall)\n\n        // Group 2: Midtone Clay & Ground\n        vec3 mid1 = vec3(203.0/255.0, 158.0/255.0, 114.0/255.0); // CB9E72\n        vec3 mid2 = vec3(175.0/255.0, 133.0/255.0, 102.0/255.0); // AF8566\n        vec3 mid3 = vec3(179.0/255.0, 116.0/255.0, 92.0/255.0);  // B3745C\n        vec3 mid4 = vec3(161.0/255.0, 134.0/255.0, 116.0/255.0); // A18674\n\n        // Group 3: Dark Shadows & Deep Rocks\n        vec3 dark1 = vec3(108.0/255.0, 72.0/255.0, 69.0/255.0);  // 6C4845\n        vec3 dark2 = vec3(134.0/255.0, 122.0/255.0, 112.0/255.0); // 867A70\n        vec3 dark3 = vec3(137.0/255.0, 101.0/255.0, 86.0/255.0);  // 896556\n\n        // 4. Mapped Target Colors (Ultra-Flat Achromatic Silhouette Swap)\n        // Snaps all ground, rocks, shadows, and extra colors to a single flat charcoal black (#141414).\n        // Only the sky is a slightly lighter stone gray (#212121), creating a beautiful flat silhouette relief.\n        // This completely obliterates all internal visual shapes, making the stage totally unrecognizable!\n        vec3 targetSky = vec3(0.13, 0.13, 0.13);   // #212121 (Slightly lighter dark-gray sky)\n        vec3 targetMid = vec3(0.08, 0.08, 0.08);   // #141414 (Flat dark charcoal ground)\n        vec3 targetDark = vec3(0.08, 0.08, 0.08);  // #141414 (Flat dark charcoal shadows)\n\n        float thres = 0.09; // Matching threshold\n\n        // Apply dynamic color swapping\n        if (colorDist(rgb, sky1) < thres || colorDist(rgb, sky2) < thres || colorDist(rgb, sky3) < thres || colorDist(rgb, sky4) < thres || colorDist(rgb, sky5) < thres || colorDist(rgb, sky6) < thres) {\n            finalRGB = targetSky;\n        } else if (colorDist(rgb, mid1) < thres || colorDist(rgb, mid2) < thres || colorDist(rgb, mid3) < thres || colorDist(rgb, mid4) < thres) {\n            finalRGB = targetMid;\n        } else if (colorDist(rgb, dark1) < thres || colorDist(rgb, dark2) < thres || colorDist(rgb, dark3) < thres) {\n            finalRGB = targetDark;\n        } else {\n            // Fallback blend for extra colors - snapped flat to the dark ground color to eliminate all detail\n            finalRGB = targetMid;\n        }\n\n        // 5. Force 100% pure achromatic gray (eliminate any possible color leak/tint)\n        float gray = (finalRGB.r + finalRGB.g + finalRGB.b) / 3.0;\n        finalRGB = vec3(gray);\n\n        // Prevent compiler optimization of uniforms and guarantee strict boundaries using pure achromatic additions\n        float dummy = (tintColor.r + tintColor.g + tintColor.b) * 0.000001 + time * 0.0000001;\n        finalRGB += vec3(dummy);\n\n        return vec4(finalRGB, originalColor.a * color.a);\n    }\n"
local var_0_64 = {}
local var_0_65 = 30
local var_0_66 = 2

function var_0_4.getOriginiteAmount()
	return var_0_22
end

function var_0_4.setOriginiteAmount(arg_9_0)
	var_0_22 = arg_9_0 or 0
	var_0_23 = var_0_22
end

function var_0_4.addOriginite(arg_10_0)
	var_0_22 = math.max(0, var_0_22 + (arg_10_0 or 0))
end

function var_0_4.setRunSaves(arg_11_0)
	var_0_4.stageSelect.runSaves = type(arg_11_0) == "table" and arg_11_0 or {}
	var_0_4.stageSelect.saveSlotRect = nil
	var_0_4.stageSelect.saveSlotHovered = false
	var_0_4.stageSelect.saveSlotPressed = false
	var_0_4.stageSelect.saveSlotPressedProg = 0
	var_0_4.stageSelect.saveSlotClickFeedback = 0
end

function var_0_4.isEndlessWindow()
	local var_12_0 = var_0_4.stageSelect

	return var_12_0 ~= nil and var_12_0.active == true and var_12_0.endless == true
end

function var_0_4._diffCard(arg_13_0)
	if var_0_4.isEndlessWindow() then
		local var_13_0 = var_0_4._endlessCard or {}

		if arg_13_0 == 2 then
			return var_13_0.img, var_13_0.data
		end

		return nil, nil
	end

	if arg_13_0 == 1 then
		return var_0_47, var_0_50
	end

	if arg_13_0 == 2 then
		return var_0_48, var_0_51
	end

	return var_0_49, var_0_52
end

function var_0_4.endlessRecordText(arg_14_0, arg_14_1)
	local var_14_0, var_14_1 = pcall(string.format, var_0_2.getText("wave_label_fmt", arg_14_1), tonumber(arg_14_0.wave) or 0)

	return var_14_0 and var_14_1 or tostring(arg_14_0.wave or 0)
end

local var_0_67 = {
	"bronze",
	"silver",
	"gold",
	"abyss"
}
local var_0_68 = {
	0.1803921568627451,
	0.13333333333333333,
	0.1843137254901961
}
local var_0_69 = {
	placeGap = 7,
	labelGap = 5,
	step = 30,
	medal = 2,
	gap = 7
}

local function var_0_70(arg_15_0, arg_15_1, arg_15_2, arg_15_3, arg_15_4, arg_15_5)
	love.graphics.setFont(arg_15_0)
	love.graphics.setColor(var_0_68[1], var_0_68[2], var_0_68[3], arg_15_5)

	for iter_15_0, iter_15_1 in ipairs({
		{
			-1,
			0
		},
		{
			1,
			0
		},
		{
			0,
			-1
		},
		{
			0,
			1
		}
	}) do
		love.graphics.print(arg_15_1, arg_15_2 + iter_15_1[1], arg_15_3 + iter_15_1[2])
	end

	love.graphics.setColor(arg_15_4[1], arg_15_4[2], arg_15_4[3], arg_15_5)
	love.graphics.print(arg_15_1, arg_15_2, arg_15_3)
end

local function var_0_71(arg_16_0, arg_16_1)
	var_0_4._inkBoxes = var_0_4._inkBoxes or setmetatable({}, {
		__mode = "k"
	})

	local var_16_0 = var_0_4._inkBoxes[arg_16_0]

	if not var_16_0 then
		var_16_0 = {}
		var_0_4._inkBoxes[arg_16_0] = var_16_0
	end

	if var_16_0[arg_16_1] then
		return var_16_0[arg_16_1]
	end

	local var_16_1 = math.max(1, arg_16_0:getWidth(arg_16_1) + 8)
	local var_16_2 = math.max(1, arg_16_0:getHeight() + 8)
	local var_16_3 = {
		0,
		0,
		arg_16_0:getWidth(arg_16_1) - 1,
		arg_16_0:getHeight() - 1
	}
	local var_16_4, var_16_5 = pcall(love.graphics.newCanvas, var_16_1, var_16_2)

	if var_16_4 and var_16_5 then
		love.graphics.push("all")
		love.graphics.setCanvas(var_16_5)
		love.graphics.origin()
		love.graphics.setScissor()
		love.graphics.setShader()
		love.graphics.clear(0, 0, 0, 0)
		love.graphics.setFont(arg_16_0)
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.print(arg_16_1, 4, 4)
		love.graphics.pop()

		local var_16_6 = var_16_5:newImageData()
		local var_16_7 = var_16_1
		local var_16_8 = var_16_2
		local var_16_9 = -1
		local var_16_10 = -1

		for iter_16_0 = 0, var_16_2 - 1 do
			for iter_16_1 = 0, var_16_1 - 1 do
				local var_16_11, var_16_12, var_16_13, var_16_14 = var_16_6:getPixel(iter_16_1, iter_16_0)

				if var_16_14 > 0.05 then
					if iter_16_1 < var_16_7 then
						var_16_7 = iter_16_1
					end

					if var_16_9 < iter_16_1 then
						var_16_9 = iter_16_1
					end

					if iter_16_0 < var_16_8 then
						var_16_8 = iter_16_0
					end

					if var_16_10 < iter_16_0 then
						var_16_10 = iter_16_0
					end
				end
			end
		end

		if var_16_7 <= var_16_9 then
			var_16_3 = {
				var_16_7 - 4,
				var_16_8 - 4,
				var_16_9 - 4,
				var_16_10 - 4
			}
		end

		var_16_6:release()
		var_16_5:release()
	end

	var_16_0[arg_16_1] = var_16_3

	return var_16_3
end

function var_0_4._updateEndlessMedalHints(arg_17_0, arg_17_1, arg_17_2)
	local var_17_0 = var_0_4.stageSelect
	local var_17_1 = var_17_0 and var_17_0.active and var_17_0.diffActive and var_17_0.phase ~= "leave" and not var_17_0.machineActive and var_0_4.isEndlessWindow() and (not var_0_4.exitConfirm or not var_0_4.exitConfirm.active) and not var_0_4.collection.isOpen()

	for iter_17_0, iter_17_1 in pairs(var_0_4._endlessMedalHints or {}) do
		local var_17_2 = var_17_1 and iter_17_1.seen and iter_17_1.stage == var_17_0.selectedStage and iter_17_1.alpha > 0.95
		local var_17_3 = var_17_2 and arg_17_1 and arg_17_2 and arg_17_1 >= iter_17_1.x and arg_17_1 < iter_17_1.x + iter_17_1.w and arg_17_2 >= iter_17_1.y and arg_17_2 < iter_17_1.y + iter_17_1.h

		iter_17_1.hovered = var_17_3 == true
		iter_17_1.progress = iter_17_1.progress + ((var_17_3 and 1 or 0) - iter_17_1.progress) * (1 - math.exp(-arg_17_0 * 14))

		if not var_17_2 then
			iter_17_1.progress = 0
		end

		iter_17_1.seen = false
	end
end

function var_0_4._markEndlessMedal(arg_18_0, arg_18_1, arg_18_2, arg_18_3, arg_18_4, arg_18_5, arg_18_6, arg_18_7)
	var_0_4._endlessMedalHints = var_0_4._endlessMedalHints or {}

	local var_18_0 = var_0_4._endlessMedalHints
	local var_18_1 = var_18_0[arg_18_0] or {
		progress = 0
	}

	var_18_0[arg_18_0] = var_18_1
	var_18_1.x, var_18_1.y, var_18_1.w, var_18_1.h = arg_18_3, arg_18_4, arg_18_5, arg_18_6
	var_18_1.stage, var_18_1.wave, var_18_1.alpha, var_18_1.seen = arg_18_1, arg_18_2, arg_18_7, true

	if arg_18_7 > 0.95 and Controller and Controller.mark then
		Controller.mark("stage", "endless_medal_" .. arg_18_0, arg_18_3, arg_18_4, arg_18_5, arg_18_6)
	end

	return var_18_1.hovered
end

function var_0_4._drawEndlessMedalHints(arg_19_0)
	local var_19_0 = var_0_4.stageSelect

	if not var_19_0 or not var_19_0.active or not var_19_0.diffActive or not var_0_4.isEndlessWindow() then
		return
	end

	local var_19_1 = arg_19_0.menuSettings and arg_19_0.menuSettings.language or "ko"
	local var_19_2 = require("src.ui.widgets").text_fit

	for iter_19_0, iter_19_1 in ipairs(var_0_67) do
		local var_19_3 = var_0_4._endlessMedalHints and var_0_4._endlessMedalHints[iter_19_1]

		if var_19_3 and var_19_3.seen and var_19_3.stage == var_19_0.selectedStage and var_19_3.progress > 0.02 then
			local var_19_4 = var_0_2.getText("endless_medal_wave_hint", var_19_1):gsub("{wave}", tostring(var_19_3.wave))
			local var_19_5 = arg_19_0.font or var_0_7 or love.graphics.getFont()
			local var_19_6 = 6
			local var_19_7 = 4
			local var_19_8 = math.min(arg_19_0.virtual.W - 32, var_19_5:getWidth(var_19_4) + var_19_6 * 2)
			local var_19_9 = var_19_2.fit(var_19_4, var_19_8 - var_19_6 * 2, var_19_5, {
				maxLines = 2,
				lang = var_19_1
			})
			local var_19_10 = math.ceil(var_19_9.font:getHeight() * (var_19_9.scale or 1) * #var_19_9.lines + 2 * (#var_19_9.lines - 1) + var_19_7 * 2)
			local var_19_11 = math.floor(math.max(8, math.min(arg_19_0.virtual.W - var_19_8 - 8, var_19_3.x + var_19_3.w / 2 - var_19_8 / 2)))
			local var_19_12 = math.floor(math.max(8, var_19_3.y - var_19_10 - 4 + 4 * (1 - var_19_3.progress)))
			local var_19_13 = var_19_3.progress * var_19_3.alpha

			love.graphics.push("all")

			local var_19_14 = {
				0,
				0,
				0,
				0.98 * var_19_13
			}

			if not arg_19_0.tooltip or not arg_19_0.tooltip.drawPixelRoundedRect then
				love.graphics.setColor(var_19_14)
				love.graphics.rectangle("fill", var_19_11, var_19_12, var_19_8, var_19_10)
			else
				arg_19_0.tooltip:drawPixelRoundedRect(var_19_11, var_19_12, var_19_8, var_19_10, var_19_14, nil)
			end

			love.graphics.setColor(1, 0.9, 0.5, var_19_13)
			var_19_2.draw(var_19_9, var_19_11 + var_19_6, var_19_12 + var_19_7, var_19_8 - var_19_6 * 2, var_19_10 - var_19_7 * 2, {
				dy = -1,
				align = "center",
				key = "endless_medal_" .. iter_19_1
			})
			love.graphics.pop()
		end
	end
end

function var_0_4._drawEndlessBestLook(arg_20_0, arg_20_1, arg_20_2, arg_20_3, arg_20_4, arg_20_5, arg_20_6, arg_20_7, arg_20_8, arg_20_9)
	local var_20_0 = require("src.game.endless")
	local var_20_1 = tonumber(arg_20_1 and arg_20_1.wave) or 0
	local var_20_2 = math.floor(arg_20_3 - arg_20_7 * math.abs(arg_20_5) * 0.5 + 0.5)
	local var_20_3 = math.floor(arg_20_3 + arg_20_7 * math.abs(arg_20_5) * 0.5 + 0.5)
	local var_20_4 = {}

	for iter_20_0, iter_20_1 in ipairs(var_20_0.MEDALS) do
		if var_20_1 >= iter_20_1.wave then
			var_20_4[iter_20_1.id] = true
		end
	end

	local var_20_5 = (#var_0_67 - 1) * var_0_69.step + 12 * var_0_69.medal
	local var_20_6 = math.floor(arg_20_2 - 0.5 - var_20_5 / 2 + 0.5)
	local var_20_7 = var_20_2 - var_0_69.gap - 1

	for iter_20_2, iter_20_3 in ipairs(var_0_67) do
		local var_20_8 = var_0_4._endlessMedalImage(iter_20_3)

		if var_20_8 then
			local var_20_9 = var_0_4._markEndlessMedal(iter_20_3, arg_20_0, var_20_0.MEDALS[iter_20_2].wave, var_20_6 + (iter_20_2 - 1) * var_0_69.step, var_20_7 + 1 - 14 * var_0_69.medal, 12 * var_0_69.medal, 14 * var_0_69.medal, arg_20_8)

			if var_20_4[iter_20_3] then
				love.graphics.setColor(1, 1, 1, arg_20_8)
			elseif var_20_9 then
				love.graphics.setColor(0.45, 0.38, 0.5, arg_20_8)
			else
				love.graphics.setColor(0.2, 0.16, 0.24, 0.85 * arg_20_8)
			end

			love.graphics.draw(var_20_8, var_20_6 + (iter_20_2 - 1) * var_0_69.step - 2 * var_0_69.medal, var_20_7 + 1 - 15 * var_0_69.medal, 0, var_0_69.medal, var_0_69.medal)
		end
	end

	if not arg_20_1 then
		var_0_4._drawEndlessPlace(arg_20_0, arg_20_2, var_20_3 + var_0_69.gap, arg_20_8, arg_20_9)

		return
	end

	local var_20_10 = var_0_2.getText("endless_best_label", arg_20_9)
	local var_20_11 = tostring(arg_20_1.wave or 0)
	local var_20_12 = var_0_71(var_0_7, var_20_10)
	local var_20_13 = var_0_71(var_0_7, var_20_11)
	local var_20_14 = var_20_12[3] - var_20_12[1] + 1
	local var_20_15 = var_20_13[3] - var_20_13[1] + 1
	local var_20_16 = math.floor(arg_20_2 - 0.5 - (var_20_14 + var_0_69.labelGap + var_20_15) / 2 + 0.5)
	local var_20_17 = var_20_3 + var_0_69.gap + 1 - math.min(var_20_12[2], var_20_13[2])

	var_0_70(var_0_7, var_20_10, var_20_16 - var_20_12[1], var_20_17, {
		0.84,
		0.76,
		0.66
	}, arg_20_8)
	var_0_70(var_0_7, var_20_11, var_20_16 + var_20_14 + var_0_69.labelGap - var_20_13[1], var_20_17, {
		1,
		0.86,
		0.45
	}, arg_20_8)
	var_0_4._drawEndlessPlace(arg_20_0, arg_20_2, var_20_17 + math.max(var_20_12[4], var_20_13[4]) + var_0_69.placeGap, arg_20_8, arg_20_9)
end

function var_0_4._drawEndlessPlace(arg_21_0, arg_21_1, arg_21_2, arg_21_3, arg_21_4, arg_21_5)
	local var_21_0 = require("src.ui.ranking")
	local var_21_1 = var_21_0.myPlace(arg_21_0, arg_21_5)
	local var_21_2 = var_21_1 and var_21_0.trophyImage(var_21_1)

	if not var_21_1 or not var_21_2 then
		return
	end

	local var_21_3 = var_21_0.menuPlaceHovered(arg_21_5)
	local var_21_4, var_21_5 = var_0_2.getText("endless_rank_global_fmt", arg_21_4):match("^(.-)%%d(.*)$")
	local var_21_6

	var_21_6, var_21_5 = var_21_4 or "", var_21_5 or ""

	local var_21_7 = tostring(var_21_1)
	local var_21_8 = var_21_6 .. var_21_7 .. var_21_5

	local function var_21_9(arg_22_0)
		return _G.measureChineseMixedTextWidth and _G.measureChineseMixedTextWidth(arg_22_0, var_0_7) or var_0_7:getWidth(arg_22_0)
	end

	local var_21_10 = var_0_71(var_0_7, var_21_8)
	local var_21_11 = var_21_10[3] - var_21_10[1] + 1
	local var_21_12 = 14 + var_0_69.labelGap + var_21_11 + 4 + 3
	local var_21_13 = math.floor(arg_21_1 - 0.5 - var_21_12 / 2 + 0.5)

	love.graphics.setColor(1, 1, 1, arg_21_3)
	love.graphics.draw(var_21_2, var_21_13 - 1, arg_21_2 - 2 - (var_21_3 and 1 or 0))

	local var_21_14 = var_21_13 + 14 + var_0_69.labelGap - var_21_10[1]
	local var_21_15 = arg_21_2 + 2 - var_21_10[2]
	local var_21_16 = var_21_3 and {
		0.96,
		0.9,
		0.82
	} or {
		0.84,
		0.76,
		0.66
	}
	local var_21_17 = var_21_3 and {
		1,
		0.93,
		0.62
	} or {
		1,
		0.86,
		0.45
	}

	var_0_70(var_0_7, var_21_6, var_21_14, var_21_15, var_21_16, arg_21_3)
	var_0_70(var_0_7, var_21_7, var_21_14 + var_21_9(var_21_6 .. var_21_7) - var_21_9(var_21_7), var_21_15, var_21_17, arg_21_3)
	var_0_70(var_0_7, var_21_5, var_21_14 + var_21_9(var_21_8) - var_21_9(var_21_5), var_21_15, var_21_16, arg_21_3)

	local var_21_18 = arg_21_2 + 2 + math.floor((var_21_10[4] - var_21_10[2]) / 2)

	var_21_0.drawChevron(var_21_13 + 14 + var_0_69.labelGap + var_21_11 + 4 + (var_21_3 and 1 or 0), var_21_18 - 2, var_21_3 and var_21_17 or var_21_16, arg_21_3, true)
	var_21_0.setMenuPlace(arg_21_0, var_21_13 - 3, arg_21_2 - 2, var_21_12 + 6, 16, arg_21_3, arg_21_5)
end

function var_0_4._drawCampaignRecord(arg_23_0, arg_23_1, arg_23_2, arg_23_3, arg_23_4, arg_23_5, arg_23_6)
	if not var_0_7 or not (arg_23_6 > 0.02) then
		return
	end

	local var_23_0 = var_0_5 and var_0_5.menuSettings and var_0_5.menuSettings.language or "ko"
	local var_23_1 = math.floor(arg_23_3 + arg_23_5 * math.abs(arg_23_4) * 0.5 + 0.5)
	local var_23_2 = require("src.game.run_report").campaignBest(arg_23_0, arg_23_1)
	local var_23_3 = love.graphics.getFont()

	if not not var_23_2 then
		local var_23_4 = var_0_2.getText("campaign_best_label", var_23_0)
		local var_23_5 = require("src.ui.ranking").formatClear(var_23_2)
		local var_23_6 = var_0_71(var_0_7, var_23_4)
		local var_23_7 = var_0_71(var_0_7, var_23_5)
		local var_23_8 = var_23_6[3] - var_23_6[1] + 1
		local var_23_9 = var_23_7[3] - var_23_7[1] + 1
		local var_23_10 = math.floor(arg_23_2 - 0.5 - (var_23_8 + var_0_69.labelGap + var_23_9) / 2 + 0.5)
		local var_23_11 = var_23_1 + var_0_69.gap + 1 - math.min(var_23_6[2], var_23_7[2])

		var_0_70(var_0_7, var_23_4, var_23_10 - var_23_6[1], var_23_11, {
			0.84,
			0.76,
			0.66
		}, arg_23_6)
		var_0_70(var_0_7, var_23_5, var_23_10 + var_23_8 + var_0_69.labelGap - var_23_7[1], var_23_11, {
			1,
			0.86,
			0.45
		}, arg_23_6)
		var_0_4._drawEndlessPlace(arg_23_0, arg_23_2, var_23_11 + math.max(var_23_6[4], var_23_7[4]) + var_0_69.placeGap, arg_23_6, var_23_0, arg_23_1)
	else
		var_0_4._drawEndlessPlace(arg_23_0, arg_23_2, var_23_1 + var_0_69.gap, arg_23_6, var_23_0, arg_23_1)
	end

	if var_23_3 then
		love.graphics.setFont(var_23_3)
	end
end

function var_0_4._drawEndlessCardRecord(arg_24_0, arg_24_1, arg_24_2, arg_24_3, arg_24_4, arg_24_5, arg_24_6, arg_24_7, arg_24_8)
	local var_24_0 = require("src.game.endless")
	local var_24_1 = var_24_0.best(arg_24_0)

	if not var_0_7 or not (arg_24_7 > 0.02) then
		return
	end

	local var_24_2 = var_0_5 and var_0_5.menuSettings and var_0_5.menuSettings.language or "ko"
	local var_24_3 = love.graphics.getFont()

	love.graphics.setFont(var_0_7)
	var_0_4._drawEndlessBestLook(arg_24_0, var_24_1, arg_24_1, arg_24_2, arg_24_3, arg_24_4, arg_24_5, arg_24_6, arg_24_7, var_24_2)
	love.graphics.setFont(var_0_7)

	local var_24_4 = var_24_0.recent(arg_24_0)

	if arg_24_8 and #var_24_4 > 0 then
		local var_24_5 = var_0_2.getText("endless_recent_label", var_24_2)
		local var_24_6 = {}

		for iter_24_0 = 1, math.min(5, #var_24_4) do
			var_24_6[iter_24_0] = var_0_4.endlessRecordText(var_24_4[iter_24_0], var_24_2)
		end

		local var_24_7 = 8
		local var_24_8 = 6
		local var_24_9 = var_0_7:getHeight() + 4
		local var_24_10 = var_0_7:getWidth(var_24_5)

		for iter_24_1, iter_24_2 in ipairs(var_24_6) do
			var_24_10 = math.max(var_24_10, var_0_7:getWidth(iter_24_2))
		end

		local var_24_11 = math.ceil(var_24_10 + var_24_7 * 2)
		local var_24_12 = math.ceil(var_24_8 * 2 + var_24_9 * (#var_24_6 + 1) + 2)
		local var_24_13 = var_0_5 and var_0_5.virtual and var_0_5.virtual.W or 640
		local var_24_14 = math.floor(arg_24_1 + arg_24_5 * math.abs(arg_24_3) * 0.5 + 8 + 0.5)

		if var_24_14 + var_24_11 > var_24_13 - 8 then
			var_24_14 = math.floor(arg_24_1 - arg_24_5 * math.abs(arg_24_3) * 0.5 - 8 - var_24_11 + 0.5)
		end

		local var_24_15 = math.floor(arg_24_2 - var_24_12 * 0.5 + 0.5)
		local var_24_16 = {
			0.06,
			0.05,
			0.08,
			0.92 * arg_24_7
		}
		local var_24_17 = var_0_5 and var_0_5.tooltip

		if var_24_17 and var_24_17.drawPixelRoundedRect then
			var_24_17:drawPixelRoundedRect(var_24_14, var_24_15, var_24_11, var_24_12, var_24_16, var_24_16)
		else
			love.graphics.setColor(var_24_16)
			love.graphics.rectangle("fill", var_24_14, var_24_15, var_24_11, var_24_12)
		end

		love.graphics.setColor(0.84, 0.76, 0.66, arg_24_7)
		love.graphics.print(var_24_5, var_24_14 + var_24_7, var_24_15 + var_24_8)

		for iter_24_3, iter_24_4 in ipairs(var_24_6) do
			local var_24_18 = var_24_4[iter_24_3]

			if not (var_24_1 ~= nil and (var_24_18 == var_24_1 or var_24_18.wave == var_24_1.wave and var_24_18.pct == var_24_1.pct and var_24_18.time == var_24_1.time)) then
				love.graphics.setColor(0.95, 0.9, 0.78, arg_24_7)
			else
				love.graphics.setColor(1, 0.86, 0.45, arg_24_7)
			end

			love.graphics.print(iter_24_4, var_24_14 + var_24_7, var_24_15 + var_24_8 + var_24_9 * iter_24_3 + 2)
		end
	end

	love.graphics.setFont(var_24_3)
	love.graphics.setColor(1, 1, 1, 1)
end

function var_0_4._endlessMedalImage(arg_25_0)
	var_0_4._endlessMedals = var_0_4._endlessMedals or {}

	local var_25_0 = var_0_4._endlessMedals

	if var_25_0[arg_25_0] ~= nil then
		return var_25_0[arg_25_0] or nil
	end

	local var_25_1 = ({
		gold = "goldmedal",
		silver = "silvermedal",
		abyss = "diamondmedal",
		bronze = "bronzemedal"
	})[arg_25_0]
	local var_25_2 = false

	if var_25_1 then
		local var_25_3, var_25_4 = pcall(love.image.newImageData, "src/sprites/icons/menu/" .. var_25_1 .. ".png")

		if var_25_3 and var_25_4 then
			local var_25_5, var_25_6 = pcall(love.graphics.newImage, var_25_4)

			if var_25_5 and var_25_6 then
				var_25_6:setFilter("nearest", "nearest")

				var_25_2 = var_25_6
			end
		end
	end

	var_25_0[arg_25_0] = var_25_2

	return var_25_2 or nil
end

function var_0_4._drawEndlessStageBest(arg_26_0, arg_26_1, arg_26_2, arg_26_3, arg_26_4, arg_26_5, arg_26_6, arg_26_7, arg_26_8)
	if arg_26_8 <= 0.02 then
		return
	end

	local var_26_0 = require("src.game.endless")
	local var_26_1 = var_26_0.best(arg_26_0)
	local var_26_2 = tonumber(var_26_1 and var_26_1.wave) or 0

	love.graphics.push()
	love.graphics.translate(arg_26_1, arg_26_2)
	love.graphics.rotate(arg_26_3 or 0)
	love.graphics.scale(arg_26_4, arg_26_5)
	love.graphics.setColor(1, 1, 1, arg_26_8)

	local var_26_3 = 0

	for iter_26_0, iter_26_1 in ipairs(var_26_0.MEDALS) do
		local var_26_4 = var_26_2 >= iter_26_1.wave and var_0_4._endlessMedalImage(iter_26_1.id)

		if var_26_4 then
			local var_26_5, var_26_6 = var_26_4:getDimensions()

			love.graphics.draw(var_26_4, -arg_26_6 * 0.5 + 21 + var_26_3 * 16, -arg_26_7 * 0.5 + 24, 0, 1.8, 1.8, var_26_5 * 0.5, var_26_6 * 0.5)

			var_26_3 = var_26_3 + 1
		end
	end

	love.graphics.pop()
	love.graphics.setColor(1, 1, 1, 1)
end

function var_0_4.getRunSave(arg_27_0)
	local var_27_0 = math.max(1, math.floor(tonumber(arg_27_0 or 1) or 1))

	if var_0_4.isEndlessWindow() then
		return require("src.game.endless").slot(var_27_0)
	end

	local var_27_1 = var_0_4.stageSelect and var_0_4.stageSelect.runSaves

	return type(var_27_1) == "table" and var_27_1[var_27_0] or nil
end

local var_0_72
local var_0_73
local var_0_74
local var_0_75
local var_0_76 = false
local var_0_77
local var_0_78 = 0
local var_0_79 = "https://t.me/MaDxPortHub"

local function var_0_80(arg_28_0, arg_28_1, arg_28_2)
	if not arg_28_0.rect then
		return false
	end

	local var_28_0 = var_0_78
	local var_28_1 = arg_28_0.rect.x - var_28_0
	local var_28_2 = arg_28_0.rect.y - var_28_0
	local var_28_3 = arg_28_0.rect.w + var_28_0 * 2
	local var_28_4 = arg_28_0.rect.h + var_28_0 * 2

	return var_28_1 <= arg_28_1 and arg_28_1 <= var_28_1 + var_28_3 and var_28_2 <= arg_28_2 and arg_28_2 <= var_28_2 + var_28_4
end

local function var_0_81(arg_29_0, arg_29_1, arg_29_2)
	local var_29_0
	local var_29_1 = math.huge

	for iter_29_0, iter_29_1 in ipairs(arg_29_0) do
		if var_0_80(iter_29_1, arg_29_1, arg_29_2) then
			local var_29_2 = iter_29_1.rect
			local var_29_3 = var_29_2.x + var_29_2.w * 0.5
			local var_29_4 = var_29_2.y + var_29_2.h * 0.5
			local var_29_5 = arg_29_1 - var_29_3
			local var_29_6 = arg_29_2 - var_29_4
			local var_29_7 = var_29_5 * var_29_5 + var_29_6 * var_29_6

			if var_29_7 < var_29_1 then
				var_29_1 = var_29_7
				var_29_0 = iter_29_0
			end
		end
	end

	return var_29_0
end

local function var_0_82(arg_30_0, arg_30_1, arg_30_2, arg_30_3, arg_30_4, arg_30_5)
	local var_30_0 = tonumber(arg_30_0.iconScale) or tonumber(arg_30_0.drawMul) or 1.5
	local var_30_1 = tonumber(arg_30_0.labelGapPx) or 6
	local var_30_2 = tonumber(arg_30_0.labelScale) or 1.1
	local var_30_3, var_30_4 = arg_30_1:getDimensions()
	local var_30_5 = arg_30_3:getWidth(arg_30_2)
	local var_30_6 = var_30_5 * var_30_2
	local var_30_7 = arg_30_3:getHeight() * var_30_2
	local var_30_8 = var_30_3 * var_30_0
	local var_30_9 = var_30_4 * var_30_0

	return {
		iconScreenCx = arg_30_4,
		iconScreenCy = arg_30_5,
		hitBlockW = math.max(var_30_8, var_30_6),
		hitBlockH = var_30_9 + var_30_1 + var_30_7,
		idleIconW = var_30_8,
		idleIconH = var_30_9,
		iconBaseScale = var_30_0,
		labelGap = var_30_1,
		labelScale = var_30_2,
		labelOffsetX = tonumber(arg_30_0.labelOffsetX) or 0,
		localLabelY = var_30_9 / 2 + var_30_1,
		rawTextW = var_30_5,
		texHalfW = var_30_3 / 2,
		texHalfH = var_30_4 / 2
	}
end

local function var_0_83(arg_31_0, arg_31_1, arg_31_2, arg_31_3, arg_31_4)
	local var_31_0 = tonumber(arg_31_4.iconScale) or tonumber(arg_31_4.drawMul) or 1.5
	local var_31_1 = arg_31_3:getDimensions() * var_31_0
	local var_31_2 = tonumber(arg_31_2) or 24

	return math.floor(arg_31_0.iconScreenCx + arg_31_1 / 2 + var_31_2 + var_31_1 / 2 + (tonumber(arg_31_4.offsetX) or 0)), var_31_1
end

local function var_0_84(arg_32_0, arg_32_1, arg_32_2, arg_32_3, arg_32_4, arg_32_5, arg_32_6, arg_32_7)
	local var_32_0 = arg_32_6 or 0
	local var_32_1 = arg_32_7 and arg_32_4 * 0.55 or arg_32_4

	love.graphics.push()
	love.graphics.translate(arg_32_0.iconScreenCx + var_32_0, arg_32_0.iconScreenCy)
	love.graphics.scale(arg_32_5, arg_32_5)
	love.graphics.setColor(1, 1, 1, var_32_1)

	local var_32_2, var_32_3 = arg_32_1:getDimensions()

	love.graphics.draw(arg_32_1, 0, 0, 0, arg_32_0.iconBaseScale, arg_32_0.iconBaseScale, math.floor(var_32_2 / 2), math.floor(var_32_3 / 2))
	love.graphics.print(arg_32_2, arg_32_0.labelOffsetX, arg_32_0.localLabelY, 0, arg_32_0.labelScale, arg_32_0.labelScale, arg_32_0.rawTextW * 0.5, 0)
	love.graphics.pop()

	local var_32_4 = arg_32_0.hitBlockW * arg_32_5
	local var_32_5 = arg_32_0.hitBlockH * arg_32_5

	return {
		x = arg_32_0.iconScreenCx - var_32_4 / 2,
		y = math.floor(arg_32_0.iconScreenCy - arg_32_0.idleIconH / 2 * arg_32_5),
		w = var_32_4,
		h = var_32_5
	}
end

local function var_0_85(arg_33_0, arg_33_1, arg_33_2, arg_33_3, arg_33_4, arg_33_5, arg_33_6)
	arg_33_0 = arg_33_0 or {
		scale = 1
	}

	if not arg_33_1 then
		return arg_33_0
	end

	local var_33_0 = arg_33_5 == 0 and arg_33_3 >= arg_33_1.x and arg_33_3 <= arg_33_1.x + arg_33_1.w and arg_33_4 >= arg_33_1.y and arg_33_4 <= arg_33_1.y + arg_33_1.h

	if var_33_0 and arg_33_6 then
		arg_33_6()
	end

	local var_33_1 = 1

	if arg_33_0.pressed and arg_33_5 == 0 then
		var_33_1 = 0.9130434782608696
		arg_33_0.scale = arg_33_0.scale + (var_33_1 - arg_33_0.scale) * math.min(1, arg_33_2 * 20)
	elseif var_33_0 then
		var_33_1 = 1.1304347826086958
		arg_33_0.scale = arg_33_0.scale + (var_33_1 - arg_33_0.scale) * math.min(1, arg_33_2 * 12)
	else
		arg_33_0.scale = arg_33_0.scale + (var_33_1 - arg_33_0.scale) * math.min(1, arg_33_2 * 10)
	end

	if arg_33_5 > 0 then
		arg_33_0.pressed = false
	end

	return arg_33_0
end

var_0_4.stageSelect = {
	phase = "idle",
	diffActive = false,
	saveSlotAppearTimer = 0,
	diffV = 0,
	diffTargetY = 0,
	diffY = 0,
	saveSlotAppearProg = 0,
	pageTo = 1,
	pageFrom = 1,
	pageSlideDir = 0,
	pageSlideDur = 0.56,
	pageSlideT = 0,
	stagePage = 1,
	maxStages = 6,
	hoverGraceT = 0,
	active = false,
	y = 0,
	saveSlotClickFeedback = 0,
	saveSlotPressedProg = 0,
	saveSlotPressed = false,
	saveSlotHovered = false,
	snapEps = 0.5,
	v = 0,
	targetY = 0,
	saveSlotHoverProg = 0,
	pageArrow = {
		hovered = false,
		scale = 1
	},
	back = {
		alphaVel = 0,
		scale = 0.9,
		pressed = false,
		alpha = 0
	},
	runSaves = {}
}
var_0_4._menuFadeAlpha = 1
var_0_4._menuLogoOffsetY = 0
var_0_4._menuButtonsOffsetY = 0
var_0_4._stageSelectFlow = {
	showDur = 0.22,
	t = 0,
	floatButtonsPx = 18,
	active = false,
	gapDur = 0.02,
	phase = "idle",
	hideDur = 0.3,
	floatLogoPx = 18
}

local function var_0_86(arg_34_0, arg_34_1, arg_34_2)
	if arg_34_0 < arg_34_1 then
		return arg_34_1
	end

	if arg_34_2 < arg_34_0 then
		return arg_34_2
	end

	return arg_34_0
end

local function var_0_87()
	local var_35_0 = 32
	local var_35_1 = var_0_5

	if var_35_1 and var_35_1.battle and var_35_1.battle.allySize32 and var_35_1.battle.allySize32 > 0 then
		local var_35_2 = math.max(var_35_0, math.floor(var_35_1.battle.allySize32 / var_35_0) * var_35_0)

		return math.max(1, math.floor(var_35_2 / var_35_0))
	end

	return 2
end

local function var_0_88(arg_36_0, arg_36_1, arg_36_2)
	return arg_36_0 + (arg_36_1 - arg_36_0) * var_0_86(arg_36_2, 0, 1)
end

local function var_0_89(arg_37_0)
	arg_37_0 = var_0_86(arg_37_0, 0, 1)

	return 1 - (1 - arg_37_0)^3
end

local function var_0_90(arg_38_0)
	arg_38_0 = var_0_86(arg_38_0, 0, 1)

	if not (arg_38_0 < 0.5) then
		return 1 - (-2 * arg_38_0 + 2)^3 / 2
	else
		return 4 * arg_38_0 * arg_38_0 * arg_38_0
	end
end

local var_0_91 = {
	state = "done",
	startY = -80,
	y = -80,
	direction = "in",
	overshoot = 5,
	outDur = 0.48,
	totalDur = 0.72,
	t = 0,
	targetY = 25
}

local function var_0_92(arg_39_0, arg_39_1)
	if not arg_39_0 or arg_39_0.state ~= "anim" then
		return arg_39_0 and (arg_39_0.y or arg_39_0.targetY or 0) or 0, 1
	end

	arg_39_0.t = (arg_39_0.t or 0) + (arg_39_1 or 0)

	local var_39_0 = math.min(1, arg_39_0.t / math.max(0.001, arg_39_0.totalDur or 0.9))
	local var_39_1 = (arg_39_0.targetY or 0) - (arg_39_0.startY or 0) + (arg_39_0.overshoot or 0)

	if not (var_39_0 < 0.7) then
		local var_39_2 = (var_39_0 - 0.7) / 0.3
		local var_39_3 = var_39_2 * var_39_2 * (3 - 2 * var_39_2)

		arg_39_0.y = (arg_39_0.startY or 0) + var_39_1 - (arg_39_0.overshoot or 0) * var_39_3
	else
		local var_39_4 = var_39_0 / 0.7
		local var_39_5 = 1 - math.pow(1 - var_39_4, 2)

		arg_39_0.y = (arg_39_0.startY or 0) + var_39_1 * var_39_5
	end

	if var_39_0 >= 1 then
		arg_39_0.state = "idle"
		arg_39_0.y = arg_39_0.targetY or 0
	end

	local var_39_6 = var_0_86(var_39_0 * 1.35, 0, 1)

	return arg_39_0.y, var_39_6
end

local function var_0_93(arg_40_0)
	arg_40_0 = arg_40_0 or {}
	var_0_91.startY = tonumber(arg_40_0.startY) or -80
	var_0_91.targetY = tonumber(arg_40_0.targetY) or 25
	var_0_91.totalDur = tonumber(arg_40_0.totalDur) or 0.72
	var_0_91.outDur = tonumber(arg_40_0.outDur) or 0.48
	var_0_91.overshoot = tonumber(arg_40_0.overshoot) or 5
end

local function var_0_94(arg_41_0)
	if not arg_41_0 then
		return 0.72
	end

	if arg_41_0.direction == "out" then
		return math.max(0.001, arg_41_0.outDur or arg_41_0.totalDur or 0.48)
	end

	return math.max(0.001, arg_41_0.totalDur or 0.72)
end

local function var_0_95(arg_42_0, arg_42_1)
	local var_42_0 = arg_42_0.startY or 0
	local var_42_1 = arg_42_0.targetY or 0
	local var_42_2 = arg_42_0.overshoot or 0
	local var_42_3 = var_42_1 - var_42_0 + var_42_2

	if arg_42_1 < 0.7 then
		local var_42_4 = arg_42_1 / 0.7

		return var_42_0 + var_42_3 * (1 - math.pow(1 - var_42_4, 2))
	end

	local var_42_5 = (arg_42_1 - 0.7) / 0.3
	local var_42_6 = var_42_5 * var_42_5 * (3 - 2 * var_42_5)

	return var_42_0 + var_42_3 - var_42_2 * var_42_6
end

local function var_0_96(arg_43_0, arg_43_1)
	arg_43_1 = math.min(1, math.max(0, arg_43_1 or 0))

	if arg_43_0.direction == "out" then
		local var_43_0 = arg_43_0.targetY or 0
		local var_43_1 = arg_43_0.startY or 0
		local var_43_2 = arg_43_1 * arg_43_1 * (3 - 2 * arg_43_1)

		return var_43_0 + (var_43_1 - var_43_0) * var_43_2, 1 - var_43_2
	end

	return var_0_95(arg_43_0, arg_43_1), var_0_86(arg_43_1 * 1.35, 0, 1)
end

local function var_0_97(arg_44_0)
	var_0_93(arg_44_0)

	var_0_91.direction = "in"
	var_0_91.t = 0
	var_0_91.state = "anim"
	var_0_91.y = var_0_91.startY
end

local function var_0_98(arg_45_0)
	var_0_93(arg_45_0)

	var_0_91.direction = "out"
	var_0_91.t = 0
	var_0_91.state = "anim"
	var_0_91.y = var_0_91.targetY
end

local function var_0_99(arg_46_0, arg_46_1)
	if not arg_46_0 then
		return 0, 0
	end

	if arg_46_0.state == "done" then
		return arg_46_0.y or arg_46_0.startY or 0, 0
	end

	if arg_46_0.state == "idle" then
		return arg_46_0.y or arg_46_0.targetY or 0, 1
	end

	if arg_46_0.state ~= "anim" then
		return arg_46_0.y or 0, 0
	end

	arg_46_0.t = (arg_46_0.t or 0) + (arg_46_1 or 0)

	local var_46_0 = math.min(1, arg_46_0.t / var_0_94(arg_46_0))
	local var_46_1, var_46_2 = var_0_96(arg_46_0, var_46_0)

	arg_46_0.y = var_46_1

	if var_46_0 >= 1 then
		if arg_46_0.direction ~= "out" then
			arg_46_0.state = "idle"
			arg_46_0.y = arg_46_0.targetY or 0
			var_46_2 = 1
		else
			arg_46_0.state = "done"
			arg_46_0.y = arg_46_0.startY or 0
			var_46_2 = 0
		end
	end

	return arg_46_0.y, var_46_2
end

local function var_0_100(arg_47_0)
	if not arg_47_0 then
		return 0
	end

	if arg_47_0.state == "idle" then
		return 1
	end

	if arg_47_0.state == "done" then
		return 0
	end

	if arg_47_0.state ~= "anim" then
		return 0
	end

	local var_47_0 = math.min(1, (arg_47_0.t or 0) / var_0_94(arg_47_0))
	local var_47_1, var_47_2 = var_0_96(arg_47_0, var_47_0)

	return var_47_2
end

local function var_0_101(arg_48_0)
	if not arg_48_0 or not arg_48_0.active then
		return false
	end

	local var_48_0 = math.floor(tonumber(arg_48_0.selectedStage or 0) or 0)

	if not var_0_37[var_48_0] then
		return false
	end

	return arg_48_0.diffActive or var_0_91.state == "anim"
end

local function var_0_102(arg_49_0, arg_49_1, arg_49_2, arg_49_3, arg_49_4, arg_49_5, arg_49_6, arg_49_7)
	if not arg_49_0 then
		return false
	end

	arg_49_5 = tonumber(arg_49_5 or 1) or 1

	if arg_49_5 <= 0 then
		return false
	end

	arg_49_6 = math.max(0, math.floor(tonumber(arg_49_6 or 0) or 0))
	arg_49_7 = tonumber(arg_49_7 or 0.05) or 0.05

	local var_49_0 = (arg_49_1 - arg_49_3) / arg_49_5
	local var_49_1 = (arg_49_2 - arg_49_4) / arg_49_5
	local var_49_2 = math.floor(var_49_0)
	local var_49_3 = math.floor(var_49_1)
	local var_49_4 = arg_49_0:getWidth()
	local var_49_5 = arg_49_0:getHeight()

	for iter_49_0 = -arg_49_6, arg_49_6 do
		local var_49_6 = var_49_3 + iter_49_0

		if var_49_6 >= 0 and var_49_6 < var_49_5 then
			for iter_49_1 = -arg_49_6, arg_49_6 do
				local var_49_7 = var_49_2 + iter_49_1

				if var_49_7 >= 0 and var_49_7 < var_49_4 then
					local var_49_8, var_49_9, var_49_10, var_49_11 = arg_49_0:getPixel(var_49_7, var_49_6)

					if arg_49_7 < (var_49_11 or 0) then
						return true
					end
				end
			end
		end
	end

	return false
end

local var_0_103

local function var_0_104()
	if var_0_103 then
		return var_0_103
	end

	local var_50_0 = "                extern vec2 texelStep;      // texture coord offset equal to 1 screen pixel\n                extern vec4 outlineColor;   // RGBA\n                extern float threshold;     // alpha threshold\n                extern float radiusPx;      // outline radius in px (1=1px)\n                vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n                    float a0 = Texel(tex, tc).a;\n                    if (a0 <= threshold){\n                        vec2 s = texelStep;\n                        float a1 = Texel(tex, tc + vec2( s.x, 0.0)).a;\n                        float a2 = Texel(tex, tc + vec2(-s.x, 0.0)).a;\n                        float a3 = Texel(tex, tc + vec2(0.0,  s.y)).a;\n                        float a4 = Texel(tex, tc + vec2(0.0, -s.y)).a;\n                        float a5 = Texel(tex, tc + vec2( s.x,  s.y)).a;\n                        float a6 = Texel(tex, tc + vec2(-s.x, -s.y)).a;\n                        float a7 = Texel(tex, tc + vec2( s.x, -s.y)).a;\n                        float a8 = Texel(tex, tc + vec2(-s.x,  s.y)).a;\n                        float neighbor = max(max(max(a1,a2),max(a3,a4)), max(max(a5,a6),max(a7,a8)));\n                        if (radiusPx > 1.5){\n                            vec2 t = s * 2.0;\n                            float b1 = Texel(tex, tc + vec2( t.x, 0.0)).a;\n                            float b2 = Texel(tex, tc + vec2(-t.x, 0.0)).a;\n                            float b3 = Texel(tex, tc + vec2(0.0,  t.y)).a;\n                            float b4 = Texel(tex, tc + vec2(0.0, -t.y)).a;\n                            float b5 = Texel(tex, tc + vec2( t.x,  t.y)).a;\n                            float b6 = Texel(tex, tc + vec2(-t.x, -t.y)).a;\n                            float b7 = Texel(tex, tc + vec2( t.x, -t.y)).a;\n                            float b8 = Texel(tex, tc + vec2(-t.x,  t.y)).a;\n                            float neighbor2 = max(max(max(b1,b2),max(b3,b4)), max(max(b5,b6),max(b7,b8)));\n                            neighbor = max(neighbor, neighbor2);\n                            // The cells between those rays (1-2 and 2-1 away): without them the\n                            // ring had a hole every other cell along a slanted edge.\n                            float k1 = Texel(tex, tc + vec2( s.x,  t.y)).a;\n                            float k2 = Texel(tex, tc + vec2(-s.x,  t.y)).a;\n                            float k3 = Texel(tex, tc + vec2( s.x, -t.y)).a;\n                            float k4 = Texel(tex, tc + vec2(-s.x, -t.y)).a;\n                            float k5 = Texel(tex, tc + vec2( t.x,  s.y)).a;\n                            float k6 = Texel(tex, tc + vec2(-t.x,  s.y)).a;\n                            float k7 = Texel(tex, tc + vec2( t.x, -s.y)).a;\n                            float k8 = Texel(tex, tc + vec2(-t.x, -s.y)).a;\n                            neighbor = max(neighbor, max(max(max(k1,k2),max(k3,k4)), max(max(k5,k6),max(k7,k8))));\n                        }\n                        if (neighbor > threshold){ return outlineColor; }\n                    }\n                    return vec4(0.0);\n                }\n        "

	var_0_103 = love.graphics.newShader(var_50_0)

	return var_0_103
end

local function var_0_105(arg_51_0, arg_51_1, arg_51_2)
	if not arg_51_0 or not arg_51_0.virtual or not arg_51_1 or not var_0_34 or not var_0_41 then
		return nil
	end

	local var_51_0 = arg_51_0 and arg_51_0.stageSelectOverlay and arg_51_0.stageSelectOverlay.stageCards or nil

	if var_51_0 and var_51_0.enabled == false then
		return nil
	end

	local var_51_1 = var_0_34:getWidth()
	local var_51_2 = var_0_34:getHeight()
	local var_51_3 = arg_51_0 and arg_51_0.virtual and arg_51_0.virtual.H or 720
	local var_51_4 = var_0_86(((arg_51_1.y or 0) + var_51_3) / math.max(1, var_51_3), 0, 1)

	if var_51_4 <= 0.001 then
		return nil
	end

	local var_51_5 = arg_51_0 and arg_51_0.scale or 1
	local var_51_6 = math.floor((var_51_0 and var_51_0.gapPx or 18) * var_51_5 + 0.5)
	local var_51_7 = math.floor((var_51_0 and var_51_0.offsetX or 0) * var_51_5 + 0.5)
	local var_51_8 = math.floor((var_51_0 and var_51_0.offsetY or 0) * var_51_5 + 0.5)
	local var_51_9 = var_0_41:getWidth()
	local var_51_10 = var_0_41:getHeight()
	local var_51_11 = 3
	local var_51_12 = math.floor(math.min(64 * var_51_5, var_51_1 * 0.12) + 0.5)
	local var_51_13 = math.floor(math.min(220 * var_51_5, var_51_2 * 0.4) + 0.5)
	local var_51_14 = math.floor(math.min(70 * var_51_5, var_51_2 * 0.14) + 0.5)
	local var_51_15 = var_51_12
	local var_51_16 = arg_51_2 + var_51_13
	local var_51_17 = math.max(1, var_51_1 - var_51_12 * 2)
	local var_51_18 = math.max(1, var_51_2 - var_51_13 - var_51_14)
	local var_51_19 = 1
	local var_51_20 = var_51_11 * var_51_9 * var_51_19 + (var_51_11 - 1) * var_51_6
	local var_51_21 = math.floor(var_51_15 + (var_51_17 - var_51_20) * 0.5 + var_51_7 + 0.5)
	local var_51_22 = math.floor(var_51_16 + (var_51_18 - var_51_10 * var_51_19) * 0.5 + var_51_8 + 0.5)

	return {
		alpha = var_51_4,
		x0 = var_51_21,
		y0 = var_51_22,
		cardW = var_51_9,
		cardH = var_51_10,
		cols = var_51_11,
		gap = var_51_6,
		scale = var_51_19
	}
end

local var_0_106

local function var_0_107(arg_52_0)
	local var_52_0 = math.floor(tonumber(arg_52_0 and arg_52_0.stagePage or 1) or 1)

	return var_0_86(var_52_0, 1, 2)
end

local function var_0_108(arg_53_0, arg_53_1)
	return (var_0_107(arg_53_0) - 1) * 3 + (arg_53_1 or 1)
end

local function var_0_109(arg_54_0)
	arg_54_0 = math.floor(tonumber(arg_54_0 or 0) or 0)

	return var_0_45[arg_54_0], var_0_46[arg_54_0]
end

local function var_0_110(arg_55_0, arg_55_1)
	if not arg_55_0 or not arg_55_0.stageSelectOverlay then
		return nil
	end

	if arg_55_1 == 1 then
		return arg_55_0.stageSelectOverlay.stage1Title
	elseif arg_55_1 == 2 then
		return arg_55_0.stageSelectOverlay.stage2Title
	elseif arg_55_1 == 3 then
		return arg_55_0.stageSelectOverlay.stage3Title
	elseif arg_55_1 == 4 then
		return arg_55_0.stageSelectOverlay.stage4Title
	end

	return {
		yPx = 194,
		scale = 1.15,
		offsetY = -4,
		offsetX = 0,
		enabled = true
	}
end

local function var_0_111(arg_56_0, arg_56_1)
	if not var_0_106(arg_56_1) then
		return "???"
	end

	local var_56_0 = arg_56_0 and arg_56_0.menuSettings and arg_56_0.menuSettings.language or "ko"
	local var_56_1 = var_0_110(arg_56_0, arg_56_1)

	if var_56_1 and var_56_1.text then
		return var_0_2.getText(var_56_1.text, var_56_0)
	end

	if arg_56_1 == 1 then
		return var_0_2.getText("menu_stage_1_title", var_56_0)
	end

	local var_56_2 = "menu_stage_name_" .. tostring(arg_56_1)
	local var_56_3 = var_0_2.getText(var_56_2, var_56_0)

	if var_56_3 == var_56_2 then
		var_56_3 = "Stage " .. tostring(arg_56_1)
	end

	return var_56_3
end

local function var_0_112(arg_57_0, arg_57_1, arg_57_2)
	if not arg_57_0 or not arg_57_1 or not arg_57_2 or not var_0_39 or not var_0_38 then
		return nil
	end

	local var_57_0 = var_0_107(arg_57_1) == 1 and 1 or -1
	local var_57_1 = arg_57_0.stageSelectOverlay and arg_57_0.stageSelectOverlay.title or {}
	local var_57_2 = tonumber(var_57_1.spriteScale or var_57_1.scale or 1) or 1
	local var_57_3 = math.max(1, var_0_38:getHeight() * var_57_2 * 1.15)
	local var_57_4, var_57_5 = var_0_39:getDimensions()
	local var_57_6 = var_57_3 / math.max(1, var_57_5)
	local var_57_7 = var_57_4 * var_57_6
	local var_57_8 = var_57_5 * var_57_6
	local var_57_9 = math.floor(0 * (arg_57_0 and arg_57_0.scale or 1) + 0.5)
	local var_57_10 = arg_57_2.x0
	local var_57_11 = arg_57_2.x0 + (arg_57_2.cols or 3) * arg_57_2.cardW * arg_57_2.scale + ((arg_57_2.cols or 3) - 1) * arg_57_2.gap
	local var_57_12 = var_57_0 == 1 and var_57_11 + var_57_9 + var_57_7 * 0.5 or var_57_10 - var_57_9 - var_57_7 * 0.5

	if var_0_34 then
		local var_57_13 = var_0_34:getWidth()

		var_57_12 = var_0_86(var_57_12, var_57_7 * 0.5 + 8, var_57_13 - var_57_7 * 0.5 - 8)
	end

	local var_57_14 = arg_57_2.y0 + arg_57_2.cardH * arg_57_2.scale * 0.5

	return {
		x = var_57_12 - var_57_7 * 0.5,
		y = var_57_14 - var_57_8 * 0.5,
		w = var_57_7,
		h = var_57_8,
		cx = var_57_12,
		cy = var_57_14,
		scale = var_57_6,
		dir = var_57_0
	}
end

local function var_0_113(arg_58_0)
	local var_58_0 = math.max(0.001, tonumber(arg_58_0.pageSlideDur or 0.28) or 0.28)

	return 1 - var_0_86((arg_58_0.pageSlideT or 0) / var_58_0, 0, 1)
end

local function var_0_114(arg_59_0, arg_59_1, arg_59_2)
	if not arg_59_0 or not arg_59_1 or not arg_59_2 then
		return {}
	end

	local var_59_0 = arg_59_0.virtual and arg_59_0.virtual.W or 1280
	local var_59_1 = math.min(var_59_0 * 0.42, arg_59_2.cardW * arg_59_2.scale * 1.65 + arg_59_2.gap + 36 * (arg_59_0 and arg_59_0.scale or 1))
	local var_59_2 = tonumber(arg_59_1.pageSlideDir or 0) or 0

	if (arg_59_1.pageSlideT or 0) <= 0 or var_59_2 == 0 then
		return {
			{
				scale = 1,
				x = 0,
				alpha = 1,
				page = var_0_107(arg_59_1)
			}
		}
	end

	local var_59_3 = var_0_90(var_0_113(arg_59_1))
	local var_59_4 = math.max(0, 1 - var_59_3 * 1.8)
	local var_59_5 = var_0_86((var_59_3 - 0.08) / 0.72, 0, 1)
	local var_59_6 = -var_59_2 * var_59_1 * var_59_3
	local var_59_7 = var_59_2 * var_59_1 * (1 - var_59_3)
	local var_59_8 = {
		{
			y = 0,
			page = arg_59_1.pageFrom or var_0_107(arg_59_1),
			x = var_59_6,
			alpha = var_59_4,
			scale = 1 - 0.035 * var_59_3
		},
		{
			y = 0,
			page = arg_59_1.pageTo or var_0_107(arg_59_1),
			x = var_59_7,
			alpha = var_59_5,
			scale = 0.965 + 0.035 * var_59_3
		}
	}

	if (var_59_8[1].page or 1) < 1 then
		table.remove(var_59_8, 1)
	end

	if (var_59_8[#var_59_8].page or 1) < 1 then
		table.remove(var_59_8, #var_59_8)
	end

	return var_59_8
end

local function var_0_115(arg_60_0)
	if not arg_60_0 then
		return 1
	end

	if (arg_60_0.pageSlideT or 0) <= 0 or (arg_60_0.pageSlideDir or 0) == 0 then
		return var_0_107(arg_60_0)
	end

	local var_60_0 = var_0_90(var_0_113(arg_60_0))
	local var_60_1 = tonumber(arg_60_0.pageFrom or var_0_107(arg_60_0)) or 1

	return var_60_1 + ((tonumber(arg_60_0.pageTo or var_0_107(arg_60_0)) or var_60_1) - var_60_1) * var_60_0
end

local function var_0_116(arg_61_0, arg_61_1)
	if not arg_61_0 then
		return
	end

	local var_61_0 = var_0_107(arg_61_0)

	arg_61_1 = var_0_86(math.floor(tonumber(arg_61_1 or var_61_0) or var_61_0), 1, 2)

	if arg_61_1 == var_61_0 then
		return
	end

	arg_61_0.pageFrom = var_61_0
	arg_61_0.pageTo = arg_61_1
	arg_61_0.stagePage = arg_61_1
	arg_61_0.pageSlideDir = var_61_0 < arg_61_1 and 1 or -1
	arg_61_0.pageSlideT = arg_61_0.pageSlideDur or 0.28
	arg_61_0.hoveredIndex = nil
	arg_61_0.pressedIndex = nil
	arg_61_0.stageRects = nil
	arg_61_0.hoverGraceT = 0
end

function var_0_4.padStagePage(arg_62_0)
	local var_62_0 = var_0_4.stageSelect

	if not var_62_0 or not var_62_0.active or var_62_0.diffActive or var_62_0.phase == "leave" then
		return false
	end

	if (var_62_0.pageSlideT or 0) > 0 or not var_62_0.pageArrow or not var_62_0.pageArrow.rect then
		return false
	end

	local var_62_1 = var_0_107(var_62_0)
	local var_62_2 = var_0_86(var_62_1 + (arg_62_0 or 0), 1, 2)

	if var_62_2 == var_62_1 then
		return false
	end

	if var_0_30 then
		if var_0_30:isPlaying() then
			var_0_30:stop()
		end

		var_0_30:play()
	end

	var_0_116(var_62_0, var_62_2)

	return true
end

local function var_0_117(arg_63_0, arg_63_1)
	if not arg_63_0 or not arg_63_0.virtual or not var_0_34 or not var_0_47 then
		return nil
	end

	local var_63_0 = arg_63_0 and arg_63_0.scale or 1
	local var_63_1 = var_0_34:getWidth()
	local var_63_2 = var_0_34:getHeight()

	if not arg_63_0 or not arg_63_0.virtual or not arg_63_0.virtual.H then
		local var_63_3 = 720
	end

	local var_63_4 = var_0_47:getWidth()
	local var_63_5 = var_0_47:getHeight()
	local var_63_6 = 3
	local var_63_7 = arg_63_0 and arg_63_0.stageSelectOverlay and arg_63_0.stageSelectOverlay.difficultySelect or {}
	local var_63_8 = math.floor((var_63_7.gapPx or 18) * var_63_0 + 0.5)
	local var_63_9 = math.floor((var_63_7.offsetX or 0) * var_63_0 + 0.5)
	local var_63_10 = math.floor((var_63_7.offsetY or 0) * var_63_0 + 0.5)
	local var_63_11 = math.floor(math.min(64 * var_63_0, var_63_1 * 0.12) + 0.5)
	local var_63_12 = math.floor(math.min(220 * var_63_0, var_63_2 * 0.4) + 0.5)
	local var_63_13 = math.floor(math.min(70 * var_63_0, var_63_2 * 0.14) + 0.5)
	local var_63_14 = var_63_11
	local var_63_15 = arg_63_1 + var_63_12
	local var_63_16 = math.max(1, var_63_1 - var_63_11 * 2)
	local var_63_17 = math.max(1, var_63_2 - var_63_12 - var_63_13)
	local var_63_18 = tonumber(var_63_7.scale or 1)
	local var_63_19 = var_63_6 * var_63_4 * var_63_18 + (var_63_6 - 1) * var_63_8
	local var_63_20 = math.floor(var_63_14 + (var_63_16 - var_63_19) * 0.5 + var_63_9 + 0.5)
	local var_63_21 = math.floor(var_63_15 + (var_63_17 - var_63_5 * var_63_18) * 0.5 + var_63_10 + 0.5)

	return {
		x0 = var_63_20,
		y0 = var_63_21,
		cardW = var_63_4,
		cardH = var_63_5,
		cols = var_63_6,
		gap = var_63_8,
		scale = var_63_18
	}
end

local function var_0_118(arg_64_0)
	if not arg_64_0 or not arg_64_0.virtual or not var_0_56 then
		return nil
	end

	local var_64_0 = arg_64_0.stageSelectOverlay and arg_64_0.stageSelectOverlay.runSaveSlot or {}
	local var_64_1 = math.max(0.5, tonumber(var_64_0.scale or 1.5) or 1.5)
	local var_64_2, var_64_3 = var_0_56:getDimensions()
	local var_64_4 = arg_64_0.virtual.W or 1280
	local var_64_5 = arg_64_0.virtual.H or 720
	local var_64_6 = math.floor((var_64_4 - var_64_2 * var_64_1) * 0.5 + (tonumber(var_64_0.offsetX or 0) or 0) + 0.5)
	local var_64_7 = math.floor(var_64_5 - var_64_3 * var_64_1 - (tonumber(var_64_0.bottomMargin or 42) or 42) + (tonumber(var_64_0.offsetY or 0) or 0) + 0.5)

	return {
		x = var_64_6,
		y = var_64_7,
		w = var_64_2 * var_64_1,
		h = var_64_3 * var_64_1,
		scale = var_64_1
	}
end

local function var_0_119(arg_65_0, arg_65_1, arg_65_2, arg_65_3, arg_65_4)
	if not arg_65_0 or not arg_65_1 or not arg_65_1.active then
		return nil
	end

	local var_65_0 = math.floor((arg_65_1.y or 0) + 0.5)
	local var_65_1 = var_0_105(arg_65_0, arg_65_1, var_65_0)

	if not var_65_1 then
		return nil
	end

	for iter_65_0 = 1, var_65_1.cols or 3 do
		local var_65_2 = var_65_1.x0 + (iter_65_0 - 1) * (var_65_1.cardW * var_65_1.scale + var_65_1.gap)
		local var_65_3 = var_65_1.y0
		local var_65_4 = var_0_108(arg_65_1, iter_65_0)
		local var_65_5, var_65_6 = var_0_109(var_65_4)
		local var_65_7
		local var_65_8

		if var_65_5 then
			local var_65_9 = var_65_5:getWidth()
			local var_65_10 = var_65_5:getHeight()

			var_65_7 = math.floor(var_65_2 + (var_65_1.cardW * var_65_1.scale - var_65_9 * var_65_1.scale) * 0.5 + 0.5)
			var_65_8 = math.floor(var_65_3 + (var_65_1.cardH * var_65_1.scale - var_65_10 * var_65_1.scale) * 0.5 + 0.5)
		end

		local var_65_11 = iter_65_0 == 1 and var_0_43 or var_0_44

		if not var_65_11 then
			local var_65_12 = var_65_1.cardW * var_65_1.scale
			local var_65_13 = var_65_1.cardH * var_65_1.scale

			if var_65_2 <= arg_65_2 and arg_65_2 <= var_65_2 + var_65_12 and var_65_3 <= arg_65_3 and arg_65_3 <= var_65_3 + var_65_13 then
				return iter_65_0
			end
		else
			if var_0_102(var_65_11, arg_65_2, arg_65_3, var_65_2, var_65_3, var_65_1.scale, 3, 0.05) then
				return iter_65_0
			end

			if var_65_6 and var_65_7 and var_65_8 and var_0_102(var_65_6, arg_65_2, arg_65_3, var_65_7, var_65_8, var_65_1.scale, 3, 0.05) then
				return iter_65_0
			end
		end
	end

	return nil
end

local function var_0_120(arg_66_0, arg_66_1)
	if not arg_66_0 or not arg_66_0.virtual then
		return
	end

	local var_66_0 = var_0_4.stageSelect

	var_66_0.active = true
	var_66_0.phase = "enter"
	var_66_0.selectedStage = nil
	var_66_0.stageRects = nil
	var_66_0.pressedIndex = nil
	var_66_0.hoveredIndex = nil
	var_66_0.hoverProg = nil
	var_66_0.pressedProg = nil
	var_66_0.clickFeedbacks = nil
	var_66_0.shakeFeedbacks = nil
	var_66_0.hoverGraceT = 0
	var_66_0.stagePage = 1
	var_66_0.pagePressed = nil
	var_66_0.pageSlideT = 0
	var_66_0.pageSlideDir = 0
	var_66_0.pageFrom = 1
	var_66_0.pageTo = 1
	var_66_0.pageArrow = var_66_0.pageArrow or {
		hovered = false,
		scale = 1
	}
	var_66_0.pageArrow.rect = nil
	var_66_0.pageArrow.hovered = false
	var_66_0.pageArrow.scale = 1
	var_66_0.diffActive = false
	var_66_0.machineActive = false
	var_66_0.machineClosing = false
	var_66_0.endless = arg_66_1 and arg_66_1.endless == true or var_66_0.pendingEndless == true
	var_66_0.pendingEndless = nil

	require("src.ui.flow").machine_select.reset()

	var_66_0.diffY = arg_66_0.virtual.H
	var_66_0.diffTargetY = arg_66_0.virtual.H
	var_66_0.diffV = 0
	var_66_0.diffAppearT = 0
	var_66_0.diffAppearProg = {
		0,
		0,
		0
	}
	var_66_0.saveSlotAppearTimer = 0
	var_66_0.saveSlotAppearProg = 0
	var_66_0.saveSlotRect = nil
	var_66_0.saveSlotHovered = false
	var_66_0.saveSlotPressed = false
	var_66_0.saveSlotHoverProg = 0
	var_66_0.saveSlotPressedProg = 0
	var_66_0.saveSlotClickFeedback = 0

	if var_66_0.back then
		var_66_0.back.pressed = false
		var_66_0.back.scale = 0.9
		var_66_0.back.rect = nil
	end

	var_66_0.y = -arg_66_0.virtual.H
	var_66_0.targetY = 0
	var_66_0.v = 0
	var_66_0._dropSfxT = 0.2
	var_66_0._dropSfxPlayed = false
	var_66_0.titleAlpha = nil

	if arg_66_1 and arg_66_1.fromMode then
		var_66_0.y = 0
		var_66_0._dropSfxT = nil
		var_66_0.pageFrom = 0
		var_66_0.pageTo = 1
		var_66_0.pageSlideDir = 1
		var_66_0.pageSlideT = var_66_0.pageSlideDur or 0.28
		var_66_0.titleAlpha = 0

		if var_66_0.back then
			var_66_0.back.alpha = 1
			var_66_0.back.scale = 0.9
		end
	end
end

local function var_0_121(arg_67_0)
	if not arg_67_0 or not arg_67_0.virtual then
		return
	end

	local var_67_0 = var_0_4.stageSelect

	if not var_67_0 or not var_67_0.active then
		return
	end

	if var_67_0.machineActive then
		if require("src.ui.flow").machine_select.closePicker() then
			return
		end

		if var_0_4._closeMachineSelect() and var_0_30 then
			if var_0_30:isPlaying() then
				var_0_30:stop()
			end

			var_0_30:play()
		end

		return
	end

	if var_67_0.diffActive then
		if var_0_37[math.floor(tonumber(var_67_0.selectedStage or 0) or 0)] then
			var_0_98(arg_67_0.stageSelectOverlay and arg_67_0.stageSelectOverlay.difficultyTitle or nil)
		end

		var_67_0.diffActive = false
		var_67_0.diffTargetY = arg_67_0.virtual.H
		var_67_0.diffClosing = true

		if var_0_30 then
			if var_0_30:isPlaying() then
				var_0_30:stop()
			end

			var_0_30:play()
		end

		return
	end

	if var_67_0.phase == "tomode" then
		return
	end

	if require("src.ui.flow").mode_select.isParked() and require("src.ui.flow").mode_select.look() == "B" then
		var_67_0.phase = "tomode"
		var_67_0.pageFrom = var_0_107(var_67_0)
		var_67_0.pageTo = 0
		var_67_0.pageSlideDir = -1
		var_67_0.pageSlideT = var_67_0.pageSlideDur or 0.28
		var_67_0.titleAlpha = var_67_0.titleAlpha or 1
		var_67_0.pressedIndex = nil
		var_67_0.stageRects = nil
		var_67_0.hoveredIndex = nil
		var_67_0.hoverGraceT = 0

		if var_67_0.back then
			var_67_0.back.pressed = false
		end

		require("src.ui.flow").mode_select.resume()

		return
	end

	local var_67_1 = arg_67_0.virtual.H

	var_67_0.phase = "leave"
	var_67_0.targetY = -var_67_1

	var_0_33()

	var_67_0.pressedIndex = nil
	var_67_0.stageRects = nil
	var_67_0.hoveredIndex = nil
	var_67_0.hoverProg = nil
	var_67_0.hoverGraceT = 0

	if var_67_0.back then
		var_67_0.back.pressed = false
	end
end

local function var_0_122(arg_68_0)
	local var_68_0 = var_0_4._stageSelectFlow

	if not var_68_0 then
		return
	end

	if var_0_4.stageSelect and var_0_4.stageSelect.active then
		return
	end

	var_68_0.active = true
	var_68_0.phase = "hide"
	var_68_0.t = 0
	var_0_4.inputCooldown = math.max(var_0_4.inputCooldown or 0, 0.25)
	var_0_4._menuFadeAlpha = 1
	var_0_4._menuLogoOffsetY = 0
	var_0_4._menuButtonsOffsetY = 0
end

local function var_0_123()
	local var_69_0 = var_0_4._stageSelectFlow

	if not var_69_0 or var_69_0.active or var_0_4.collection.isOpen() then
		return
	end

	var_69_0.active = true
	var_69_0.phase = "hide"
	var_69_0.t = 0
	var_69_0.target = "collection"
	var_0_4.inputCooldown = math.max(var_0_4.inputCooldown or 0, 0.25)
	var_0_4._menuFadeAlpha = 1
	var_0_4._menuLogoOffsetY = 0
	var_0_4._menuButtonsOffsetY = 0
end

local function var_0_124()
	local function var_70_0(arg_71_0)
		if not arg_71_0 then
			return
		end

		if arg_71_0:isPlaying() then
			arg_71_0:stop()
		end

		arg_71_0:play()
	end

	return {
		click = function()
			var_70_0(var_0_30)
		end,
		hover = function()
			if not Controller or not Controller.muteHover or not Controller.muteHover() then
				var_70_0(var_0_29)
			end
		end,
		changed = function()
			if _G.__slotSaveCodexVisibility then
				_G.__slotSaveCodexVisibility()
			end
		end
	}
end

function var_0_4.refreshCollectionLock()
	local var_75_0 = rawget(_G, "isDemoMode")
	local var_75_1 = type(var_75_0) ~= "function" or not not var_75_0()
	local var_75_2 = package.loaded["src.ui.upgrade"]

	var_0_4.collectionNeedsUpgrade = not var_75_1 and type(var_75_2) == "table" and var_75_2.isCodexUnlocked ~= nil and not var_75_2.isCodexUnlocked()
	var_0_4.collectionLocked = var_75_1 or var_0_4.collectionNeedsUpgrade

	return var_0_4.collectionLocked
end

function var_0_4.refreshAchievementLock()
	local var_76_0 = rawget(_G, "isDemoMode")

	var_0_4.achievementLocked = type(var_76_0) ~= "function" or not not var_76_0()

	return var_0_4.achievementLocked
end

function var_0_4.isCollectionOpen()
	return var_0_4.collection.isOpen()
end

function var_0_4.closeCollection()
	var_0_4.collection.close()
end

function var_0_4.collectionKeypressed(arg_79_0)
	if not var_0_4.collection.isOpen() then
		return false
	end

	return var_0_4.collection.keypressed(arg_79_0)
end

function var_0_4.collectionWheel(arg_80_0, arg_80_1)
	if not var_0_4.collection.isOpen() then
		return false
	end

	return var_0_4.collection.wheelmoved(arg_80_0, arg_80_1)
end

function var_0_4.isCollectionAvailable()
	return not var_0_4.refreshCollectionLock()
end

function var_0_4.openCollectionInGame()
	if var_0_4.collection.isOpen() or var_0_4.refreshCollectionLock() then
		return false
	end

	var_0_4.collection.open(var_0_5, var_0_6, var_0_124())

	return true
end

function var_0_4.closeStageSelect(arg_83_0)
	var_0_121(arg_83_0 or var_0_5)
end

function var_0_4._machineHost()
	local function var_84_0(arg_85_0)
		if not arg_85_0 then
			return
		end

		if arg_85_0:isPlaying() then
			arg_85_0:stop()
		end

		arg_85_0:play()
	end

	return {
		click = function()
			var_84_0(var_0_30)
		end,
		hover = function()
			if not Controller or not Controller.muteHover or not Controller.muteHover() then
				var_84_0(var_0_29)
			end
		end,
		locked = function()
			if not Controller or not Controller.muteHover or not Controller.muteHover() then
				var_84_0(var_0_29)
			end
		end,
		originite = function()
			return var_0_4.getOriginiteAmount()
		end,
		endless = var_0_4.isEndlessWindow and var_0_4.isEndlessWindow() == true or false
	}
end

function var_0_4.isTutorialRun(arg_90_0, arg_90_1)
	return tonumber(arg_90_0) == 1 and tonumber(arg_90_1) == 1 and (not var_0_5 or not var_0_5.menuSettings or var_0_5.menuSettings.tutorialEnabled ~= false)
end

function var_0_4._openMachineSelect(arg_91_0, arg_91_1, arg_91_2)
	if var_0_4.isTutorialRun(arg_91_1, arg_91_2) then
		return false
	end

	if not require("src.ui.flow").machine_select.opens() then
		return false
	end

	arg_91_0.machineActive = true
	arg_91_0.machineClosing = false
	arg_91_0.machineStage, arg_91_0.machineDifficulty = arg_91_1, arg_91_2
	arg_91_0.diffActive = false
	arg_91_0.diffPressedIdx = nil

	if var_0_37[math.floor(tonumber(arg_91_0.selectedStage or 0) or 0)] then
		var_0_98(var_0_5 and var_0_5.stageSelectOverlay and var_0_5.stageSelectOverlay.difficultyTitle or nil)
	end

	return true
end

function var_0_4.openRunPrep(arg_92_0, arg_92_1, arg_92_2)
	local var_92_0 = var_0_5

	if not var_92_0 or not var_92_0.virtual then
		return false
	end

	var_0_4.resetMenuState(var_92_0)
	var_0_120(var_92_0, {
		endless = arg_92_2 == true
	})

	local var_92_1 = var_0_4.stageSelect
	local var_92_2 = var_0_4._stageSelectFlow
	local var_92_3 = var_92_0.scale or 1

	var_0_4._menuFadeAlpha = 0
	var_0_4._menuLogoOffsetY = -(var_92_2.floatLogoPx or 18) * var_92_3
	var_0_4._menuButtonsOffsetY = (var_92_2.floatButtonsPx or 18) * var_92_3

	local var_92_4 = math.max(1, math.floor(tonumber(arg_92_0) or 1))
	local var_92_5 = var_0_86(math.floor((var_92_4 - 1) / 3) + 1, 1, 2)

	var_92_1.stagePage, var_92_1.pageFrom, var_92_1.pageTo, var_92_1.pageSlideT, var_92_1.pageSlideDir = var_92_5, var_92_5, var_92_5, 0, 0
	var_92_1.selectedStage = var_92_4
	var_92_1.y, var_92_1.targetY, var_92_1._dropSfxT = -var_92_0.virtual.H, -var_92_0.virtual.H
	var_92_1.diffY, var_92_1.diffTargetY, var_92_1.diffClosing = 0, 0, false
	var_92_1.diffTimers, var_92_1.diffAppearProg = {
		0,
		0,
		0
	}, {
		0,
		0,
		0
	}

	if not var_0_4._openMachineSelect(var_92_1, var_92_4, arg_92_1) then
		var_0_4.resetMenuState(var_92_0)

		return false
	end

	var_0_91.state = "done"

	return true
end

function var_0_4._closeMachineSelect()
	local var_93_0 = var_0_4.stageSelect

	if not var_93_0 or not var_93_0.machineActive then
		return false
	end

	if var_93_0.machineClosing then
		return true
	end

	local var_93_1 = require("src.ui.flow").machine_select

	local function var_93_2()
		var_93_0.machineActive = false
		var_93_0.machineClosing = false
		var_93_0.diffActive = true

		if var_0_37[math.floor(tonumber(var_93_0.selectedStage or 0) or 0)] then
			var_0_97(var_0_5 and var_0_5.stageSelectOverlay and var_0_5.stageSelectOverlay.difficultyTitle or nil)
		end
	end

	if var_93_1.isActive() then
		var_93_0.machineClosing = true

		var_93_1.close(var_93_2)
	else
		var_93_2()
	end

	return true
end

function var_0_4._updateMachineSelect(arg_95_0, arg_95_1, arg_95_2)
	local var_95_0 = var_0_4.stageSelect

	if not var_95_0 or not var_95_0.active then
		return nil
	end

	local var_95_1 = require("src.ui.flow").machine_select

	if not var_95_0.machineActive then
		if var_95_1.isActive() then
			var_95_1.update(arg_95_0, -10000, -10000, var_0_5)
		end

		return nil
	end

	if not var_95_1.isActive() then
		if var_95_0.machineClosing then
			return nil
		end

		if (var_95_0.diffAppearProg and var_95_0.diffAppearProg[1] or 0) <= 0.01 and (tonumber(var_95_0.saveSlotAppearProg or 0) or 0) <= 0.01 then
			var_95_1.open(var_95_0.machineStage, var_95_0.machineDifficulty, var_0_4._machineHost())
		end

		return nil
	end

	local var_95_2 = var_95_1.update(arg_95_0, arg_95_1, arg_95_2, var_0_5)

	if var_95_2 and var_95_0.newStages then
		var_95_0.newStages[var_95_2.stage] = nil
	end

	if var_95_2 then
		var_95_2.endless = var_0_4.isEndlessWindow() or nil
	end

	return var_95_2
end

function var_0_4.isMachineSelectOpen()
	return (var_0_4.stageSelect and var_0_4.stageSelect.active and var_0_4.stageSelect.machineActive) == true
end

function var_0_4._ms()
	return require("src.ui.flow").mode_select
end

function var_0_4._modeHost()
	local function var_98_0(arg_99_0)
		if not arg_99_0 then
			return
		end

		if arg_99_0:isPlaying() then
			arg_99_0:stop()
		end

		arg_99_0:play()
	end

	return {
		click = function()
			var_98_0(var_0_30)
		end,
		hover = function()
			if not Controller or not Controller.muteHover or not Controller.muteHover() then
				var_98_0(var_0_29)
			end
		end,
		drop = var_0_32,
		up = var_0_33,
		font = function()
			return var_0_7
		end,
		lockedShader = function()
			return var_0_62
		end,
		menuAlpha = function()
			return var_0_4._menuFadeAlpha or 0
		end,
		stageActive = function()
			return (var_0_4.stageSelect and var_0_4.stageSelect.active) == true
		end
	}
end

function var_0_4._beginModeSelect()
	local var_106_0 = var_0_4._ms()

	if var_106_0.isActive() or var_0_4.stageSelect and var_0_4.stageSelect.active then
		return
	end

	if var_106_0.inPlace() then
		var_106_0.open(var_0_4._modeHost())

		var_0_4.inputCooldown = math.max(var_0_4.inputCooldown or 0, 0.2)

		return
	end

	local var_106_1 = var_0_4._stageSelectFlow

	if not var_106_1 or var_106_1.active then
		return
	end

	var_106_1.active = true
	var_106_1.phase = "hide"
	var_106_1.t = 0
	var_106_1.target = "mode"
	var_0_4.inputCooldown = math.max(var_0_4.inputCooldown or 0, 0.25)
	var_0_4._menuFadeAlpha = 1
	var_0_4._menuLogoOffsetY = 0
	var_0_4._menuButtonsOffsetY = 0
end

function var_0_4._updateModeSelect(arg_107_0, arg_107_1, arg_107_2)
	local var_107_0 = var_0_4._ms()

	if not var_107_0.isActive() then
		return
	end

	if var_0_4.stageSelect and var_0_4.stageSelect.active then
		arg_107_1, arg_107_2 = -10000, -10000
	end

	local var_107_1 = var_107_0.update(arg_107_0, arg_107_1, arg_107_2, var_0_5)

	if var_107_1 == "campaign" or var_107_1 == "endless" then
		local var_107_2 = var_107_1 == "endless"

		var_0_4.stageSelect.pendingEndless = var_107_2

		if var_107_0.inPlace() then
			var_0_122(var_0_5)
		elseif var_107_0.look() == "B" then
			var_0_120(var_0_5, {
				fromMode = true,
				endless = var_107_2
			})
		else
			var_0_120(var_0_5, {
				endless = var_107_2
			})
		end
	end
end

function var_0_4.closeModeSelect()
	local var_108_0 = var_0_4._ms()

	if not var_108_0.isOpen() then
		return false
	end

	local var_108_1 = var_108_0.inPlace()
	local var_108_2 = var_108_0.close(function()
		if not var_108_1 then
			local var_109_0 = var_0_4._stageSelectFlow

			if var_109_0 then
				var_109_0.active = true
				var_109_0.phase = "show"
				var_109_0.t = 0
			end
		end
	end)

	if var_108_2 and var_0_30 then
		if var_0_30:isPlaying() then
			var_0_30:stop()
		end

		var_0_30:play()
	end

	return var_108_2
end

function var_0_4._resumeModeAfterStage()
	local var_110_0 = var_0_4._ms()

	if not var_110_0.isParked() then
		return false
	end

	var_110_0.resume()

	return not var_110_0.inPlace()
end

function var_0_4.setModeLook(arg_111_0)
	local var_111_0 = var_0_4._ms()

	if var_111_0.look() == arg_111_0 then
		return
	end

	var_111_0.reset()
	var_111_0.setLook(arg_111_0)

	if var_111_0.inPlace(arg_111_0) then
		local var_111_1 = var_0_4._stageSelectFlow

		if var_111_1 then
			var_111_1.active = false
			var_111_1.phase = "idle"
			var_111_1.t = 0
		end
	end

	var_111_0.open(var_0_4._modeHost())
end

function var_0_4.modeKeypressed(arg_112_0)
	local var_112_0 = var_0_4._ms()

	if not var_112_0.isOpen() or var_0_4.stageSelect and var_0_4.stageSelect.active then
		return false
	end

	local var_112_1 = tonumber(arg_112_0)

	if var_112_1 and var_112_0.LOOKS[var_112_1] then
		var_0_4.setModeLook(var_112_0.LOOKS[var_112_1])

		return true
	end

	if arg_112_0 == "escape" then
		var_0_4.closeModeSelect()

		return true
	end

	return false
end

function var_0_4.machineKeypressed(arg_113_0)
	if not var_0_4.isMachineSelectOpen() then
		return false
	end

	return require("src.ui.flow").machine_select.keypressed(arg_113_0)
end

function var_0_4.isModeSelectOpen()
	return var_0_4._ms().isOpen() and (not var_0_4.stageSelect or not var_0_4.stageSelect.active)
end

function var_0_4.modePadTargets(arg_115_0)
	if var_0_4.isModeSelectOpen() then
		var_0_4._ms().padTargets(arg_115_0)
	end
end

function var_0_4.isStageSelectOpen()
	return (var_0_4.stageSelect and var_0_4.stageSelect.active) == true
end

function var_0_4.resetMenuState(arg_117_0)
	arg_117_0 = arg_117_0 or var_0_5
	pendingAction = nil
	pendingTimer = 0

	var_0_4.collection.reset()
	var_0_4._ms().reset()

	if var_0_4.stageSelect then
		local var_117_0 = var_0_4.stageSelect

		var_117_0.active = false
		var_117_0.phase = "idle"
		var_117_0.v = 0
		var_117_0.pressedIndex = nil
		var_117_0.stageRects = nil
		var_117_0.saveSlotRect = nil
		var_117_0.saveSlotHovered = false
		var_117_0.saveSlotPressed = false
		var_117_0.saveSlotHoverProg = 0
		var_117_0.saveSlotPressedProg = 0
		var_117_0.saveSlotClickFeedback = 0
		var_117_0.saveSlotAppearTimer = 0
		var_117_0.saveSlotAppearProg = 0
		var_117_0.machineActive = false
		var_117_0.machineClosing = false

		require("src.ui.flow").machine_select.reset()

		if arg_117_0 and arg_117_0.virtual and arg_117_0.virtual.H then
			var_117_0.y = -arg_117_0.virtual.H
			var_117_0.targetY = -arg_117_0.virtual.H
		else
			var_117_0.y = 0
			var_117_0.targetY = 0
		end

		if var_117_0.back then
			var_117_0.back.pressed = false
			var_117_0.back.scale = 0.9
			var_117_0.back.rect = nil
			var_117_0.back.alpha = 0
			var_117_0.back._drawScale = nil
		end
	end

	if var_0_4._stageSelectFlow then
		var_0_4._stageSelectFlow.active = false
		var_0_4._stageSelectFlow.phase = "idle"
		var_0_4._stageSelectFlow.t = 0
	end

	var_0_4._menuFadeAlpha = 1
	var_0_4._menuLogoOffsetY = 0
	var_0_4._menuButtonsOffsetY = 0
	var_0_4.inputCooldown = 0
end

local var_0_125 = {
	startY = -100,
	t = 0,
	targetY = 0,
	state = "anim",
	overshoot = 8,
	y = -100,
	totalDur = 0.9
}

function var_0_4.resetLogoAnim()
	var_0_125.t = 0
	var_0_125.state = "anim"
	var_0_125.y = var_0_125.startY
end

var_0_4.exitConfirm = {
	leaving = false,
	ulNoProg = 0,
	ulYesProg = 0,
	active = false,
	y = 720,
	v = 0,
	targetY = 0,
	action = "exit"
}

function var_0_4.openConfirm(arg_119_0, arg_119_1, arg_119_2)
	local var_119_0 = arg_119_0 and arg_119_0.restartConfirm or {}
	local var_119_1 = arg_119_0 and arg_119_0.virtual and arg_119_0.virtual.H or 720
	local var_119_2 = 160
	local var_119_3 = var_119_0.centerY or math.floor(var_119_1 * (var_119_0.centerFracY or 0.5) + 0.5)
	local var_119_4 = var_119_0.boardOffsetY or 0
	local var_119_5 = math.floor(var_119_3 - var_119_2 * 0.5 + var_119_4 + 0.5)

	var_0_4.exitConfirm.active = true
	var_0_4.exitConfirm.leaving = false
	var_0_4.exitConfirm.y = var_119_1 + 10
	var_0_4.exitConfirm.v = 0
	var_0_4.exitConfirm.targetY = var_119_5
	var_0_4.exitConfirm.rectYes = nil
	var_0_4.exitConfirm.rectNo = nil
	var_0_4.exitConfirm.ulYesProg = 0
	var_0_4.exitConfirm.ulNoProg = 0
	var_0_4.exitConfirm.action = arg_119_1 or "exit"
	var_0_4.exitConfirm.prompt = arg_119_2
end

var_0_4.buttons = {
	{
		textKey = "menu_play",
		id = "play"
	},
	{
		textKey = "menu_settings",
		id = "settings"
	},
	{
		textKey = "menu_exit",
		id = "exit"
	}
}

local function var_0_126()
	if var_0_76 then
		return
	end

	local var_120_0, var_120_1 = pcall(love.graphics.newImage, "src/sprites/mainmenu/logo.png")

	if var_120_0 then
		var_120_1:setFilter("nearest", "nearest")

		var_0_13 = var_120_1
	end

	local var_120_2 = {
		"src/sprites/icons/menu/upgrade.png",
		"sprites/icons/menu/upgrade.png"
	}
	local var_120_3 = false
	local var_120_4

	for iter_120_0, iter_120_1 in ipairs(var_120_2) do
		var_120_3, var_120_4 = pcall(love.graphics.newImage, iter_120_1)

		if var_120_3 and var_120_4 then
			break
		end
	end

	if var_120_3 and var_120_4 then
		var_120_4:setFilter("nearest", "nearest")

		var_0_20 = var_120_4
	end

	local var_120_5 = {
		"src/sprites/icons/menu/discord.png",
		"sprites/icons/menu/discord.png"
	}
	local var_120_6 = false
	local var_120_7

	for iter_120_2, iter_120_3 in ipairs(var_120_5) do
		var_120_6, var_120_7 = pcall(love.graphics.newImage, iter_120_3)

		if var_120_6 and var_120_7 then
			break
		end
	end

	if var_120_6 and var_120_7 then
		var_120_7:setFilter("nearest", "nearest")

		var_0_18 = var_120_7
	end

	local var_120_8 = {
		"src/sprites/icons/menu/collection.png",
		"sprites/icons/menu/collection.png"
	}
	local var_120_9 = false
	local var_120_10

	for iter_120_4, iter_120_5 in ipairs(var_120_8) do
		var_120_9, var_120_10 = pcall(love.graphics.newImage, iter_120_5)

		if var_120_9 and var_120_10 then
			break
		end
	end

	if var_120_9 and var_120_10 then
		var_120_10:setFilter("nearest", "nearest")

		var_0_14 = var_120_10
	end

	local var_120_11 = {
		"src/sprites/icons/menu/collectionopen.png",
		"sprites/icons/menu/collectionopen.png"
	}
	local var_120_12 = false
	local var_120_13

	for iter_120_6, iter_120_7 in ipairs(var_120_11) do
		if love.filesystem.getInfo(iter_120_7, "file") then
			var_120_12, var_120_13 = pcall(love.graphics.newImage, iter_120_7)

			if var_120_12 and var_120_13 then
				break
			end
		end
	end

	if var_120_12 and var_120_13 then
		var_120_13:setFilter("nearest", "nearest")

		var_0_15 = var_120_13
	end

	local var_120_14 = {
		"src/sprites/icons/menu/achievement.png",
		"sprites/icons/menu/achievement.png"
	}
	local var_120_15 = false
	local var_120_16

	for iter_120_8, iter_120_9 in ipairs(var_120_14) do
		var_120_15, var_120_16 = pcall(love.graphics.newImage, iter_120_9)

		if var_120_15 and var_120_16 then
			break
		end
	end

	if var_120_15 and var_120_16 then
		var_120_16:setFilter("nearest", "nearest")

		var_0_16 = var_120_16
	end

	local var_120_17 = {
		"src/sprites/icons/menu/achievementopen.png",
		"sprites/icons/menu/achievementopen.png"
	}
	local var_120_18 = false
	local var_120_19

	for iter_120_10, iter_120_11 in ipairs(var_120_17) do
		if love.filesystem.getInfo(iter_120_11, "file") then
			var_120_18, var_120_19 = pcall(love.graphics.newImage, iter_120_11)

			if var_120_18 and var_120_19 then
				break
			end
		end
	end

	if var_120_18 and var_120_19 then
		var_120_19:setFilter("nearest", "nearest")

		var_0_17 = var_120_19
	end

	local var_120_20, var_120_21 = pcall(love.graphics.newImage, "src/sprites/icons/menu/originite.png")

	if var_120_20 then
		var_120_21:setFilter("nearest", "nearest")

		var_0_21 = var_120_21
	end

	local var_120_22, var_120_23 = pcall(love.graphics.newImage, "src/sprites/mainmenu/menubutton.png")

	if var_120_22 then
		var_120_23:setFilter("nearest", "nearest")

		var_0_24 = var_120_23
	end

	local var_120_24, var_120_25 = pcall(love.image.newImageData, "src/sprites/mainmenu/menubutton.png")

	if var_120_24 then
		var_0_72 = var_120_25
	end

	local var_120_26 = {
		"src/sprites/mainmenu/playbutton.png",
		"sprites/mainmenu/playbutton.png"
	}
	local var_120_27 = false
	local var_120_28

	for iter_120_12, iter_120_13 in ipairs(var_120_26) do
		var_120_27, var_120_28 = pcall(love.graphics.newImage, iter_120_13)

		if var_120_27 and var_120_28 then
			break
		end
	end

	if var_120_27 and var_120_28 then
		var_120_28:setFilter("nearest", "nearest")

		var_0_25 = var_120_28
	end

	local var_120_29 = false
	local var_120_30

	for iter_120_14, iter_120_15 in ipairs(var_120_26) do
		var_120_29, var_120_30 = pcall(love.image.newImageData, iter_120_15)

		if var_120_29 and var_120_30 then
			break
		end
	end

	if var_120_29 and var_120_30 then
		var_0_73 = var_120_30
	end

	local var_120_31 = {
		"src/sprites/mainmenu/optionbutton.png",
		"sprites/mainmenu/optionbutton.png"
	}
	local var_120_32 = false
	local var_120_33

	for iter_120_16, iter_120_17 in ipairs(var_120_31) do
		var_120_32, var_120_33 = pcall(love.graphics.newImage, iter_120_17)

		if var_120_32 and var_120_33 then
			break
		end
	end

	if var_120_32 and var_120_33 then
		var_120_33:setFilter("nearest", "nearest")

		var_0_26 = var_120_33
	end

	local var_120_34 = false
	local var_120_35

	for iter_120_18, iter_120_19 in ipairs(var_120_31) do
		var_120_34, var_120_35 = pcall(love.image.newImageData, iter_120_19)

		if var_120_34 and var_120_35 then
			break
		end
	end

	if var_120_34 and var_120_35 then
		var_0_74 = var_120_35
	end

	local var_120_36 = {
		"src/sprites/mainmenu/quitbutton.png",
		"sprites/mainmenu/quitbutton.png"
	}
	local var_120_37 = false
	local var_120_38

	for iter_120_20, iter_120_21 in ipairs(var_120_36) do
		var_120_37, var_120_38 = pcall(love.graphics.newImage, iter_120_21)

		if var_120_37 and var_120_38 then
			break
		end
	end

	if var_120_37 and var_120_38 then
		var_120_38:setFilter("nearest", "nearest")

		var_0_27 = var_120_38
	end

	local var_120_39 = false
	local var_120_40

	for iter_120_22, iter_120_23 in ipairs(var_120_36) do
		var_120_39, var_120_40 = pcall(love.image.newImageData, iter_120_23)

		if var_120_39 and var_120_40 then
			break
		end
	end

	if var_120_39 and var_120_40 then
		var_0_75 = var_120_40
	end

	local var_120_41 = {
		"src/sprites/mainmenu/menubuttonbackground.png",
		"sprites/mainmenu/menubuttonbackground.png"
	}
	local var_120_42 = false
	local var_120_43

	for iter_120_24, iter_120_25 in ipairs(var_120_41) do
		var_120_42, var_120_43 = pcall(love.graphics.newImage, iter_120_25)

		if var_120_42 then
			break
		end
	end

	if var_120_42 and var_120_43 then
		var_120_43:setFilter("nearest", "nearest")

		var_0_28 = var_120_43
	end

	if not var_0_29 then
		local var_120_44 = var_0_6 and var_0_6.audio and var_0_6.audio.buttonHover

		if not var_120_44 then
			local var_120_45 = "src/audio/ui/buttonhover1.wav"
			local var_120_46, var_120_47 = pcall(love.audio.newSource, var_120_45, "static")

			if not var_120_46 then
				local var_120_48 = "audio/ui/buttonhover1.wav"

				var_120_46, var_120_47 = pcall(love.audio.newSource, var_120_48, "static")
			end

			if var_120_46 and var_120_47 then
				var_120_44 = var_120_47
			end
		end

		if var_120_44 then
			local var_120_49 = var_0_5 and var_0_5.menuSettings and var_0_5.menuSettings.sfxVolume or 1

			if var_120_44.setVolume then
				var_120_44:setVolume(var_120_49 * 1.6)
			end

			var_0_29 = var_120_44
		end
	end

	if not var_0_30 then
		local var_120_50 = var_0_6 and var_0_6.audio and var_0_6.audio.buttonClick

		if not var_120_50 then
			local var_120_51 = "src/audio/ui/buttonclick1.wav"
			local var_120_52, var_120_53 = pcall(love.audio.newSource, var_120_51, "static")

			if not var_120_52 then
				local var_120_54 = "audio/ui/buttonclick1.wav"

				var_120_52, var_120_53 = pcall(love.audio.newSource, var_120_54, "static")
			end

			if var_120_52 and var_120_53 then
				var_120_50 = var_120_53
			end
		end

		if var_120_50 then
			local var_120_55 = var_0_5 and var_0_5.menuSettings and var_0_5.menuSettings.sfxVolume or 1

			if var_120_50.setVolume then
				var_120_50:setVolume(var_120_55 * 1.6)
			end

			var_0_30 = var_120_50
		end
	end

	if not var_0_31 then
		local var_120_56 = "src/audio/ui/risingheavyhit.wav"
		local var_120_57, var_120_58 = pcall(love.audio.newSource, var_120_56, "static")

		if not var_120_57 then
			local var_120_59 = "audio/ui/risingheavyhit.wav"

			var_120_57, var_120_58 = pcall(love.audio.newSource, var_120_59, "static")
		end

		if var_120_57 and var_120_58 then
			local var_120_60 = var_0_5 and var_0_5.menuSettings and var_0_5.menuSettings.sfxVolume or 1

			if var_120_58.setVolume then
				var_120_58:setVolume(var_120_60 * 1.8)
			end

			var_0_31 = var_120_58
		end
	end

	local var_120_61, var_120_62 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stagewindow.png")

	if var_120_61 then
		var_120_62:setFilter("nearest", "nearest")

		var_0_34 = var_120_62
	end

	local var_120_63, var_120_64 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stagewindowrope.png")

	if var_120_63 then
		var_120_64:setFilter("nearest", "nearest")

		var_0_35 = var_120_64
	end

	local var_120_65, var_120_66 = pcall(love.graphics.newImage, "src/sprites/mainmenu/titlebackground.png")

	if var_120_65 then
		var_120_66:setFilter("nearest", "nearest")

		var_0_36 = var_120_66
	end

	for iter_120_26 = 1, 6 do
		local var_120_67, var_120_68 = pcall(love.graphics.newImage, string.format("src/sprites/mainmenu/stage%dtitle.png", iter_120_26))

		if var_120_67 and var_120_68 then
			var_120_68:setFilter("nearest", "nearest")

			var_0_37[iter_120_26] = var_120_68
		end
	end

	if not var_0_37[4] then
		local var_120_69, var_120_70 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stage4title.png")

		if var_120_69 and var_120_70 then
			var_120_70:setFilter("nearest", "nearest")

			var_0_37[4] = var_120_70
		end
	end

	local var_120_71 = {
		"src/sprites/mainmenu/stagetitle.png",
		"sprites/mainmenu/stagetitle.png"
	}

	for iter_120_27, iter_120_28 in ipairs(var_120_71) do
		local var_120_72, var_120_73 = pcall(love.graphics.newImage, iter_120_28)

		if var_120_72 and var_120_73 then
			var_120_73:setFilter("nearest", "nearest")

			var_0_38 = var_120_73

			break
		end
	end

	local var_120_74, var_120_75 = pcall(love.graphics.newImage, "src/sprites/mainmenu/arrow.png")

	if var_120_74 and var_120_75 then
		var_120_75:setFilter("nearest", "nearest")

		var_0_39 = var_120_75
	end

	local var_120_76, var_120_77 = pcall(love.graphics.newImage, "src/sprites/mainmenu/backbutton.png")

	if var_120_76 then
		var_120_77:setFilter("nearest", "nearest")

		var_0_40 = var_120_77
	end

	local function var_120_78(arg_121_0)
		local var_121_0, var_121_1 = pcall(love.graphics.newImage, arg_121_0)

		if var_121_0 and var_121_1 then
			var_121_1:setFilter("nearest", "nearest")

			return var_121_1
		end

		return nil
	end

	var_0_53 = var_120_78("src/sprites/icons/menu/bronzemedal.png")
	var_0_54 = var_120_78("src/sprites/icons/menu/silvermedal.png")
	var_0_55 = var_120_78("src/sprites/icons/menu/goldmedal.png")

	local var_120_79, var_120_80 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stagecard.png")

	if var_120_79 then
		var_120_80:setFilter("nearest", "nearest")

		var_0_41 = var_120_80
		var_0_42 = var_120_80
	end

	local var_120_81, var_120_82 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stage1.png")

	if var_120_81 then
		var_120_82:setFilter("nearest", "nearest")

		var_0_45[1] = var_120_82
	end

	local var_120_83, var_120_84 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stage2.png")

	if var_120_83 then
		var_120_84:setFilter("nearest", "nearest")

		var_0_45[2] = var_120_84
	end

	local var_120_85, var_120_86 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stage3.png")

	if var_120_85 then
		var_120_86:setFilter("nearest", "nearest")

		var_0_45[3] = var_120_86
	end

	local var_120_87, var_120_88 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stage4.png")

	if var_120_87 then
		var_120_88:setFilter("nearest", "nearest")

		var_0_45[4] = var_120_88
	end

	local var_120_89, var_120_90 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stage5.png")

	if var_120_89 then
		var_120_90:setFilter("nearest", "nearest")

		var_0_45[5] = var_120_90
	end

	local var_120_91, var_120_92 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stage6.png")

	if var_120_91 then
		var_120_92:setFilter("nearest", "nearest")

		var_0_45[6] = var_120_92
	end

	local var_120_93, var_120_94 = pcall(love.image.newImageData, "src/sprites/mainmenu/stagecard.png")

	if var_120_93 then
		var_0_43 = var_120_94
		var_0_44 = var_120_94
	end

	local var_120_95, var_120_96 = pcall(love.image.newImageData, "src/sprites/mainmenu/stage1.png")

	if var_120_95 then
		var_0_46[1] = var_120_96
	end

	local var_120_97, var_120_98 = pcall(love.image.newImageData, "src/sprites/mainmenu/stage2.png")

	if var_120_97 then
		var_0_46[2] = var_120_98
	end

	local var_120_99, var_120_100 = pcall(love.image.newImageData, "src/sprites/mainmenu/stage3.png")

	if var_120_99 then
		var_0_46[3] = var_120_100
	end

	local var_120_101, var_120_102 = pcall(love.image.newImageData, "src/sprites/mainmenu/stage4.png")

	if var_120_101 then
		var_0_46[4] = var_120_102
	end

	local var_120_103, var_120_104 = pcall(love.image.newImageData, "src/sprites/mainmenu/stage5.png")

	if var_120_103 then
		var_0_46[5] = var_120_104
	end

	local var_120_105, var_120_106 = pcall(love.image.newImageData, "src/sprites/mainmenu/stage6.png")

	if var_120_105 then
		var_0_46[6] = var_120_106
	end

	local var_120_107, var_120_108 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stagecard_easy.png")

	if var_120_107 then
		var_120_108:setFilter("nearest", "nearest")

		var_0_47 = var_120_108
	end

	local var_120_109, var_120_110 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stagecard_normal.png")

	if var_120_109 then
		var_120_110:setFilter("nearest", "nearest")

		var_0_48 = var_120_110
	end

	local var_120_111, var_120_112 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stagecard_hard.png")

	if var_120_111 then
		var_120_112:setFilter("nearest", "nearest")

		var_0_49 = var_120_112
	end

	local var_120_113, var_120_114 = pcall(love.graphics.newImage, "src/sprites/icons/stoneicon/000lock.png")

	if var_120_113 then
		var_120_114:setFilter("nearest", "nearest")

		difficultyLockImg = var_120_114
	end

	local var_120_115, var_120_116 = pcall(love.graphics.newImage, "src/sprites/icons/stoneicon/000lockanimation.png")

	if var_120_115 then
		var_120_116:setFilter("nearest", "nearest")

		difficultyLockAnimImg = var_120_116
		difficultyLockAnimQuads = {}

		local var_120_117, var_120_118 = var_120_116:getDimensions()

		for iter_120_29 = 1, 4 do
			difficultyLockAnimQuads[iter_120_29] = love.graphics.newQuad((iter_120_29 - 1) * 16, 0, 16, 16, var_120_117, var_120_118)
		end
	end

	local var_120_119, var_120_120 = pcall(love.image.newImageData, "src/sprites/mainmenu/stagecard_easy.png")

	if var_120_119 then
		var_0_50 = var_120_120
	end

	local var_120_121, var_120_122 = pcall(love.image.newImageData, "src/sprites/mainmenu/stagecard_normal.png")

	if var_120_121 then
		var_0_51 = var_120_122
	end

	local var_120_123, var_120_124 = pcall(love.image.newImageData, "src/sprites/mainmenu/stagecard_hard.png")

	if var_120_123 then
		var_0_52 = var_120_124
	end

	local var_120_125, var_120_126 = pcall(love.graphics.newImage, "src/sprites/mainmenu/stagecard_endless.png")

	if var_120_125 then
		var_120_126:setFilter("nearest", "nearest")
	end

	local var_120_127, var_120_128 = pcall(love.image.newImageData, "src/sprites/mainmenu/stagecard_endless.png")

	var_0_4._endlessCard = {
		img = var_120_125 and var_120_126 or nil,
		data = var_120_127 and var_120_128 or nil
	}

	local var_120_129, var_120_130 = pcall(love.graphics.newImage, "src/sprites/background/button/saveslot.png")

	if var_120_129 and var_120_130 then
		var_120_130:setFilter("nearest", "nearest")

		var_0_56 = var_120_130
	end

	local var_120_131, var_120_132 = pcall(love.graphics.newImage, "src/sprites/background/button/savedatatitle.png")

	if var_120_131 and var_120_132 then
		var_120_132:setFilter("nearest", "nearest")

		var_0_57 = var_120_132
	end

	var_0_4.reloadFonts()

	local var_120_133 = var_0_5 and var_0_5.mainMenuBackground or {}
	local var_120_134 = tonumber(var_120_133.mainlayers1ScrollSpeed)

	if var_120_134 == nil then
		var_120_134 = 18
	end

	local var_120_135 = tonumber(var_120_133.mainlayers2ScrollSpeed)

	if var_120_135 == nil then
		var_120_135 = var_120_134
	end

	local var_120_136 = 1
	local var_120_137 = {
		"src/sprites/mainmenu/mainbackground/mainlayers1.png",
		"sprites/mainmenu/mainbackground/mainlayers1.png"
	}
	local var_120_138 = false
	local var_120_139

	for iter_120_30, iter_120_31 in ipairs(var_120_137) do
		var_120_138, var_120_139 = pcall(love.graphics.newImage, iter_120_31)

		if var_120_138 and var_120_139 then
			break
		end
	end

	if var_120_138 and var_120_139 then
		var_120_139:setFilter("nearest", "nearest")
		table.insert(var_0_12, var_120_136, {
			compositeW = 519,
			compositeH = 286,
			x = 0,
			scrollMatchComposite = true,
			img = var_120_139,
			speed = var_120_134
		})

		var_120_136 = var_120_136 + 1
	end

	local var_120_140 = {
		"src/sprites/mainmenu/mainbackground/mainlayers2.png",
		"sprites/mainmenu/mainbackground/mainlayers2.png"
	}
	local var_120_141 = false
	local var_120_142

	for iter_120_32, iter_120_33 in ipairs(var_120_140) do
		var_120_141, var_120_142 = pcall(love.graphics.newImage, iter_120_33)

		if var_120_141 and var_120_142 then
			break
		end
	end

	if var_120_141 and var_120_142 then
		var_120_142:setFilter("nearest", "nearest")
		table.insert(var_0_12, var_120_136, {
			compositeW = 519,
			compositeH = 286,
			x = 0,
			scrollMatchComposite = true,
			img = var_120_142,
			speed = var_120_135
		})
	end

	local var_120_143 = 353
	local var_120_144 = 166
	local var_120_145 = var_120_143 + var_120_144
	local var_120_146 = 286
	local var_120_147 = 9
	local var_120_148 = var_0_5 and var_0_5.mainMenuBackground or {}
	local var_120_149 = tonumber(var_120_148.unitsFrameDur) or 0.26
	local var_120_150 = tonumber(var_120_148.goblinsFrameDur) or 0.15

	local function var_120_151(arg_122_0)
		local var_122_0 = false
		local var_122_1

		for iter_122_0, iter_122_1 in ipairs(arg_122_0) do
			var_122_0, var_122_1 = pcall(love.graphics.newImage, iter_122_1)

			if var_122_0 and var_122_1 then
				break
			end
		end

		return var_122_0 and var_122_1 or nil
	end

	local function var_120_152(arg_123_0, arg_123_1)
		arg_123_0:setFilter("nearest", "nearest")

		local var_123_0, var_123_1 = arg_123_0:getDimensions()
		local var_123_2 = arg_123_1.frameW
		local var_123_3 = arg_123_1.frameH
		local var_123_4 = {}

		for iter_123_0 = 1, var_120_147 do
			var_123_4[iter_123_0] = love.graphics.newQuad((iter_123_0 - 1) * var_123_2, 0, var_123_2, var_123_3, var_123_0, var_123_1)
		end

		table.insert(var_0_12, {
			animT = 0,
			x = 0,
			speed = 0,
			splitComposite = true,
			sheetAnim = true,
			fullscreenCover = false,
			frameIndex = 1,
			img = arg_123_0,
			compositeW = var_120_145,
			compositeH = var_120_146,
			offsetXInComposite = arg_123_1.offsetXInComposite,
			quads = var_123_4,
			frameW = var_123_2,
			frameH = var_123_3,
			frameCount = var_120_147,
			frameDur = arg_123_1.frameDur
		})
	end

	local var_120_153 = var_120_151({
		"src/sprites/mainmenu/mainbackground/units-sheet.png",
		"sprites/mainmenu/mainbackground/units-sheet.png"
	})
	local var_120_154 = var_120_151({
		"src/sprites/mainmenu/mainbackground/goblins-sheet.png",
		"sprites/mainmenu/mainbackground/goblins-sheet.png"
	})

	if var_120_153 and var_120_154 then
		var_120_152(var_120_153, {
			offsetXInComposite = 0,
			frameW = var_120_143,
			frameH = var_120_146,
			frameDur = var_120_149
		})
		var_120_152(var_120_154, {
			frameW = var_120_144,
			frameH = var_120_146,
			offsetXInComposite = var_120_143,
			frameDur = var_120_150
		})
	else
		local var_120_155 = 519
		local var_120_156 = 286
		local var_120_157 = 0.17
		local var_120_158 = {
			"src/sprites/mainmenu/mainbackground/main-sheet.png",
			"sprites/mainmenu/mainbackground/main-sheet.png"
		}
		local var_120_159 = false
		local var_120_160

		for iter_120_34, iter_120_35 in ipairs(var_120_158) do
			var_120_159, var_120_160 = pcall(love.graphics.newImage, iter_120_35)

			if var_120_159 then
				break
			end
		end

		if not var_120_159 or not var_120_160 then
			print("Failed to load main menu background (units+goblins or main-sheet fallback)")
		else
			var_120_160:setFilter("nearest", "nearest")

			local var_120_161, var_120_162 = var_120_160:getDimensions()
			local var_120_163 = {}

			for iter_120_36 = 1, var_120_147 do
				var_120_163[iter_120_36] = love.graphics.newQuad((iter_120_36 - 1) * var_120_155, 0, var_120_155, var_120_156, var_120_161, var_120_162)
			end

			table.insert(var_0_12, {
				animT = 0,
				frameIndex = 1,
				x = 0,
				speed = 0,
				sheetAnim = true,
				fullscreenCover = true,
				img = var_120_160,
				quads = var_120_163,
				frameW = var_120_155,
				frameH = var_120_156,
				frameCount = var_120_147,
				frameDur = var_120_157
			})
		end
	end

	for iter_120_37 = 1, var_0_65 do
		local var_120_164 = love.math.random() < 0.42

		table.insert(var_0_64, {
			x = love.math.random(0, 1280),
			y = love.math.random(0, 720),
			glow = var_120_164,
			phase = love.math.random() * math.pi * 2,
			speedX = (var_120_164 and love.math.random(-35, 35) or love.math.random(-50, 50)) / 10,
			speedY = (var_120_164 and love.math.random(-15, 15) or love.math.random(-20, 20)) / 10,
			alpha = love.math.random() * 0.45 + (var_120_164 and 0.35 or 0.22),
			t = love.math.random() * 100
		})
	end

	local var_120_165, var_120_166 = pcall(love.graphics.newShader, var_0_59)

	if var_120_165 then
		var_0_58 = var_120_166
	end

	local var_120_167, var_120_168 = pcall(love.graphics.newShader, var_0_63)

	if var_120_167 then
		var_0_62 = var_120_168
	end

	local var_120_169, var_120_170 = pcall(love.graphics.newShader, var_0_61)

	if var_120_169 then
		var_0_60 = var_120_170
	end

	var_0_76 = true
end

local var_0_127
local var_0_128 = 0
local var_0_129 = 0.15
local var_0_130 = {}

function var_0_4.spendOriginite(arg_124_0)
	if arg_124_0 <= 0 then
		return false
	end

	if arg_124_0 > var_0_22 then
		return false
	end

	var_0_22 = var_0_22 - arg_124_0

	table.insert(var_0_130, {
		t = 0,
		alpha = 0,
		yOffset = 0,
		xOffset = 0,
		exitDur = 0.35,
		holdDur = 0.65,
		enterDur = 0.12,
		dur = 1.12,
		text = "-" .. tostring(arg_124_0),
		color = {
			1,
			0.2,
			0.2,
			1
		}
	})

	return true
end

local var_0_131 = 0.3

var_0_4.inputCooldown = 0

if var_0_4.collectionLocked == nil then
	var_0_4.collectionLocked = true
end

if var_0_4.achievementLocked == nil then
	var_0_4.achievementLocked = true
end

function var_0_4.getDebugCounts()
	return {
		particles = #var_0_64,
		floatingTexts = #var_0_130,
		layers = #var_0_12
	}
end

function var_0_4.updateCurrency(arg_126_0)
	if var_0_23 ~= var_0_22 then
		local var_126_0 = var_0_22 - var_0_23

		if math.abs(var_126_0) < 0.5 then
			var_0_23 = var_0_22
		else
			var_0_23 = var_0_23 + var_126_0 * math.min(1, arg_126_0 * 5)
		end
	end

	for iter_126_0 = #var_0_130, 1, -1 do
		local var_126_1 = var_0_130[iter_126_0]

		var_126_1.t = var_126_1.t + arg_126_0

		local var_126_2 = math.max(0.001, var_126_1.enterDur or 0.12)
		local var_126_3 = math.max(0, var_126_1.holdDur or 0.65)
		local var_126_4 = math.max(0.001, var_126_1.exitDur or 0.35)
		local var_126_5 = var_126_2 + var_126_3 + var_126_4

		var_126_1.dur = var_126_5

		local var_126_6 = 0
		local var_126_7 = 0
		local var_126_8 = 18
		local var_126_9 = 10
		local var_126_10 = 20

		if var_126_2 > var_126_1.t then
			local var_126_11 = var_0_89(var_126_1.t / var_126_2)

			var_126_1.alpha = var_126_11
			var_126_1.xOffset = 0
			var_126_1.yOffset = var_0_88(var_126_8, var_126_9, var_126_11)
		elseif var_126_1.t < var_126_2 + var_126_3 then
			var_126_1.alpha = 1
			var_126_1.xOffset = 0
			var_126_1.yOffset = var_126_9
		else
			local var_126_12 = var_0_86((var_126_1.t - var_126_2 - var_126_3) / var_126_4, 0, 1)
			local var_126_13 = var_0_89(var_126_12)

			var_126_1.alpha = 1 - var_126_12
			var_126_1.xOffset = 0
			var_126_1.yOffset = var_0_88(var_126_9, var_126_10, var_126_13)
		end

		if var_126_5 <= var_126_1.t then
			table.remove(var_0_130, iter_126_0)
		end
	end
end

function var_0_4.update(arg_127_0, arg_127_1, arg_127_2)
	local var_127_0 = package.loaded["src.ui.ranking"]

	if var_127_0 and var_127_0.isOpen() then
		arg_127_1, arg_127_2 = -9999, -9999
	end

	local var_127_1 = package.loaded["src.ui.achievements"]

	if var_127_1 and var_127_1.isOpen() then
		arg_127_1, arg_127_2 = -9999, -9999
	end

	var_0_4.updateCurrency(arg_127_0)

	local var_127_2 = var_0_5 and var_0_5.menuSettings and var_0_5.menuSettings.sfxVolume or 1

	if var_0_29 and var_0_29.setVolume then
		var_0_29:setVolume(var_127_2 * 1.6)
	end

	if var_0_30 and var_0_30.setVolume then
		var_0_30:setVolume(var_127_2 * 1.6)
	end

	if var_0_31 and var_0_31.setVolume then
		var_0_31:setVolume(var_127_2 * 1.8)
	end

	var_0_4.refreshCollectionLock()
	var_0_4.refreshAchievementLock()

	if var_0_4.collectionLocked and var_0_4.collection.isOpen() then
		var_0_4.collection.close()
	end

	if var_0_4.collection.isOpen() then
		if var_0_4.collection.update(arg_127_0, arg_127_1, arg_127_2) == "closed" then
			local var_127_3 = var_0_4._stageSelectFlow

			if var_127_3 then
				var_127_3.active = true
				var_127_3.phase = "show"
				var_127_3.t = 0
			end
		end

		arg_127_1, arg_127_2 = -10000, -10000
	end

	local var_127_4 = var_0_4.stageSelect
	local var_127_5 = var_0_4._stageSelectFlow
	local var_127_6 = var_0_5 and var_0_5.scale or 1
	local var_127_7 = (var_127_5 and var_127_5.floatLogoPx or 18) * var_127_6
	local var_127_8 = (var_127_5 and var_127_5.floatButtonsPx or 18) * var_127_6

	if var_127_5 and var_127_5.active and var_127_5.phase == "hide" then
		var_127_5.t = (var_127_5.t or 0) + arg_127_0

		local var_127_9 = var_0_89((var_127_5.t or 0) / math.max(0.001, var_127_5.hideDur or 0.3))

		var_0_4._menuFadeAlpha = 1 - var_127_9
		var_0_4._menuLogoOffsetY = -var_127_7 * var_127_9
		var_0_4._menuButtonsOffsetY = var_127_8 * var_127_9

		if (var_127_5.t or 0) >= (var_127_5.hideDur or 0.3) then
			var_0_4._menuFadeAlpha = 0
			var_0_4._menuLogoOffsetY = -var_127_7
			var_0_4._menuButtonsOffsetY = var_127_8
			var_127_5.phase = "gap"
			var_127_5.t = 0
		end
	elseif var_127_5 and var_127_5.active and var_127_5.phase == "gap" then
		var_127_5.t = (var_127_5.t or 0) + arg_127_0
		var_0_4._menuFadeAlpha = 0
		var_0_4._menuLogoOffsetY = -var_127_7
		var_0_4._menuButtonsOffsetY = var_127_8

		if (var_127_5.t or 0) >= (var_127_5.gapDur or 0.1) then
			if var_127_5.target == "collection" then
				var_0_4.collection.open(var_0_5, var_0_6, var_0_124())
			elseif var_127_5.target == "mode" then
				var_0_4._ms().open(var_0_4._modeHost())
			else
				var_0_120(var_0_5)
			end

			var_127_5.target = nil
			var_127_5.phase = "idle"
			var_127_5.active = false
			var_127_5.t = 0
		end
	elseif var_127_5 and var_127_5.active and var_127_5.phase == "show" then
		var_127_5.t = (var_127_5.t or 0) + arg_127_0

		local var_127_10 = var_0_90((var_127_5.t or 0) / math.max(0.001, var_127_5.showDur or 0.22))

		var_0_4._menuFadeAlpha = var_127_10
		var_0_4._menuLogoOffsetY = -var_127_7 * (1 - var_127_10)
		var_0_4._menuButtonsOffsetY = var_127_8 * (1 - var_127_10)

		if (var_127_5.t or 0) >= (var_127_5.showDur or 0.22) then
			var_0_4._menuFadeAlpha = 1
			var_0_4._menuLogoOffsetY = 0
			var_0_4._menuButtonsOffsetY = 0
			var_127_5.phase = "idle"
			var_127_5.active = false
			var_127_5.t = 0
		end
	elseif var_127_4 and var_127_4.active or var_0_4.collection.isOpen() or var_0_4._ms().hidesMenu() then
		var_0_4._menuFadeAlpha = 0
		var_0_4._menuLogoOffsetY = -var_127_7
		var_0_4._menuButtonsOffsetY = var_127_8
	elseif not var_127_5 or not var_127_5.active then
		var_0_4._menuFadeAlpha = 1
		var_0_4._menuLogoOffsetY = 0
		var_0_4._menuButtonsOffsetY = 0
	end

	if var_127_4 and var_127_4.active then
		local var_127_11 = var_0_5 and var_0_5.pauseOverlay and var_0_5.pauseOverlay.spring or {
			k = 90,
			maxVel = 2000,
			damping = 14
		}
		local var_127_12 = tonumber(var_127_11.k or 90) or 90
		local var_127_13 = tonumber(var_127_11.damping or 14) or 14
		local var_127_14 = tonumber(var_127_11.maxVel or 2000) or 2000

		if var_127_4.phase == "leave" then
			var_127_12 = var_127_12 * 1.35
			var_127_13 = var_127_13 * 1
			var_127_14 = var_127_14 * 1.5
		end

		local var_127_15 = (var_127_4.targetY or 0) - (var_127_4.y or 0)

		var_127_4.v = (var_127_4.v or 0) + var_127_15 * var_127_12 * arg_127_0

		local var_127_16 = math.exp(-var_127_13 * arg_127_0)

		var_127_4.v = var_127_4.v * var_127_16
		var_127_4.v = var_0_86(var_127_4.v, -var_127_14, var_127_14)
		var_127_4.y = (var_127_4.y or 0) + var_127_4.v * arg_127_0

		local var_127_17 = var_127_4.snapEps or 0.5
		local var_127_18 = 10

		if var_127_4.phase == "leave" then
			var_127_17 = math.max(var_127_17, 2)
			var_127_18 = 35
		end

		if var_127_17 >= math.abs(var_127_15) and var_127_18 >= math.abs(var_127_4.v) then
			var_127_4.y = var_127_4.targetY or 0
			var_127_4.v = 0

			if var_127_4.phase == "leave" then
				var_127_4.active = false
				var_127_4.phase = "idle"
				var_127_4.stageRects = nil

				if not var_0_4._resumeModeAfterStage() then
					local var_127_19 = var_0_4._stageSelectFlow

					if var_127_19 then
						var_127_19.active = true
						var_127_19.phase = "show"
						var_127_19.t = 0
					end
				end
			elseif var_127_4.phase ~= "tomode" then
				var_127_4.phase = "idle"
			end
		end

		if var_127_4.diffActive or var_127_4.diffY and var_127_4.diffY < (var_0_5.virtual.H or 720) then
			local var_127_20 = var_0_5 and var_0_5.virtual and var_0_5.virtual.H or 720
			local var_127_21 = (var_127_4.diffActive or var_127_4.diffClosing or var_127_4.machineActive) and 0 or var_127_20
			local var_127_22 = 110
			local var_127_23 = 16
			local var_127_24 = var_127_21 - (var_127_4.diffY or var_127_20)

			var_127_4.diffV = (var_127_4.diffV or 0) + var_127_24 * var_127_22 * arg_127_0
			var_127_4.diffV = var_127_4.diffV * math.exp(-var_127_23 * arg_127_0)
			var_127_4.diffY = (var_127_4.diffY or var_127_20) + var_127_4.diffV * arg_127_0

			if math.abs(var_127_24) < 0.5 and math.abs(var_127_4.diffV) < 10 then
				var_127_4.diffY = var_127_21
				var_127_4.diffV = 0
			end
		end

		var_127_4.diffAppearProg = var_127_4.diffAppearProg or {
			0,
			0,
			0
		}
		var_127_4.diffTimers = var_127_4.diffTimers or {
			0,
			0,
			0
		}

		local var_127_25 = var_0_5 and var_0_5.virtual and var_0_5.virtual.H or 720
		local var_127_26 = (var_127_4.y or 0) <= -var_127_25 * 0.8
		local var_127_27 = var_0_4.getRunSave(var_127_4.selectedStage) ~= nil
		local var_127_28 = var_0_5 and var_0_5.stageSelectOverlay and var_0_5.stageSelectOverlay.runSaveSlot or {}
		local var_127_29 = tonumber(var_127_28.appearAfterHardProgress or 0.18) or 0.18
		local var_127_30 = tonumber(var_127_28.appearSpeed or 1.6) or 1.6

		var_127_4.saveSlotAppearTimer = tonumber(var_127_4.saveSlotAppearTimer or 0) or 0
		var_127_4.saveSlotAppearProg = tonumber(var_127_4.saveSlotAppearProg or 0) or 0

		for iter_127_0 = 1, 3 do
			local var_127_31 = (iter_127_0 - 1) * 0.22

			if var_127_4.diffActive and var_127_26 then
				var_127_4.diffTimers[iter_127_0] = math.min(1.5, var_127_4.diffTimers[iter_127_0] + arg_127_0 * 1.6)
			elseif not var_127_4.diffActive then
				local var_127_32 = false

				if iter_127_0 == 3 then
					var_127_32 = not var_127_27 or var_127_4.saveSlotAppearProg <= 0.8
				elseif iter_127_0 == 2 then
					if var_127_4.diffAppearProg and var_127_4.diffAppearProg[3] <= 0.8 then
						var_127_32 = true
					end
				elseif iter_127_0 == 1 and var_127_4.diffAppearProg and var_127_4.diffAppearProg[2] <= 0.8 then
					var_127_32 = true
				end

				if var_127_32 then
					var_127_4.diffTimers[iter_127_0] = math.max(0, var_127_4.diffTimers[iter_127_0] - arg_127_0 * 3.5)
				end
			end

			local var_127_33 = var_0_86((var_127_4.diffTimers[iter_127_0] - var_127_31) / 0.8, 0, 1.5)

			var_127_4.diffAppearProg[iter_127_0] = var_127_33
		end

		if var_127_4.diffActive and var_127_26 and var_127_27 and var_127_29 <= (var_127_4.diffAppearProg[3] or 0) then
			var_127_4.saveSlotAppearTimer = math.min(1.2, var_127_4.saveSlotAppearTimer + arg_127_0 * var_127_30)
		elseif not var_127_4.diffActive or not var_127_27 then
			var_127_4.saveSlotAppearTimer = math.max(0, var_127_4.saveSlotAppearTimer - arg_127_0 * 3.5)
		end

		var_127_4.saveSlotAppearProg = var_0_86(var_127_4.saveSlotAppearTimer / 0.8, 0, 1.5)

		if var_127_4.diffClosing and var_127_4.diffAppearProg and var_127_4.diffAppearProg[1] <= 0.01 then
			var_127_4.targetY = 0
			var_127_4.diffClosing = false
		end

		if var_127_4._dropSfxT ~= nil and not var_127_4._dropSfxPlayed then
			var_127_4._dropSfxT = var_127_4._dropSfxT - arg_127_0

			if var_127_4._dropSfxT <= 0 then
				var_0_32()

				var_127_4._dropSfxPlayed = true
			end
		end

		local var_127_34 = var_0_5 and var_0_5.virtual and var_0_5.virtual.H or 720
		local var_127_35 = var_0_86(((var_127_4.y or 0) + var_127_34) / math.max(1, var_127_34), 0, 1)
		local var_127_36 = var_0_86((var_127_34 - (var_127_4.diffY or var_127_34)) / math.max(1, var_127_34), 0, 1)
		local var_127_37 = math.max(var_127_35, var_127_36)
		local var_127_38 = var_127_4.phase == "leave" and 0 or var_127_37

		if var_127_4.back then
			var_127_4.back.alpha = var_0_88(var_127_4.back.alpha or 0, var_127_38, arg_127_0 * 10)
		end

		if var_0_40 and var_127_4.back then
			local var_127_39 = arg_127_1 or -9999
			local var_127_40 = arg_127_2 or -9999
			local var_127_41, var_127_42 = var_0_40:getDimensions()
			local var_127_43 = 60
			local var_127_44 = 60
			local var_127_45 = 0.9
			local var_127_46 = var_0_86(var_127_4.back.alpha or 0, 0, 1)
			local var_127_47 = var_127_4.back.scale or var_127_45
			local var_127_48 = var_127_41 * var_127_47
			local var_127_49 = var_127_42 * var_127_47

			var_127_4.back.rect = {
				x = var_127_43 - var_127_48 / 2,
				y = var_127_44 - var_127_49 / 2,
				w = var_127_48,
				h = var_127_49
			}

			local var_127_50 = var_127_4.back.rect
			local var_127_51 = var_127_39 >= var_127_50.x and var_127_39 <= var_127_50.x + var_127_50.w and var_127_40 >= var_127_50.y and var_127_40 <= var_127_50.y + var_127_50.h

			if var_127_46 > 0.05 and var_127_51 and not var_127_4.back._hovered and var_0_29 then
				if var_0_29:isPlaying() then
					var_0_29:stop()
				end

				if not Controller or not Controller.muteHover or not Controller.muteHover() then
					var_0_29:play()
				end
			end

			var_127_4.back._hovered = var_127_51

			local var_127_52 = var_127_45

			if var_127_4.back.pressed then
				var_127_52 = 0.85
				var_127_4.back.scale = var_127_4.back.scale + (var_127_52 - var_127_4.back.scale) * math.min(1, arg_127_0 * 20)
			elseif var_127_51 then
				var_127_52 = 1
				var_127_4.back.scale = var_127_4.back.scale + (var_127_52 - var_127_4.back.scale) * math.min(1, arg_127_0 * 12)
			else
				var_127_4.back.scale = var_127_4.back.scale + (var_127_52 - var_127_4.back.scale) * math.min(1, arg_127_0 * 10)
			end

			local var_127_53 = var_0_88(0.82, 1, var_127_46)

			var_127_4.back._drawScale = (var_127_4.back.scale or var_127_45) * var_127_53
		end

		require("src.ui.ranking").menuCrownUpdate(arg_127_0, arg_127_1 or -9999, arg_127_2 or -9999, var_127_4.diffActive == true and not var_127_4.machineActive and not var_127_4.diffClosing, var_127_4.back and var_127_4.back.alpha or 0)
		require("src.ui.ranking").menuPlaceUpdate(arg_127_1 or -9999, arg_127_2 or -9999, var_127_4.diffActive == true and not var_127_4.machineActive and not var_127_4.diffClosing)

		if (var_127_4.pageSlideT or 0) > 0 then
			var_127_4.pageSlideT = math.max(0, (var_127_4.pageSlideT or 0) - arg_127_0)

			if var_127_4.pageSlideT <= 0 then
				var_127_4.pageSlideDir = 0
				var_127_4.pageFrom = var_0_107(var_127_4)
				var_127_4.pageTo = var_0_107(var_127_4)

				if var_127_4.phase == "tomode" then
					var_127_4.active = false
					var_127_4.phase = "idle"
					var_127_4.stageRects = nil
					var_127_4.titleAlpha = nil

					var_0_4._resumeModeAfterStage()
				end
			end
		end

		if var_127_4.titleAlpha ~= nil then
			if var_127_4.phase == "tomode" then
				var_127_4.titleAlpha = math.max(0, var_127_4.titleAlpha - arg_127_0 / 0.25)
			elseif var_127_4.titleAlpha < 1 then
				var_127_4.titleAlpha = math.min(1, var_127_4.titleAlpha + arg_127_0 / 0.35)
			end
		end

		var_127_4.pageArrow = var_127_4.pageArrow or {
			hovered = false,
			scale = 1
		}

		local var_127_54 = var_0_105(var_0_5, var_127_4, math.floor((var_127_4.y or 0) + 0.5))
		local var_127_55 = not var_127_4.diffActive and var_0_112(var_0_5, var_127_4, var_127_54) or nil

		var_127_4.pageArrow.rect = var_127_55

		local var_127_56 = arg_127_1 or -9999
		local var_127_57 = arg_127_2 or -9999
		local var_127_58 = false

		if var_127_55 and (var_127_4.pageSlideT or 0) <= 0 then
			var_127_58 = var_127_56 >= var_127_55.x and var_127_56 <= var_127_55.x + var_127_55.w and var_127_57 >= var_127_55.y and var_127_57 <= var_127_55.y + var_127_55.h
		end

		if var_127_58 and not var_127_4.pageArrow.hovered and var_0_29 then
			if var_0_29:isPlaying() then
				var_0_29:stop()
			end

			if not Controller or not Controller.muteHover or not Controller.muteHover() then
				var_0_29:play()
			end
		end

		var_127_4.pageArrow.hovered = var_127_58

		local var_127_59 = var_127_4.pagePressed and 0.9 or var_127_58 and 1.1 or 1

		var_127_4.pageArrow.scale = var_0_88(var_127_4.pageArrow.scale or 1, var_127_59, arg_127_0 * (var_127_4.pagePressed and 20 or 12))

		local var_127_60 = arg_127_1 or -9999
		local var_127_61 = arg_127_2 or -9999
		local var_127_62 = math.floor((var_127_4.y or 0) + 0.5)
		local var_127_63 = var_0_105(var_0_5, var_127_4, var_127_62)
		local var_127_64 = var_127_4.hoveredIndex
		local var_127_65

		if not var_127_63 then
			var_127_4.stageRects = nil
		else
			var_127_4.stageRects = {}

			for iter_127_1 = 1, var_127_63.cols or 3 do
				local var_127_66 = var_0_108(var_127_4, iter_127_1)
				local var_127_67 = var_127_63.x0 + (iter_127_1 - 1) * (var_127_63.cardW * var_127_63.scale + var_127_63.gap)
				local var_127_68 = var_127_63.y0
				local var_127_69 = var_127_63.cardW * var_127_63.scale
				local var_127_70 = var_127_63.cardH * var_127_63.scale
				local var_127_71 = {
					x = var_127_67,
					yBase = var_127_68,
					y = var_127_68,
					w = var_127_69,
					h = var_127_70,
					s = var_127_63.scale,
					stageKey = var_127_66
				}
				local var_127_72, var_127_73 = var_0_109(var_127_66)

				if var_127_72 then
					local var_127_74 = var_127_72:getWidth()
					local var_127_75 = var_127_72:getHeight()
					local var_127_76

					var_127_71.stageArtX, var_127_76 = math.floor(var_127_67 + (var_127_63.cardW * var_127_63.scale - var_127_74 * var_127_63.scale) * 0.5 + 0.5), math.floor(var_127_68 + (var_127_63.cardH * var_127_63.scale - var_127_75 * var_127_63.scale) * 0.5 + 0.5)
					var_127_71.stageArtYBase = var_127_76
					var_127_71.stageArtY = var_127_76
					var_127_71.stageArtData = var_127_73
				end

				var_127_4.stageRects[iter_127_1] = var_127_71

				local var_127_77 = iter_127_1 == 1 and var_0_43 or var_0_44

				if var_127_77 and (var_127_4.pageSlideT or 0) <= 0 then
					local var_127_78 = var_127_64 == iter_127_1 and 2 or 1

					if var_0_102(var_127_77, var_127_60, var_127_61, var_127_67, var_127_68, var_127_63.scale, var_127_78, 0.05) then
						var_127_65 = iter_127_1
					elseif var_127_71.stageArtData and var_127_71.stageArtX and var_127_71.stageArtYBase and var_0_102(var_127_71.stageArtData, var_127_60, var_127_61, var_127_71.stageArtX, var_127_71.stageArtYBase, var_127_63.scale, var_127_78, 0.05) then
						var_127_65 = iter_127_1
					end
				elseif (var_127_4.pageSlideT or 0) <= 0 and var_127_67 <= var_127_60 and var_127_60 <= var_127_67 + var_127_69 and var_127_68 <= var_127_61 and var_127_61 <= var_127_68 + var_127_70 then
					var_127_65 = iter_127_1
				end
			end
		end

		local var_127_79 = 0.1

		if var_127_65 == nil and var_127_64 ~= nil then
			var_127_4.hoverGraceT = (var_127_4.hoverGraceT or 0) + arg_127_0

			if var_127_79 >= (var_127_4.hoverGraceT or 0) then
				var_127_65 = var_127_64
			end
		else
			var_127_4.hoverGraceT = 0
		end

		var_127_4.hoveredIndex = var_127_65

		if var_127_65 and var_127_65 ~= var_127_64 and var_0_29 then
			if var_0_29:isPlaying() then
				var_0_29:stop()
			end

			if not Controller or not Controller.muteHover or not Controller.muteHover() then
				var_0_29:play()
			end
		end

		var_127_4.hoverProg = var_127_4.hoverProg or {}
		var_127_4.pressedProg = var_127_4.pressedProg or {}
		var_127_4.clickFeedbacks = var_127_4.clickFeedbacks or {}

		local var_127_80 = var_127_63 and var_127_63.cols or 3

		for iter_127_2 = 1, var_127_80 do
			local var_127_81 = var_127_4.hoveredIndex == iter_127_2 and 1 or 0

			var_127_4.hoverProg[iter_127_2] = var_0_88(var_127_4.hoverProg[iter_127_2] or 0, var_127_81, arg_127_0 * 14)

			if var_127_4.clickFeedbacks[iter_127_2] and var_127_4.clickFeedbacks[iter_127_2] > 0 then
				var_127_4.clickFeedbacks[iter_127_2] = var_127_4.clickFeedbacks[iter_127_2] - arg_127_0

				if var_127_4.clickFeedbacks[iter_127_2] < 0 then
					var_127_4.clickFeedbacks[iter_127_2] = 0
				end
			end

			var_127_4.shakeFeedbacks = var_127_4.shakeFeedbacks or {}

			if var_127_4.shakeFeedbacks[iter_127_2] and var_127_4.shakeFeedbacks[iter_127_2] > 0 then
				var_127_4.shakeFeedbacks[iter_127_2] = var_127_4.shakeFeedbacks[iter_127_2] - arg_127_0

				if var_127_4.shakeFeedbacks[iter_127_2] < 0 then
					var_127_4.shakeFeedbacks[iter_127_2] = 0
				end
			end

			local var_127_82 = var_127_4.clickFeedbacks[iter_127_2] and var_127_4.clickFeedbacks[iter_127_2] > 0
			local var_127_83 = (var_127_4.pressedIndex == iter_127_2 or var_127_82) and 1 or 0

			var_127_4.pressedProg[iter_127_2] = var_0_88(var_127_4.pressedProg[iter_127_2] or 0, var_127_83, arg_127_0 * 25)
		end

		var_127_4.unlockedStages = var_127_4.unlockedStages or {
			true,
			false,
			false,
			false,
			false,
			false
		}

		if not var_127_4.prevUnlockedStages then
			var_127_4.prevUnlockedStages = {}

			for iter_127_3, iter_127_4 in pairs(var_127_4.unlockedStages) do
				var_127_4.prevUnlockedStages[iter_127_3] = iter_127_4
			end
		end

		var_127_4.unlockAnims = var_127_4.unlockAnims or {}
		var_127_4.pendingStageUnlockAnims = var_127_4.pendingStageUnlockAnims or {}
		var_127_4.newStages = var_127_4.newStages or {}

		for iter_127_5 = 1, var_127_4.maxStages or 6 do
			local var_127_84 = _G.isDemoContentLocked and _G.isDemoContentLocked(iter_127_5, 1)
			local var_127_85 = var_127_4.unlockedStages[iter_127_5] == true and not var_127_84
			local var_127_86 = var_127_4.prevUnlockedStages[iter_127_5] == true

			if var_127_84 then
				var_127_4.unlockedStages[iter_127_5] = false
			end

			if var_127_85 and not var_127_86 then
				var_127_4.pendingStageUnlockAnims[iter_127_5] = true
				var_127_4.newStages[iter_127_5] = true
			elseif var_127_84 or not var_127_85 and var_127_86 then
				var_127_4.unlockAnims[iter_127_5] = nil
				var_127_4.pendingStageUnlockAnims[iter_127_5] = nil
				var_127_4.newStages[iter_127_5] = nil
			end

			var_127_4.prevUnlockedStages[iter_127_5] = var_127_85
		end

		if var_127_63 and (var_127_4.pageSlideT or 0) <= 0 and not var_127_4.diffActive then
			for iter_127_6 = 1, var_127_63.cols or 3 do
				local var_127_87 = var_0_108(var_127_4, iter_127_6)

				if var_127_4.pendingStageUnlockAnims[var_127_87] and var_127_4.unlockedStages[var_127_87] == true then
					var_127_4.unlockAnims[var_127_87] = {
						duration = 1.6,
						t = 0,
						active = true
					}
					var_127_4.pendingStageUnlockAnims[var_127_87] = nil
				end
			end
		end

		for iter_127_7 = 1, var_127_4.maxStages or 6 do
			local var_127_88 = var_127_4.unlockAnims[iter_127_7]

			if var_127_88 and var_127_88.active then
				var_127_88.t = var_127_88.t + arg_127_0

				if var_127_88.t >= var_127_88.duration then
					var_127_88.active = false
					var_127_88.t = var_127_88.duration
				end
			end
		end

		if var_127_4.diffY and var_127_4.diffY < (var_0_5.virtual.H or 720) then
			local var_127_89 = arg_127_1 or -9999
			local var_127_90 = arg_127_2 or -9999
			local var_127_91 = 0
			local var_127_92 = var_0_117(var_0_5, var_127_91)
			local var_127_93

			if not var_127_92 then
				var_127_4.diffRects = nil
			else
				var_127_4.diffRects = {}

				for iter_127_8 = 1, 3 do
					local var_127_94 = var_127_92.x0 + (iter_127_8 - 1) * (var_127_92.cardW * var_127_92.scale + var_127_92.gap)
					local var_127_95 = var_127_92.y0
					local var_127_96, var_127_97 = var_0_4._diffCard(iter_127_8)
					local var_127_98 = var_127_96 and var_127_96:getWidth() or var_127_92.cardW
					local var_127_99 = var_127_94 - math.floor((var_127_98 - var_127_92.cardW) * 0.5 * var_127_92.scale + 0.5)

					var_127_4.diffRects[iter_127_8] = {
						x = var_127_99,
						y = var_127_95,
						w = var_127_98 * var_127_92.scale,
						h = var_127_92.cardH * var_127_92.scale,
						s = var_127_92.scale,
						hidden = var_127_96 == nil or nil
					}

					if var_127_97 and var_0_102(var_127_97, var_127_89, var_127_90, var_127_99, var_127_95, var_127_92.scale, 1, 0.05) then
						var_127_93 = iter_127_8
					end
				end
			end

			var_127_4.diffHoverIdx = var_127_93
			var_127_4.diffHoverProg = var_127_4.diffHoverProg or {
				0,
				0,
				0
			}
			var_127_4.diffPressedProg = var_127_4.diffPressedProg or {
				0,
				0,
				0
			}
			var_127_4.diffClickFeedbacks = var_127_4.diffClickFeedbacks or {
				0,
				0,
				0
			}

			for iter_127_9 = 1, 3 do
				local var_127_100 = var_127_4.diffHoverIdx == iter_127_9 and 1 or 0

				var_127_4.diffHoverProg[iter_127_9] = var_0_88(var_127_4.diffHoverProg[iter_127_9] or 0, var_127_100, arg_127_0 * 14)

				if var_127_4.diffClickFeedbacks[iter_127_9] and var_127_4.diffClickFeedbacks[iter_127_9] > 0 then
					var_127_4.diffClickFeedbacks[iter_127_9] = var_127_4.diffClickFeedbacks[iter_127_9] - arg_127_0
				end

				var_127_4.diffShakeFeedbacks = var_127_4.diffShakeFeedbacks or {}

				if var_127_4.diffShakeFeedbacks[iter_127_9] and var_127_4.diffShakeFeedbacks[iter_127_9] > 0 then
					var_127_4.diffShakeFeedbacks[iter_127_9] = var_127_4.diffShakeFeedbacks[iter_127_9] - arg_127_0

					if var_127_4.diffShakeFeedbacks[iter_127_9] < 0 then
						var_127_4.diffShakeFeedbacks[iter_127_9] = 0
					end
				end

				local var_127_101 = (var_127_4.diffPressedIdx == iter_127_9 or var_127_4.diffClickFeedbacks[iter_127_9] and var_127_4.diffClickFeedbacks[iter_127_9] > 0) and 1 or 0

				var_127_4.diffPressedProg[iter_127_9] = var_0_88(var_127_4.diffPressedProg[iter_127_9] or 0, var_127_101, arg_127_0 * 25)
			end

			local var_127_102 = var_0_4.getRunSave(var_127_4.selectedStage) and var_127_4.diffActive and (var_127_4.saveSlotAppearProg or 0) >= 0.35 and var_0_118(var_0_5) or nil

			var_127_4.saveSlotRect = var_127_102
			var_127_4.saveSlotHovered = var_127_102 ~= nil and var_127_89 >= var_127_102.x and var_127_89 <= var_127_102.x + var_127_102.w and var_127_90 >= var_127_102.y and var_127_90 <= var_127_102.y + var_127_102.h
			var_127_4.saveSlotHoverProg = var_0_88(var_127_4.saveSlotHoverProg or 0, var_127_4.saveSlotHovered and 1 or 0, arg_127_0 * 14)
			var_127_4.saveSlotClickFeedback = math.max(0, (tonumber(var_127_4.saveSlotClickFeedback or 0) or 0) - arg_127_0)

			local var_127_103 = var_127_4.saveSlotPressed or (var_127_4.saveSlotClickFeedback or 0) > 0

			var_127_4.saveSlotPressedProg = var_0_88(var_127_4.saveSlotPressedProg or 0, var_127_103 and 1 or 0, arg_127_0 * 25)

			if not var_127_102 then
				var_127_4.saveSlotPressed = false
				var_127_4.saveSlotClickFeedback = 0
				var_127_4.saveSlotHoverProg = var_0_88(var_127_4.saveSlotHoverProg or 0, 0, arg_127_0 * 14)
				var_127_4.saveSlotPressedProg = var_0_88(var_127_4.saveSlotPressedProg or 0, 0, arg_127_0 * 25)
			end
		end
	end

	local var_127_104 = var_0_4._updateMachineSelect(arg_127_0, arg_127_1, arg_127_2)

	if var_127_104 then
		return var_127_104
	end

	var_0_4._updateModeSelect(arg_127_0, arg_127_1, arg_127_2)

	if var_0_4.inputCooldown and var_0_4.inputCooldown > 0 then
		var_0_4.inputCooldown = var_0_4.inputCooldown - arg_127_0

		if var_0_4.inputCooldown < 0 then
			var_0_4.inputCooldown = 0
		end
	end

	if var_0_4.collectionShake then
		var_0_4.collectionShake.t = (var_0_4.collectionShake.t or 0) + arg_127_0

		local var_127_105 = var_0_4.collectionShake.dur or 0

		if var_127_105 > 0 and var_127_105 <= (var_0_4.collectionShake.t or 0) then
			var_0_4.collectionShake = nil
		end
	end

	if var_0_4.achievementShake then
		var_0_4.achievementShake.t = (var_0_4.achievementShake.t or 0) + arg_127_0

		local var_127_106 = var_0_4.achievementShake.dur or 0

		if var_127_106 > 0 and var_127_106 <= (var_0_4.achievementShake.t or 0) then
			var_0_4.achievementShake = nil
		end
	end

	if var_0_127 then
		var_0_128 = var_0_128 - arg_127_0

		if var_0_128 <= 0 then
			local var_127_107 = var_0_127

			var_0_127 = nil

			if var_127_107 ~= "open_exit_modal" then
				if var_127_107 == "play" then
					if not var_0_4.exitConfirm or not var_0_4.exitConfirm.active then
						var_0_4._beginModeSelect()
					end

					return nil
				end

				if var_127_107 == "collection" then
					if (not var_0_4.exitConfirm or not var_0_4.exitConfirm.active) and not var_0_4.collectionLocked then
						var_0_123()
					end

					return nil
				end

				return var_127_107
			else
				var_0_4.openConfirm(var_0_5, "exit", var_0_2.getText("menu_exit_confirm", var_0_5 and var_0_5.menuSettings and var_0_5.menuSettings.language or "ko"))

				return nil
			end
		end
	end

	if not var_0_76 then
		var_0_126()
	end

	for iter_127_10, iter_127_11 in ipairs(var_0_12) do
		if iter_127_11.sheetAnim then
			iter_127_11.animT = (iter_127_11.animT or 0) + arg_127_0

			local var_127_108 = iter_127_11.frameDur or 0.17

			while var_127_108 <= iter_127_11.animT do
				iter_127_11.animT = iter_127_11.animT - var_127_108

				local var_127_109 = iter_127_11.frameCount or 1

				iter_127_11.frameIndex = (iter_127_11.frameIndex or 1) % var_127_109 + 1
			end
		end

		iter_127_11.x = (iter_127_11.x - iter_127_11.speed * arg_127_0) % iter_127_11.img:getWidth()
	end

	for iter_127_12, iter_127_13 in ipairs(var_0_64) do
		iter_127_13.x = iter_127_13.x + iter_127_13.speedX * arg_127_0
		iter_127_13.y = iter_127_13.y + iter_127_13.speedY * arg_127_0
		iter_127_13.t = iter_127_13.t + arg_127_0

		if iter_127_13.x < 0 then
			iter_127_13.x = 1280
		end

		if iter_127_13.x > 1280 then
			iter_127_13.x = 0
		end

		if iter_127_13.y < 0 then
			iter_127_13.y = 720
		end

		if iter_127_13.y > 720 then
			iter_127_13.y = 0
		end
	end

	var_0_92(var_0_125, arg_127_0)

	local var_127_110 = var_0_4.stageSelect

	if var_0_101(var_127_110) then
		local var_127_111 = var_0_5 and var_0_5.stageSelectOverlay and var_0_5.stageSelectOverlay.difficultyTitle or {}

		var_0_93(var_127_111)
		var_0_99(var_0_91, arg_127_0)
	end

	local var_127_112 = var_0_4.exitConfirm

	if var_127_112.active then
		local var_127_113 = var_0_5 and var_0_5.restartConfirm or {}
		local var_127_114 = var_127_113.spring or {}
		local var_127_115 = var_127_114.k or 90
		local var_127_116 = var_127_114.damping or 12
		local var_127_117 = var_127_114.maxVel or 2000
		local var_127_118 = var_127_112.targetY

		if var_127_112.leaving then
			var_127_118 = var_0_5 and var_0_5.virtual and var_0_5.virtual.H or 720
		end

		local var_127_119 = (var_127_118 - var_127_112.y) * var_127_115 - var_127_116 * var_127_112.v

		var_127_112.v = var_127_112.v + var_127_119 * arg_127_0

		if var_127_117 < var_127_112.v then
			var_127_112.v = var_127_117
		elseif var_127_112.v < -var_127_117 then
			var_127_112.v = -var_127_117
		end

		var_127_112.y = var_127_112.y + var_127_112.v * arg_127_0

		if var_127_112.leaving then
			local var_127_120 = var_0_5 and var_0_5.virtual and var_0_5.virtual.H or 720

			if var_127_112.y >= var_127_120 - 1 then
				var_127_112.active = false
				var_127_112.leaving = false
			end
		elseif math.abs(var_127_112.v) < 0.02 and math.abs(var_127_118 - var_127_112.y) < 0.5 then
			var_127_112.y = var_127_118
			var_127_112.v = 0
		end

		local var_127_121 = var_127_113.hoverUnderline

		if var_127_121 and var_127_121.enabled ~= false and not var_127_112.leaving then
			var_127_112.ulYesProg = var_127_112.ulYesProg or 0
			var_127_112.ulNoProg = var_127_112.ulNoProg or 0

			local var_127_122 = arg_127_1 or 0
			local var_127_123 = arg_127_2 or 0

			local function var_127_124(arg_128_0)
				return arg_128_0 and var_127_122 >= arg_128_0.x and var_127_122 <= arg_128_0.x + arg_128_0.w and var_127_123 >= arg_128_0.y and var_127_123 <= arg_128_0.y + arg_128_0.h
			end

			local var_127_125 = var_127_124(var_127_112.rectYes)
			local var_127_126 = var_127_124(var_127_112.rectNo)
			local var_127_127 = math.max(var_127_121.drawDurSec or 0.15, 0.001)
			local var_127_128 = math.max(var_127_121.retractDurSec or 0.1, 0.001)
			local var_127_129 = arg_127_0 / var_127_127
			local var_127_130 = arg_127_0 / var_127_128

			if not var_127_125 then
				var_127_112.ulYesProg = var_127_112.ulYesProg - var_127_130
			else
				var_127_112.ulYesProg = var_127_112.ulYesProg + var_127_129
			end

			if var_127_126 then
				var_127_112.ulNoProg = var_127_112.ulNoProg + var_127_129
			else
				var_127_112.ulNoProg = var_127_112.ulNoProg - var_127_130
			end

			if var_127_112.ulYesProg < 0 then
				var_127_112.ulYesProg = 0
			elseif var_127_112.ulYesProg > 1 then
				var_127_112.ulYesProg = 1
			end

			if var_127_112.ulNoProg < 0 then
				var_127_112.ulNoProg = 0
			elseif var_127_112.ulNoProg > 1 then
				var_127_112.ulNoProg = 1
			end
		end
	end

	local var_127_131 = (tonumber(var_0_4._menuFadeAlpha or 1) or 1) > 0.05 and (not var_0_4.stageSelect or not var_0_4.stageSelect.active) and (not var_0_4.exitConfirm or not var_0_4.exitConfirm.active) and not var_0_4._ms().isActive()

	if var_127_131 and var_0_4.buttons and (var_0_24 or var_0_25 or var_0_26 or var_0_27) then
		local var_127_132 = arg_127_1 or -9999
		local var_127_133 = arg_127_2 or -9999
		local var_127_134 = var_0_4.inputCooldown == 0 and var_0_81(var_0_4.buttons, var_127_132, var_127_133) or nil
		local var_127_135

		for iter_127_14, iter_127_15 in ipairs(var_0_4.buttons) do
			iter_127_15.scale = iter_127_15.scale or 1

			local var_127_136 = var_127_134 == iter_127_14
			local var_127_137 = 1

			if iter_127_15.pressed and var_0_4.inputCooldown == 0 then
				local var_127_138 = 0.9130434782608696

				iter_127_15.scale = iter_127_15.scale + (var_127_138 - iter_127_15.scale) * math.min(1, arg_127_0 * 20)
			elseif var_127_136 then
				local var_127_139 = 1.1304347826086958

				iter_127_15.scale = iter_127_15.scale + (var_127_139 - iter_127_15.scale) * math.min(1, arg_127_0 * 12)
			else
				local var_127_140 = 1

				iter_127_15.scale = iter_127_15.scale + (var_127_140 - iter_127_15.scale) * math.min(1, arg_127_0 * 10)
			end

			if var_0_4.inputCooldown > 0 then
				iter_127_15.pressed = false
			end

			if var_127_136 then
				var_127_135 = iter_127_15.id or iter_127_14
			end
		end

		if var_127_135 ~= var_0_4._lastMenuHoverId then
			if var_127_135 and var_0_29 then
				if var_0_29:isPlaying() then
					var_0_29:stop()
				end

				if not Controller or not Controller.muteHover or not Controller.muteHover() then
					var_0_29:play()
				end
			end

			var_0_4._lastMenuHoverId = var_127_135
		end
	else
		var_0_4._lastMenuHoverId = nil
	end

	local function var_127_141()
		if var_0_29 then
			if var_0_29:isPlaying() then
				var_0_29:stop()
			end

			if not Controller or not Controller.muteHover or not Controller.muteHover() then
				var_0_29:play()
			end
		end
	end

	var_0_4.upgradeState = var_0_4.upgradeState or {
		scale = 1
	}
	var_0_4.collectionState = var_0_4.collectionState or {
		scale = 1
	}
	var_0_4.achievementState = var_0_4.achievementState or {
		scale = 1
	}
	var_0_4.discordState = var_0_4.discordState or {
		scale = 1
	}

	if not var_127_131 then
		var_0_4._upgradeHovering = nil
		var_0_4._collectionHovering = nil
		var_0_4._achievementHovering = nil
		var_0_4._discordHovering = nil
	else
		local var_127_142 = arg_127_1 or -9999
		local var_127_143 = arg_127_2 or -9999
		local var_127_144 = var_0_4.upgradeRect and var_127_142 >= var_0_4.upgradeRect.x and var_127_142 <= var_0_4.upgradeRect.x + var_0_4.upgradeRect.w and var_127_143 >= var_0_4.upgradeRect.y and var_127_143 <= var_0_4.upgradeRect.y + var_0_4.upgradeRect.h
		local var_127_145 = var_0_4.collectionRect and var_127_142 >= var_0_4.collectionRect.x and var_127_142 <= var_0_4.collectionRect.x + var_0_4.collectionRect.w and var_127_143 >= var_0_4.collectionRect.y and var_127_143 <= var_0_4.collectionRect.y + var_0_4.collectionRect.h
		local var_127_146 = var_0_4.achievementRect and var_127_142 >= var_0_4.achievementRect.x and var_127_142 <= var_0_4.achievementRect.x + var_0_4.achievementRect.w and var_127_143 >= var_0_4.achievementRect.y and var_127_143 <= var_0_4.achievementRect.y + var_0_4.achievementRect.h
		local var_127_147 = var_0_4.discordRect and var_127_142 >= var_0_4.discordRect.x and var_127_142 <= var_0_4.discordRect.x + var_0_4.discordRect.w and var_127_143 >= var_0_4.discordRect.y and var_127_143 <= var_0_4.discordRect.y + var_0_4.discordRect.h

		if var_127_144 and not var_0_4._upgradeHovering then
			var_127_141()
		end

		if var_127_145 and not var_0_4._collectionHovering then
			var_127_141()
		end

		if var_127_146 and not var_0_4._achievementHovering then
			var_127_141()
		end

		if var_127_147 and not var_0_4._discordHovering then
			var_127_141()
		end

		var_0_4._upgradeHovering = var_127_144
		var_0_4._collectionHovering = var_127_145
		var_0_4._achievementHovering = var_127_146
		var_0_4._discordHovering = var_127_147
		var_0_4.upgradeState = var_0_85(var_0_4.upgradeState, var_0_4.upgradeRect, arg_127_0, var_127_142, var_127_143, var_0_4.inputCooldown)
		var_0_4.collectionState = var_0_85(var_0_4.collectionState, var_0_4.collectionRect, arg_127_0, var_127_142, var_127_143, var_0_4.inputCooldown)
		var_0_4.achievementState = var_0_85(var_0_4.achievementState, var_0_4.achievementRect, arg_127_0, var_127_142, var_127_143, var_0_4.inputCooldown)
		var_0_4.discordState = var_0_85(var_0_4.discordState, var_0_4.discordRect, arg_127_0, var_127_142, var_127_143, var_0_4.inputCooldown)
	end

	var_0_4._collectionHintAlpha = var_0_4._collectionHintAlpha or 0

	local var_127_148 = var_127_131 and var_0_4.collectionLocked and var_0_4._collectionHovering and 1 or 0

	var_0_4._collectionHintAlpha = var_0_4._collectionHintAlpha + (var_127_148 - var_0_4._collectionHintAlpha) * math.min(1, arg_127_0 * 14)
	var_0_4._achievementHintAlpha = var_0_4._achievementHintAlpha or 0

	local var_127_149 = var_127_131 and var_0_4.achievementLocked and var_0_4._achievementHovering and 1 or 0

	var_0_4._achievementHintAlpha = var_0_4._achievementHintAlpha + (var_127_149 - var_0_4._achievementHintAlpha) * math.min(1, arg_127_0 * 14)

	var_0_4._updateEndlessMedalHints(arg_127_0, arg_127_1, arg_127_2)
end

local function var_0_132(arg_130_0, arg_130_1, arg_130_2, arg_130_3, arg_130_4, arg_130_5, arg_130_6, arg_130_7, arg_130_8)
	local var_130_0 = (arg_130_7 or 0) * arg_130_3

	if var_130_0 < 0.02 or not arg_130_5 then
		return
	end

	local var_130_1 = arg_130_6 or {}
	local var_130_2 = var_0_2.getText(arg_130_8, arg_130_4)

	if not var_130_2 or var_130_2 == arg_130_8 then
		var_130_2 = var_0_2.getText("menu_full_version_locked_hint", arg_130_4)
	end

	local var_130_3 = var_0_8 or var_0_7 or love.graphics.getFont()

	love.graphics.setFont(var_130_3)

	local var_130_4 = tonumber(var_130_1.lockedHintScale) or 0.95
	local var_130_5 = tonumber(var_130_1.lockedHintPadPx) or 6
	local var_130_6 = tonumber(var_130_1.lockedHintTextOffsetY) or -2
	local var_130_7 = var_130_3:getWidth(var_130_2) * var_130_4
	local var_130_8 = var_130_3:getHeight() * var_130_4
	local var_130_9 = math.ceil(var_130_7 + var_130_5 * 2)
	local var_130_10 = math.ceil(var_130_8 + var_130_5 * 2)
	local var_130_11 = tonumber(var_130_1.lockedHintGapPx) or 8
	local var_130_12 = arg_130_5
	local var_130_13 = math.floor(var_130_12.x + var_130_12.w / 2 - var_130_9 / 2)
	local var_130_14 = math.floor(var_130_12.y - var_130_11 - var_130_10)

	if var_130_13 < 6 then
		var_130_13 = 6
	end

	if var_130_13 + var_130_9 > arg_130_1 - 6 then
		var_130_13 = arg_130_1 - 6 - var_130_9
	end

	if var_130_14 < 6 then
		var_130_14 = 6
	end

	local var_130_15 = 0.92 * var_130_0
	local var_130_16 = {
		0.95,
		0.9,
		0.78,
		var_130_0
	}
	local var_130_17 = {
		0.06,
		0.05,
		0.08,
		var_130_15
	}
	local var_130_18 = arg_130_0 and arg_130_0.tooltip

	if not var_130_18 or not var_130_18.drawPixelRoundedRect then
		love.graphics.setColor(var_130_17)
		love.graphics.rectangle("fill", var_130_13, var_130_14, var_130_9, var_130_10)
	else
		var_130_18:drawPixelRoundedRect(var_130_13, var_130_14, var_130_9, var_130_10, var_130_17, var_130_17)
	end

	love.graphics.setColor(var_130_16)

	local var_130_19 = math.floor(var_130_13 + (var_130_9 - var_130_7) * 0.5 + 0.5)
	local var_130_20 = math.floor(var_130_14 + var_130_5 + var_130_6 + 0.5)

	love.graphics.print(var_130_2, var_130_19, var_130_20, 0, var_130_4, var_130_4)
	love.graphics.setColor(1, 1, 1, 1)
end

local function var_0_133(arg_131_0)
	return var_0_2.getText("menu_full_version_locked_hint", arg_131_0)
end

function var_0_4._drawLockedCardHint(arg_132_0, arg_132_1, arg_132_2, arg_132_3, arg_132_4)
	if not arg_132_1 or not arg_132_2 then
		return
	end

	local var_132_0 = arg_132_0 and arg_132_0.virtual and arg_132_0.virtual.W or 1280
	local var_132_1 = arg_132_0 and arg_132_0.virtual and arg_132_0.virtual.H or 720
	local var_132_2 = var_0_7 or love.graphics.getFont()
	local var_132_3 = love.graphics.getFont()

	love.graphics.setFont(var_132_2)

	local var_132_4 = 0.9
	local var_132_5 = 8
	local var_132_6 = 5
	local var_132_7 = var_132_2:getWidth(arg_132_2) * var_132_4
	local var_132_8 = var_132_2:getHeight() * var_132_4
	local var_132_9 = math.ceil(var_132_7 + var_132_5 * 2)
	local var_132_10 = math.ceil(var_132_8 + var_132_6 * 2)
	local var_132_11 = math.floor(arg_132_1.x + arg_132_1.w * 0.5 - var_132_9 * 0.5 + 0.5)
	local var_132_12 = math.floor(arg_132_1.y - var_132_10 - 8 + 0.5)

	if arg_132_4 then
		var_132_12 = math.floor(arg_132_1.y + arg_132_1.h + 8 + 0.5)
	end

	if var_132_11 < 8 then
		var_132_11 = 8
	end

	if var_132_11 + var_132_9 > var_132_0 - 8 then
		var_132_11 = var_132_0 - 8 - var_132_9
	end

	if arg_132_4 and var_132_12 + var_132_10 > var_132_1 - 8 then
		var_132_12 = math.floor(arg_132_1.y - var_132_10 - 8 + 0.5)
	end

	if var_132_12 < 8 then
		var_132_12 = math.floor(arg_132_1.y + arg_132_1.h + 8 + 0.5)
	end

	local var_132_13 = math.min(1, arg_132_3 or 1)
	local var_132_14 = arg_132_0 and arg_132_0.tooltip
	local var_132_15 = {
		0.06,
		0.05,
		0.08,
		0.92 * var_132_13
	}

	if var_132_14 and var_132_14.drawPixelRoundedRect then
		var_132_14:drawPixelRoundedRect(var_132_11, var_132_12, var_132_9, var_132_10, var_132_15, var_132_15)
	else
		love.graphics.setColor(var_132_15)
		love.graphics.rectangle("fill", var_132_11, var_132_12, var_132_9, var_132_10)
	end

	love.graphics.setColor(0.95, 0.9, 0.78, var_132_13)
	love.graphics.print(arg_132_2, math.floor(var_132_11 + var_132_5 + 0.5), math.floor(var_132_12 + var_132_6 - 1 + 0.5), 0, var_132_4, var_132_4)
	love.graphics.setFont(var_132_3)
	love.graphics.setColor(1, 1, 1, 1)
end

local function var_0_134(arg_133_0, arg_133_1, arg_133_2, arg_133_3)
	if not arg_133_0 or not arg_133_1 or not arg_133_2 or not (arg_133_2 > 0.02) then
		return
	end

	local var_133_0 = arg_133_0.menuSettings and arg_133_0.menuSettings.language or "ko"
	local var_133_1
	local var_133_2 = _G.isDemoContentLocked and _G.isDemoContentLocked(arg_133_3, 1) and "menu_full_version_locked_hint" or arg_133_3 == 3 and "menu_stage_3_locked_hint" or arg_133_3 == 2 and "menu_stage_2_locked_hint" or "menu_stage_locked_hint"
	local var_133_3 = var_0_2.getText(var_133_2, var_133_0)
	local var_133_4 = love.graphics.getFont()
	local var_133_5 = var_0_7 or var_133_4

	love.graphics.setFont(var_133_5)

	local var_133_6 = arg_133_0.virtual and arg_133_0.virtual.W or 1280
	local var_133_7 = 0.9
	local var_133_8 = 7
	local var_133_9 = var_133_5:getWidth(var_133_3) * var_133_7
	local var_133_10 = var_133_5:getHeight() * var_133_7
	local var_133_11 = math.ceil(var_133_9 + var_133_8 * 2)
	local var_133_12 = math.ceil(var_133_10 + var_133_8 * 2)
	local var_133_13 = math.floor(arg_133_1.x + arg_133_1.w * 0.5 - var_133_11 * 0.5 + 0.5)
	local var_133_14 = math.floor(arg_133_1.y + arg_133_1.h + 10 + 0.5)

	if var_133_13 < 8 then
		var_133_13 = 8
	end

	if var_133_13 + var_133_11 > var_133_6 - 8 then
		var_133_13 = var_133_6 - 8 - var_133_11
	end

	local var_133_15 = arg_133_0.virtual and arg_133_0.virtual.H or 720

	if var_133_14 + var_133_12 > var_133_15 - 8 then
		var_133_14 = math.floor(arg_133_1.y - var_133_12 - 10 + 0.5)
	end

	if var_133_14 < 8 then
		var_133_14 = 8
	end

	local var_133_16 = math.min(1, arg_133_2)
	local var_133_17 = {
		0.06,
		0.05,
		0.08,
		0.92 * var_133_16
	}
	local var_133_18 = {
		0.95,
		0.9,
		0.78,
		var_133_16
	}
	local var_133_19 = arg_133_0.tooltip

	if var_133_19 and var_133_19.drawPixelRoundedRect then
		var_133_19:drawPixelRoundedRect(var_133_13, var_133_14, var_133_11, var_133_12, var_133_17, var_133_17)
	else
		love.graphics.setColor(var_133_17)
		love.graphics.rectangle("fill", var_133_13, var_133_14, var_133_11, var_133_12)
	end

	love.graphics.setColor(var_133_18)
	love.graphics.print(var_133_3, math.floor(var_133_13 + var_133_8 + 0.5), math.floor(var_133_14 + var_133_8 - 1 + 0.5), 0, var_133_7, var_133_7)
	love.graphics.setFont(var_133_4)
	love.graphics.setColor(1, 1, 1, 1)
end

local function var_0_135()
	local var_134_0 = var_0_4.stageSelect

	if not var_134_0 then
		return
	end

	if var_134_0.unlockedStages == nil then
		var_134_0.unlockedStages = {
			true,
			false,
			false,
			false,
			false,
			false
		}
	end

	local var_134_1 = var_134_0.clearedDifficulties or {}

	var_134_0.unlockedStages[1] = true
	var_134_0.unlockedStages[2] = var_134_1[1] and var_134_1[1][2] == true
	var_134_0.unlockedStages[3] = var_134_1[2] and var_134_1[2][2] == true
	var_134_0.unlockedStages[4] = var_134_1[3] and var_134_1[3][2] == true or false
	var_134_0.unlockedStages[5] = var_134_1[4] and var_134_1[4][2] == true
	var_134_0.unlockedStages[6] = var_134_1[5] and var_134_1[5][2] == true

	for iter_134_0 = 1, var_134_0.maxStages or 6 do
		if _G.isDemoContentLocked and _G.isDemoContentLocked(iter_134_0, 1) then
			var_134_0.unlockedStages[iter_134_0] = false

			if var_134_0.unlockAnims then
				var_134_0.unlockAnims[iter_134_0] = nil
			end

			if var_134_0.pendingStageUnlockAnims then
				var_134_0.pendingStageUnlockAnims[iter_134_0] = nil
			end

			if var_134_0.newStages then
				var_134_0.newStages[iter_134_0] = nil
			end
		end
	end
end

function var_0_106(arg_135_0)
	local var_135_0 = var_0_4.stageSelect

	if not var_135_0 then
		return true
	end

	if _G.isDemoContentLocked and _G.isDemoContentLocked(arg_135_0, 1) then
		return false
	end

	var_0_135()

	if arg_135_0 == 1 then
		return true
	end

	return var_135_0.unlockedStages[arg_135_0] == true
end

local function var_0_136(arg_136_0, arg_136_1)
	local var_136_0 = var_0_4.stageSelect

	if not var_136_0 then
		return true
	end

	if _G.isDemoContentLocked and _G.isDemoContentLocked(arg_136_0, arg_136_1) then
		return false
	end

	if arg_136_1 == 1 then
		return true
	end

	if var_136_0.unlockedDifficulties == nil then
		var_136_0.unlockedDifficulties = {
			{
				true,
				false,
				false
			},
			{
				true,
				false,
				false
			},
			{
				true,
				false,
				false
			}
		}
	end

	local var_136_1 = arg_136_0 or 1

	if not var_136_0.unlockedDifficulties[var_136_1] then
		var_136_0.unlockedDifficulties[var_136_1] = {
			true,
			false,
			false
		}
	end

	local var_136_2 = var_136_0.clearedDifficulties
	local var_136_3 = var_136_2 and var_136_2[var_136_1] or {}

	var_136_0.unlockedDifficulties[var_136_1][1] = true
	var_136_0.unlockedDifficulties[var_136_1][2] = var_136_3[1] == true
	var_136_0.unlockedDifficulties[var_136_1][3] = var_136_3[1] == true and var_136_3[2] == true

	return var_136_0.unlockedDifficulties[var_136_1][arg_136_1] == true
end

local function var_0_137(arg_137_0)
	local var_137_0 = var_0_4.stageSelect

	if not var_137_0 then
		return
	end

	local var_137_1 = math.max(1, math.floor(tonumber(arg_137_0 or 1) or 1))

	var_137_0.unlockedDifficulties = var_137_0.unlockedDifficulties or {
		{
			true,
			false,
			false
		},
		{
			true,
			false,
			false
		},
		{
			true,
			false,
			false
		}
	}

	local var_137_2 = var_137_0.clearedDifficulties and var_137_0.clearedDifficulties[var_137_1] or {}

	var_137_0.unlockedDifficulties[var_137_1] = var_137_0.unlockedDifficulties[var_137_1] or {}
	var_137_0.unlockedDifficulties[var_137_1][1] = true
	var_137_0.unlockedDifficulties[var_137_1][2] = var_137_2[1] == true
	var_137_0.unlockedDifficulties[var_137_1][3] = var_137_2[1] == true and var_137_2[2] == true
end

local function var_0_138(arg_138_0, arg_138_1)
	local var_138_0 = var_0_4.stageSelect

	if not var_138_0 then
		return
	end

	local var_138_1 = math.max(1, math.floor(tonumber(arg_138_0 or 1) or 1))
	local var_138_2 = math.max(1, math.floor(tonumber(arg_138_1 or 1) or 1))

	if var_138_2 >= 3 then
		return
	end

	var_138_0.unlockedDifficulties = var_138_0.unlockedDifficulties or {
		{
			true,
			false,
			false
		},
		{
			true,
			false,
			false
		},
		{
			true,
			false,
			false
		}
	}
	var_138_0.unlockedDifficulties[var_138_1] = var_138_0.unlockedDifficulties[var_138_1] or {
		true,
		false,
		false
	}
	var_138_0.unlockedDifficulties[var_138_1][var_138_2 + 1] = true
end

local function var_0_139()
	local var_139_0 = var_0_4.stageSelect

	if not var_139_0 then
		return nil
	end

	var_139_0.clearedDifficulties = var_139_0.clearedDifficulties or {}

	for iter_139_0 = 1, 3 do
		var_139_0.clearedDifficulties[iter_139_0] = var_139_0.clearedDifficulties[iter_139_0] or {}
	end

	return var_139_0.clearedDifficulties
end

function var_0_4.markDifficultyCleared(arg_140_0, arg_140_1)
	local var_140_0 = var_0_139()

	if not var_140_0 then
		return false
	end

	local var_140_1 = math.max(1, math.floor(tonumber(arg_140_0 or 1) or 1))
	local var_140_2 = math.max(1, math.floor(tonumber(arg_140_1 or 1) or 1))

	var_140_0[var_140_1] = var_140_0[var_140_1] or {}

	var_0_138(var_140_1, var_140_2)

	if var_140_0[var_140_1][var_140_2] == true then
		return false
	end

	var_140_0[var_140_1][var_140_2] = true

	local var_140_3 = var_0_4.stageSelect

	if var_140_3 then
		var_140_3.pendingClearMedalReveals = var_140_3.pendingClearMedalReveals or {}
		var_140_3.pendingClearMedalReveals[var_140_1] = var_140_3.pendingClearMedalReveals[var_140_1] or {}
		var_140_3.pendingClearMedalReveals[var_140_1][var_140_2] = true

		if var_140_2 < 3 and (not _G.isDemoContentLocked or not _G.isDemoContentLocked(var_140_1, var_140_2 + 1)) then
			var_140_3.pendingDifficultyUnlockAnims = var_140_3.pendingDifficultyUnlockAnims or {}
			var_140_3.pendingDifficultyUnlockAnims[var_140_1] = var_140_3.pendingDifficultyUnlockAnims[var_140_1] or {}
			var_140_3.pendingDifficultyUnlockAnims[var_140_1][var_140_2 + 1] = true
		end

		var_0_135()
	end

	return true
end

function var_0_4.toggleDifficultyCleared(arg_141_0, arg_141_1)
	local var_141_0 = var_0_139()

	if not var_141_0 then
		return false
	end

	local var_141_1 = math.max(1, math.floor(tonumber(arg_141_0 or 1) or 1))
	local var_141_2 = math.max(1, math.floor(tonumber(arg_141_1 or 1) or 1))

	var_141_0[var_141_1] = var_141_0[var_141_1] or {}
	var_141_0[var_141_1][var_141_2] = var_141_0[var_141_1][var_141_2] ~= true

	var_0_137(var_141_1)

	if var_141_0[var_141_1][var_141_2] == true and var_0_4.stageSelect then
		var_0_4.stageSelect.pendingClearMedalReveals = var_0_4.stageSelect.pendingClearMedalReveals or {}
		var_0_4.stageSelect.pendingClearMedalReveals[var_141_1] = var_0_4.stageSelect.pendingClearMedalReveals[var_141_1] or {}
		var_0_4.stageSelect.pendingClearMedalReveals[var_141_1][var_141_2] = true

		if var_141_2 < 3 and (not _G.isDemoContentLocked or not _G.isDemoContentLocked(var_141_1, var_141_2 + 1)) then
			var_0_4.stageSelect.pendingDifficultyUnlockAnims = var_0_4.stageSelect.pendingDifficultyUnlockAnims or {}
			var_0_4.stageSelect.pendingDifficultyUnlockAnims[var_141_1] = var_0_4.stageSelect.pendingDifficultyUnlockAnims[var_141_1] or {}
			var_0_4.stageSelect.pendingDifficultyUnlockAnims[var_141_1][var_141_2 + 1] = true
		end
	end

	var_0_135()

	return var_141_0[var_141_1][var_141_2] == true
end

function var_0_4.isDifficultyCleared(arg_142_0, arg_142_1)
	local var_142_0 = var_0_139()
	local var_142_1 = math.max(1, math.floor(tonumber(arg_142_0 or 1) or 1))
	local var_142_2 = math.max(1, math.floor(tonumber(arg_142_1 or 1) or 1))

	return var_142_0 and var_142_0[var_142_1] and var_142_0[var_142_1][var_142_2] == true
end

function var_0_4.isStageCleared(arg_143_0)
	local var_143_0 = var_0_139()
	local var_143_1 = math.max(1, math.floor(tonumber(arg_143_0 or 1) or 1))

	if not var_143_0 or not var_143_0[var_143_1] then
		return false
	end

	for iter_143_0 = 1, 3 do
		if var_143_0[var_143_1][iter_143_0] == true then
			return true
		end
	end

	return false
end

local function var_0_140(arg_144_0, arg_144_1)
	return var_0_4.isDifficultyCleared and var_0_4.isDifficultyCleared(arg_144_0, arg_144_1)
end

local function var_0_141(arg_145_0)
	if arg_145_0 == 2 then
		return var_0_54 or var_0_53
	end

	if arg_145_0 == 3 then
		return var_0_55 or var_0_53
	end

	return var_0_53
end

local function var_0_142(arg_146_0, arg_146_1)
	local var_146_0 = var_0_4.stageSelect

	if not var_146_0 then
		return nil
	end

	var_146_0.clearMedalRevealAnims = var_146_0.clearMedalRevealAnims or {}
	var_146_0.pendingClearMedalReveals = var_146_0.pendingClearMedalReveals or {}
	var_146_0.clearMedalRevealAnims[arg_146_0] = var_146_0.clearMedalRevealAnims[arg_146_0] or {}

	if var_146_0.pendingClearMedalReveals[arg_146_0] and var_146_0.pendingClearMedalReveals[arg_146_0][arg_146_1] then
		var_146_0.pendingClearMedalReveals[arg_146_0][arg_146_1] = nil
		var_146_0.clearMedalRevealAnims[arg_146_0][arg_146_1] = {
			dur = 1.22,
			t0 = (love.timer and love.timer.getTime and love.timer.getTime() or 0) + 0.28
		}
	end

	local var_146_1 = var_146_0.clearMedalRevealAnims[arg_146_0] and var_146_0.clearMedalRevealAnims[arg_146_0][arg_146_1]

	if not var_146_1 then
		return nil
	end

	local var_146_2 = love.timer and love.timer.getTime and love.timer.getTime() or 0
	local var_146_3 = var_146_2 - (var_146_1.t0 or var_146_2)
	local var_146_4 = var_146_1.dur or 0.82

	if var_146_3 < 0 then
		var_146_1.t = 0
		var_146_1.p = 0

		return var_146_1
	end

	if var_146_4 <= var_146_3 then
		var_146_0.clearMedalRevealAnims[arg_146_0][arg_146_1] = nil

		return nil
	end

	var_146_1.t = var_146_3
	var_146_1.p = math.max(0, math.min(1, var_146_3 / math.max(0.001, var_146_4)))

	return var_146_1
end

local function var_0_143(arg_147_0, arg_147_1)
	local var_147_0 = var_0_4.stageSelect

	return var_147_0 and var_147_0.pendingClearMedalReveals and var_147_0.pendingClearMedalReveals[arg_147_0] and var_147_0.pendingClearMedalReveals[arg_147_0][arg_147_1] == true
end

local function var_0_144(arg_148_0, arg_148_1)
	local var_148_0 = var_0_4.stageSelect

	return var_148_0 and var_148_0.pendingDifficultyUnlockAnims and var_148_0.pendingDifficultyUnlockAnims[arg_148_0] and var_148_0.pendingDifficultyUnlockAnims[arg_148_0][arg_148_1] == true
end

local function var_0_145(arg_149_0, arg_149_1)
	local var_149_0 = var_0_4.stageSelect

	if not var_149_0 then
		return nil
	end

	var_149_0.difficultyUnlockAnims = var_149_0.difficultyUnlockAnims or {}
	var_149_0.pendingDifficultyUnlockAnims = var_149_0.pendingDifficultyUnlockAnims or {}
	var_149_0.difficultyUnlockAnims[arg_149_0] = var_149_0.difficultyUnlockAnims[arg_149_0] or {}

	if var_149_0.pendingDifficultyUnlockAnims[arg_149_0] and var_149_0.pendingDifficultyUnlockAnims[arg_149_0][arg_149_1] then
		var_149_0.pendingDifficultyUnlockAnims[arg_149_0][arg_149_1] = nil
		var_149_0.difficultyUnlockAnims[arg_149_0][arg_149_1] = {
			dur = 0.92,
			t0 = (love.timer and love.timer.getTime and love.timer.getTime() or 0) + 0.1
		}
	end

	local var_149_1 = var_149_0.difficultyUnlockAnims[arg_149_0] and var_149_0.difficultyUnlockAnims[arg_149_0][arg_149_1]

	if not var_149_1 then
		return nil
	end

	local var_149_2 = love.timer and love.timer.getTime and love.timer.getTime() or 0
	local var_149_3 = var_149_2 - (var_149_1.t0 or var_149_2)
	local var_149_4 = var_149_1.dur or 0.68

	if var_149_3 < 0 then
		var_149_1.t = 0
		var_149_1.p = 0

		return var_149_1
	end

	if var_149_4 <= var_149_3 then
		var_149_0.difficultyUnlockAnims[arg_149_0][arg_149_1] = nil

		return nil
	end

	var_149_1.t = var_149_3
	var_149_1.p = math.max(0, math.min(1, var_149_3 / math.max(0.001, var_149_4)))

	return var_149_1
end

local var_0_146

local function var_0_147()
	if not var_0_146 then
		local var_150_0 = {
			{
				-2,
				6,
				0,
				0,
				1,
				1,
				1,
				0
			},
			{
				2,
				6,
				0,
				0,
				1,
				1,
				1,
				0
			},
			{
				-4.1,
				14,
				0,
				0,
				1,
				1,
				1,
				0.7
			},
			{
				4.1,
				14,
				0,
				0,
				1,
				1,
				1,
				0.7
			},
			{
				-7.1,
				25,
				0,
				0,
				1,
				1,
				1,
				0.2
			},
			{
				7.1,
				25,
				0,
				0,
				1,
				1,
				1,
				0.2
			},
			{
				-10,
				36,
				0,
				0,
				1,
				1,
				1,
				0
			},
			{
				10,
				36,
				0,
				0,
				1,
				1,
				1,
				0
			}
		}

		var_0_146 = love.graphics.newMesh(var_150_0, "strip", "static")
	end

	return var_0_146
end

local function var_0_148(arg_151_0, arg_151_1, arg_151_2, arg_151_3, arg_151_4, arg_151_5)
	if not difficultyLockAnimImg or not difficultyLockAnimQuads or not arg_151_5 then
		return
	end

	local var_151_0 = arg_151_5.p or 0
	local var_151_1 = math.max(1, math.min(4, math.floor(var_151_0 * 4) + 1))
	local var_151_2 = difficultyLockAnimQuads[var_151_1]

	if not var_151_2 then
		return
	end

	local var_151_3 = 1 - (1 - var_151_0) * (1 - var_151_0)
	local var_151_4 = arg_151_1 - math.floor(12 * var_151_3 + 0.5)
	local var_151_5 = var_151_0 > 0.64 and math.max(0, 1 - (var_151_0 - 0.64) / 0.36) or 1
	local var_151_6 = var_151_0 < 0.15 and 1 or math.max(0, 1 - (var_151_0 - 0.15) / 0.5)
	local var_151_7 = (arg_151_4 or 1) * var_151_5
	local var_151_8 = math.min(1, var_151_0 / 0.95)
	local var_151_9 = (arg_151_4 or 1) * math.max(0, 1 - var_151_8 * var_151_8) * 1.25

	if var_151_9 > 0.01 then
		local var_151_10 = (math.abs(arg_151_2) + math.abs(arg_151_3)) * 0.5
		local var_151_11 = var_0_147()

		if var_151_11 then
			local var_151_12, var_151_13 = love.graphics.getBlendMode()

			love.graphics.setBlendMode("add", "alphamultiply")
			love.graphics.setColor(1, 1, 1, var_151_9 * 0.75)

			local var_151_14 = 7
			local var_151_15 = var_151_8 * 1.2

			for iter_151_0 = 1, var_151_14 do
				local var_151_16 = var_151_15 + (iter_151_0 - 1) * (2 * math.pi / var_151_14)

				love.graphics.draw(var_151_11, arg_151_0, var_151_4, var_151_16, var_151_10, var_151_10)
			end

			love.graphics.setBlendMode(var_151_12, var_151_13)
		end
	end

	love.graphics.setColor(1, 1, 1, var_151_7)

	local var_151_17 = math.sin(math.min(1, var_151_0 / 0.26) * math.pi)
	local var_151_18 = math.sin(var_151_0 * math.pi * 10) * math.max(0, 1 - var_151_0 * 1.8)
	local var_151_19 = 2.2 * (1 + 0.18 * var_151_17 + 0.035 * var_151_18)
	local var_151_20 = math.floor(2 * var_151_17 + 0.5)

	love.graphics.draw(difficultyLockAnimImg, var_151_2, arg_151_0, var_151_4 + var_151_20, 0, arg_151_2 * var_151_19, arg_151_3 * var_151_19, 8, 8)

	if var_0_60 and var_151_6 > 0.01 then
		var_0_60:send("mixFactor", 1)
		love.graphics.setShader(var_0_60)
		love.graphics.setBlendMode("add", "alphamultiply")
		love.graphics.setColor(1, 1, 1, (arg_151_4 or 1) * var_151_6)
		love.graphics.draw(difficultyLockAnimImg, var_151_2, arg_151_0, var_151_4 + var_151_20, 0, arg_151_2 * var_151_19, arg_151_3 * var_151_19, 8, 8)
		love.graphics.setBlendMode("alpha")
		love.graphics.setShader()
	end
end

local function var_0_149(arg_152_0, arg_152_1, arg_152_2, arg_152_3, arg_152_4)
	local var_152_0 = var_0_141(arg_152_0)

	if not var_152_0 then
		return
	end

	local var_152_1, var_152_2 = var_152_0:getDimensions()

	arg_152_4 = arg_152_4 or {}

	local var_152_3 = 1.8 * (arg_152_4.scaleMul or 1)
	local var_152_4 = (arg_152_3 or 1) * (arg_152_4.alphaMul or 1)

	if arg_152_4.whiteMix and arg_152_4.whiteMix > 0 and var_0_60 then
		var_0_60:send("mixFactor", math.max(0, math.min(1, arg_152_4.whiteMix)))
		love.graphics.setShader(var_0_60)
	end

	love.graphics.setColor(1, 1, 1, var_152_4)
	love.graphics.draw(var_152_0, arg_152_1, arg_152_2, 0, var_152_3, var_152_3, var_152_1 * 0.5, var_152_2 * 0.5)

	if arg_152_4.whiteMix and arg_152_4.whiteMix > 0 and var_0_60 then
		love.graphics.setShader()
	end

	if arg_152_4.flashAlpha and arg_152_4.flashAlpha > 0 and var_0_60 then
		local var_152_5, var_152_6 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")
		var_0_60:send("mixFactor", 1)
		love.graphics.setShader(var_0_60)
		love.graphics.setColor(1, 1, 1, arg_152_4.flashAlpha * (arg_152_3 or 1))
		love.graphics.draw(var_152_0, arg_152_1, arg_152_2, 0, var_152_3, var_152_3, var_152_1 * 0.5, var_152_2 * 0.5)
		love.graphics.setShader()
		love.graphics.setBlendMode(var_152_5, var_152_6)
	end
end

local function var_0_150(arg_153_0, arg_153_1, arg_153_2, arg_153_3, arg_153_4, arg_153_5, arg_153_6, arg_153_7, arg_153_8, arg_153_9)
	if not var_0_141(arg_153_0) then
		return
	end

	arg_153_9 = arg_153_9 or {}

	love.graphics.push()
	love.graphics.translate(arg_153_1, arg_153_2)
	love.graphics.rotate(arg_153_3 or 0)
	love.graphics.scale(arg_153_4 or 1, arg_153_5 or arg_153_4 or 1)
	var_0_149(arg_153_0, arg_153_6 + (arg_153_9.offsetX or 0), arg_153_7 + (arg_153_9.offsetY or 0), arg_153_8, arg_153_9)
	love.graphics.pop()
end

function var_0_4.toggleDebugUnlockPanel()
	if var_0_4.stageSelect and var_0_4.stageSelect.active then
		var_0_4.stageSelect.showDebugUnlockPanel = not var_0_4.stageSelect.showDebugUnlockPanel
	end
end

function var_0_4.applyDevUpgradePreset(arg_155_0, arg_155_1)
	local var_155_0 = var_0_4.stageSelect

	if not var_155_0 then
		return nil
	end

	arg_155_0 = math.max(1, math.min(6, math.floor(tonumber(arg_155_0) or 1)))

	local var_155_1 = arg_155_1 == "full"

	var_155_0.clearedDifficulties = {}
	var_155_0.unlockedStages = var_155_0.unlockedStages or {}
	var_155_0.unlockedDifficulties = var_155_0.unlockedDifficulties or {}

	for iter_155_0 = 1, 6 do
		var_155_0.unlockedStages[iter_155_0] = iter_155_0 <= arg_155_0

		if iter_155_0 < arg_155_0 then
			var_155_0.clearedDifficulties[iter_155_0] = {
				[1] = true,
				[2] = true,
				[3] = var_155_1 or nil
			}
			var_155_0.unlockedDifficulties[iter_155_0] = {
				true,
				true,
				true
			}
		elseif iter_155_0 == arg_155_0 then
			var_155_0.unlockedDifficulties[iter_155_0] = {
				true,
				true,
				false
			}
		else
			var_155_0.unlockedDifficulties[iter_155_0] = {
				true,
				false,
				false
			}
		end
	end

	local var_155_2 = require("src.ui.upgrade").devPreset(arg_155_0, arg_155_1)

	if not var_155_1 then
		var_0_4.setOriginiteAmount(var_155_2.left)
	end

	var_155_0.debugPresetNote = string.format("S%d %s: %d nodes, %d / %s", arg_155_0, var_155_1 and "full" or "tight", var_155_2.bought, var_155_2.spent, var_155_1 and "-" or tostring(var_155_2.budget))

	local var_155_3 = rawget(_G, "saveCurrentProgressNow")

	if var_155_3 then
		pcall(var_155_3, {
			captureRun = false
		})
	end

	return var_155_2
end

local function var_0_151(arg_156_0)
	local var_156_0 = var_0_4.stageSelect

	if not var_156_0 or not var_156_0.active then
		return
	end

	if not arg_156_0 or not arg_156_0.virtual then
		return
	end

	love.graphics.setStencilTest()
	love.graphics.setShader()

	local var_156_1 = arg_156_0.virtual.W
	local var_156_2 = arg_156_0.virtual.H
	local var_156_3 = var_156_0.selectedStage
	local var_156_4 = var_0_86(1 - (var_0_4._menuFadeAlpha or 0), 0, 1)

	if var_156_4 > 0 then
		love.graphics.setColor(0, 0, 0, 0.65 * var_156_4)
		love.graphics.rectangle("fill", 0, 0, var_156_1, var_156_2)
	end

	local var_156_5 = math.floor((var_156_0.y or 0) + 0.5)

	if var_0_40 and var_156_0.back then
		local var_156_6 = var_0_86(var_156_0.back.alpha or 0, 0, 1)

		if var_156_6 > 0.001 then
			local var_156_7 = var_156_0.back._drawScale or var_156_0.back.scale or 0.9
			local var_156_8, var_156_9 = var_0_40:getDimensions()
			local var_156_10 = 60
			local var_156_11 = 60
			local var_156_12 = var_156_8 * var_156_7
			local var_156_13 = var_156_9 * var_156_7

			var_156_0.back.rect = {
				x = var_156_10 - var_156_12 / 2,
				y = var_156_11 - var_156_13 / 2,
				w = var_156_12,
				h = var_156_13
			}

			love.graphics.setColor(1, 1, 1, var_156_6)
			love.graphics.draw(var_0_40, var_156_10, var_156_11, 0, var_156_7, var_156_7, var_156_8 / 2, var_156_9 / 2)
		end
	end

	require("src.ui.ranking").drawMenuCrown(var_156_0.selectedStage, not var_0_4.isEndlessWindow())

	if var_0_34 then
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(var_0_34, 0, var_156_5)
	end

	if var_0_41 and var_0_42 and var_0_34 then
		local var_156_14 = arg_156_0 and arg_156_0.stageSelectOverlay and arg_156_0.stageSelectOverlay.stageCards or nil

		if var_156_14 == nil or var_156_14.enabled ~= false then
			local var_156_15 = var_0_34:getWidth()
			local var_156_16 = var_0_34:getHeight()
			local var_156_17 = arg_156_0 and arg_156_0.virtual and arg_156_0.virtual.H or 720
			local var_156_18 = var_0_86(((var_156_0.y or 0) + var_156_17) / math.max(1, var_156_17), 0, 1)

			if var_156_18 > 0.001 then
				local var_156_19 = arg_156_0 and arg_156_0.scale or 1
				local var_156_20 = math.floor((var_156_14 and var_156_14.gapPx or 18) * var_156_19 + 0.5)
				local var_156_21 = math.floor((var_156_14 and var_156_14.offsetX or 0) * var_156_19 + 0.5)
				local var_156_22 = math.floor((var_156_14 and var_156_14.offsetY or 0) * var_156_19 + 0.5)
				local var_156_23 = var_0_41:getWidth()
				local var_156_24 = var_0_41:getHeight()
				local var_156_25 = 3
				local var_156_26 = math.floor(math.min(64 * var_156_19, var_156_15 * 0.12) + 0.5)
				local var_156_27 = math.floor(math.min(220 * var_156_19, var_156_16 * 0.4) + 0.5)
				local var_156_28 = math.floor(math.min(70 * var_156_19, var_156_16 * 0.14) + 0.5)
				local var_156_29 = var_156_26
				local var_156_30 = var_156_5 + var_156_27
				local var_156_31 = math.max(1, var_156_15 - var_156_26 * 2)
				local var_156_32 = math.max(1, var_156_16 - var_156_27 - var_156_28)
				local var_156_33 = 1
				local var_156_34 = var_156_25 * var_156_23 * var_156_33 + (var_156_25 - 1) * var_156_20
				local var_156_35 = math.floor(var_156_29 + (var_156_31 - var_156_34) * 0.5 + var_156_21 + 0.5)
				local var_156_36 = math.floor(var_156_30 + (var_156_32 - var_156_24 * var_156_33) * 0.5 + var_156_22 + 0.5)
				local var_156_37 = var_156_18
				local var_156_38 = var_0_114(arg_156_0, var_156_0, {
					cardW = var_156_23,
					cardH = var_156_24,
					cols = var_156_25,
					gap = var_156_20,
					scale = var_156_33
				})

				love.graphics.stencil(function()
					love.graphics.rectangle("fill", 0, var_156_5, var_156_15, var_156_16)
				end, "replace", 1)
				love.graphics.setStencilTest("greater", 0)

				for iter_156_0, iter_156_1 in ipairs(var_156_38) do
					local var_156_39 = iter_156_1.page or var_0_107(var_156_0)
					local var_156_40 = iter_156_1.scale or 1
					local var_156_41 = var_156_37 * (iter_156_1.alpha or 1)

					love.graphics.setColor(1, 1, 1, var_156_41)

					for iter_156_2 = 0, var_156_25 - 1 do
						local var_156_42 = iter_156_2 + 1
						local var_156_43 = (var_156_39 - 1) * 3 + var_156_42
						local var_156_44 = var_156_35 + iter_156_2 * (var_156_23 * var_156_33 + var_156_20) + (iter_156_1.x or 0)
						local var_156_45 = iter_156_2 == 0 and var_0_41 or var_0_42
						local var_156_46 = var_156_0 and var_156_0.hoverProg and var_156_0.hoverProg[var_156_42] or 0
						local var_156_47 = var_156_0 and var_156_0.pressedProg and var_156_0.pressedProg[var_156_42] or 0
						local var_156_48 = (1 + 0.08 * var_156_46) * (1 - 0.1 * var_156_47)
						local var_156_49 = var_156_33 * var_156_48
						local var_156_50 = 0

						if var_156_0 and var_156_0.shakeFeedbacks and var_156_0.shakeFeedbacks[var_156_42] and var_156_0.shakeFeedbacks[var_156_42] > 0 then
							local var_156_51 = 0.28 - var_156_0.shakeFeedbacks[var_156_42]
							local var_156_52 = 0.28
							local var_156_53 = 2.5
							local var_156_54 = 58
							local var_156_55 = math.min(1, var_156_51 / var_156_52)

							var_156_50 = math.sin(var_156_51 * var_156_54) * var_156_53 * (1 - var_156_55)
						end

						local var_156_56 = (not _G.isDemoContentLocked or not _G.isDemoContentLocked(var_156_43, 1)) and var_156_0 and var_156_0.unlockAnims and var_156_0.unlockAnims[var_156_43]
						local var_156_57 = 1
						local var_156_58 = 1
						local var_156_59 = 0
						local var_156_60 = 0
						local var_156_61 = 0
						local var_156_62 = 0
						local var_156_63 = 0
						local var_156_64 = 0.45

						if var_156_56 and var_156_56.active then
							local var_156_65 = var_156_56.t
							local var_156_66 = 0.35
							local var_156_67 = 0.1
							local var_156_68 = 0.22

							if var_156_65 < var_156_66 then
								local var_156_69 = var_156_65 / var_156_66
								local var_156_70 = var_156_68 * math.sin(var_156_69 * math.pi * 0.5)

								var_156_57 = 1 + var_156_70
								var_156_58 = 1 + var_156_70
							elseif var_156_65 < var_156_64 then
								local var_156_71 = (var_156_65 - var_156_66) / var_156_67
								local var_156_72 = var_156_68 * (1 - var_156_71 * var_156_71)

								var_156_57 = 1 + var_156_72
								var_156_58 = 1 + var_156_72
							else
								local var_156_73 = var_156_65 - var_156_64

								if var_156_73 / 0.38 < 1 then
									local var_156_74 = 0.16 * math.exp(-6.5 * var_156_73) * math.sin(var_156_73 * math.pi * 2.2)

									var_156_57 = 1 + var_156_74
									var_156_58 = 1 - var_156_74
									var_156_62 = var_156_24 * var_156_49 * (1 - var_156_58) * 0.5
									var_156_63 = -12 * math.exp(-6 * var_156_73) * math.sin(var_156_73 * math.pi * 2.2)

									if var_156_63 > 0 then
										var_156_63 = 0
									end
								end

								local var_156_75 = 0.35

								if var_156_73 < var_156_75 then
									local var_156_76 = (1 - var_156_73 / var_156_75)^2
									local var_156_77 = 65

									var_156_59 = math.sin(var_156_73 * var_156_77) * 0.08 * var_156_76
									var_156_60 = math.cos(var_156_73 * var_156_77 * 1.2) * 14 * var_156_76
									var_156_61 = math.abs(math.sin(var_156_73 * var_156_77 * 0.8)) * 8 * var_156_76
								end
							end
						end

						local var_156_78 = var_156_49 * var_156_57 * var_156_40
						local var_156_79 = var_156_49 * var_156_58 * var_156_40
						local var_156_80 = var_156_59
						local var_156_81 = var_156_44 + var_156_23 * var_156_33 * 0.5 + var_156_50 + var_156_60
						local var_156_82 = var_156_36 + (iter_156_1.y or 0) + var_156_24 * var_156_33 * 0.5 + var_156_61 + var_156_62 + var_156_63
						local var_156_83 = false
						local var_156_84 = 0

						if var_156_56 and var_156_56.active then
							local var_156_85 = var_156_56.t
							local var_156_86 = 0.35
							local var_156_87 = var_156_86 + 0.1
							local var_156_88 = 0.48

							if var_156_85 < var_156_87 then
								var_156_83 = true
								var_156_84 = math.min(1, var_156_85 / 0.25)
							elseif var_156_85 < var_156_87 + var_156_88 then
								var_156_83 = true
								var_156_84 = 1 - (var_156_85 - var_156_87) / var_156_88
							end
						end

						local var_156_89 = var_0_109(var_156_43)

						if var_156_89 then
							local var_156_90 = var_156_89:getWidth()
							local var_156_91 = var_156_89:getHeight()
							local var_156_92 = false

							if var_156_83 and var_0_60 then
								var_0_60:send("mixFactor", var_156_84)
								love.graphics.setShader(var_0_60)

								var_156_92 = true
							elseif not var_0_106(var_156_43) and (not var_156_56 or not var_156_56.active) and var_0_62 then
								love.graphics.setShader(var_0_62)
								var_0_62:send("time", love.timer.getTime() % 10000)
								var_0_62:send("tintColor", {
									0.38,
									0.22,
									0.55,
									1
								})

								var_156_92 = true
							end

							love.graphics.setColor(1, 1, 1, var_156_41)
							love.graphics.draw(var_156_89, var_156_81, var_156_82, var_156_80, var_156_78, var_156_79, var_156_90 * 0.5, var_156_91 * 0.5)

							if var_156_92 then
								love.graphics.setShader()
							end
						end

						love.graphics.setColor(1, 1, 1, var_156_41)
						love.graphics.draw(var_156_45, var_156_81, var_156_82, var_156_80, var_156_78, var_156_79, var_156_23 * 0.5, var_156_24 * 0.5)

						if var_0_4.isEndlessWindow() then
							var_0_4._drawEndlessStageBest(var_156_43, var_156_81, var_156_82, var_156_80, var_156_78, var_156_79, var_156_23, var_156_24, var_156_41)
						elseif var_0_4.isStageCleared and var_0_4.isStageCleared(var_156_43) then
							local var_156_93 = -var_156_23 * 0.5 + 21
							local var_156_94 = -var_156_24 * 0.5 + 24
							local var_156_95 = 25

							for iter_156_3 = 1, 3 do
								if var_0_140(var_156_43, iter_156_3) then
									local var_156_96 = var_156_41 >= 0.98 and var_156_0.phase ~= "leave" and var_156_0.diffActive ~= true
									local var_156_97 = var_0_143(var_156_43, iter_156_3)
									local var_156_98

									if not var_156_97 or var_156_96 then
										var_156_98 = var_0_142(var_156_43, iter_156_3)
									end

									if not var_156_97 or not not var_156_96 then
										local var_156_99

										if var_156_98 then
											local var_156_100 = var_156_98.p or 0
											local var_156_101 = 1 - (1 - math.min(1, var_156_100 / 0.62))^3
											local var_156_102 = math.max(0, math.min(1, (var_156_100 - 0.55) / 0.22))
											local var_156_103 = math.max(0, math.min(1, (var_156_100 - 0.66) / 0.34))
											local var_156_104 = -7 * math.exp(-6 * var_156_103) * math.sin(var_156_103 * math.pi * 3.2)
											local var_156_105 = 0.13 * math.exp(-5 * var_156_102) * math.sin(var_156_102 * math.pi)
											local var_156_106 = math.max(0, 1 - math.abs(var_156_100 - 0.58) / 0.18)
											local var_156_107 = math.max(0, 1 - var_156_100 / 0.38)

											var_156_99 = {
												offsetY = -12 * (1 - var_156_101) + var_156_104,
												scaleMul = 1 + 0.26 * math.sin(math.min(1, var_156_100 / 0.62) * math.pi) - var_156_105,
												alphaMul = math.min(1, var_156_100 * 5),
												whiteMix = math.max(var_156_106 * 0.96, var_156_107 * 0.5),
												flashAlpha = var_156_106 * 0.78
											}
										end

										var_0_150(iter_156_3, var_156_81, var_156_82, var_156_80, var_156_78, var_156_79, var_156_93 + (iter_156_3 - 1) * var_156_95, var_156_94, var_156_41, var_156_99)
									end
								end
							end
						end

						if var_0_7 then
							local var_156_108 = love.graphics.getFont()

							love.graphics.setFont(var_0_7)

							local var_156_109 = var_0_110(arg_156_0, var_156_43)

							if not var_156_109 or var_156_109.enabled ~= false then
								local var_156_110 = var_0_111(arg_156_0, var_156_43)
								local var_156_111 = tonumber(var_156_109 and var_156_109.scale or 1.15) or 1.15
								local var_156_112 = var_156_111 * var_156_48 * var_156_57
								local var_156_113 = var_156_111 * var_156_48 * var_156_58
								local var_156_114 = arg_156_0 and arg_156_0.scale or 1
								local var_156_115 = (tonumber(var_156_109 and var_156_109.offsetX or 0) or 0) * var_156_114
								local var_156_116 = (tonumber(var_156_109 and var_156_109.offsetY or 0) or 0) * var_156_114
								local var_156_117 = tonumber(var_156_109 and var_156_109.yPx or 194) or 194
								local var_156_118 = var_0_7:getWidth(var_156_110)
								local var_156_119 = var_156_117 * var_156_33 + var_156_116 - var_156_24 * var_156_33 * 0.5
								local var_156_120 = var_156_115 * var_156_48 * var_156_57
								local var_156_121 = var_156_119 * var_156_48 * var_156_58
								local var_156_122 = var_156_120 * math.cos(var_156_80) - var_156_121 * math.sin(var_156_80)
								local var_156_123 = var_156_120 * math.sin(var_156_80) + var_156_121 * math.cos(var_156_80)
								local var_156_124 = var_156_81 + var_156_122
								local var_156_125 = var_156_82 + var_156_123

								love.graphics.setColor(1, 1, 1, var_156_41)

								local var_156_126 = require("src.ui.widgets").text_fit
								local var_156_127 = (var_0_41 and var_0_41:getWidth() or 91) - 12
								local var_156_128 = math.max(16, var_156_127 * var_156_33 - 10)
								local var_156_129 = var_156_126.fit(var_156_110, var_156_128, var_0_7, {
									maxH = 20,
									maxLines = 2,
									scale = var_156_111,
									steps = {
										1
									}
								})
								local var_156_130 = var_0_7:getHeight() * var_156_111 * 0.5

								love.graphics.push()
								love.graphics.translate(math.floor(var_156_124 + 0.5), math.floor(var_156_125 + 0.5))
								love.graphics.rotate(var_156_80)
								love.graphics.scale(var_156_48 * var_156_57, var_156_48 * var_156_58)
								var_156_126.draw(var_156_129, -math.floor(var_156_128 * 0.5 + 0.5), math.floor(var_156_130 - 11 + 0.5), var_156_128, 22, {
									lineGap = 2,
									align = "center",
									key = "stage_title:" .. var_156_110
								})
								love.graphics.pop()
							end

							love.graphics.setFont(var_156_108)
							love.graphics.setColor(1, 1, 1, var_156_41)
						end
					end
				end

				love.graphics.setStencilTest()
				love.graphics.setColor(1, 1, 1, 1)

				if var_156_0 and var_156_0.hoveredIndex and var_156_0.stageRects and var_156_0.stageRects[var_156_0.hoveredIndex] then
					local var_156_131 = var_156_0.stageRects[var_156_0.hoveredIndex].stageKey or var_0_108(var_156_0, var_156_0.hoveredIndex)

					if not var_0_106(var_156_131) and var_156_0.stageRects and var_156_0.stageRects[var_156_0.hoveredIndex] then
						local var_156_132 = (var_156_0.hoverProg and var_156_0.hoverProg[var_156_0.hoveredIndex] or 1) * var_156_18

						var_0_134(arg_156_0, var_156_0.stageRects[var_156_0.hoveredIndex], var_156_132, var_156_131)
					end
				end
			end
		end
	end

	if var_0_39 and var_0_38 and not var_156_0.diffActive then
		local var_156_133 = var_0_105(arg_156_0, var_156_0, var_156_5)
		local var_156_134 = var_0_112(arg_156_0, var_156_0, var_156_133)

		if var_156_134 and (var_156_0.pageSlideT or 0) <= 0 then
			var_156_0.pageArrow = var_156_0.pageArrow or {
				scale = 1
			}
			var_156_0.pageArrow.rect = var_156_134

			local var_156_135 = arg_156_0 and arg_156_0.virtual and arg_156_0.virtual.H or 720
			local var_156_136 = var_0_86(((var_156_0.y or 0) + var_156_135) / math.max(1, var_156_135), 0, 1)
			local var_156_137 = var_156_0.pageArrow.scale or 1
			local var_156_138, var_156_139 = var_0_39:getDimensions()

			love.graphics.setColor(1, 1, 1, var_156_136)
			love.graphics.draw(var_0_39, var_156_134.cx, var_156_134.cy, 0, var_156_134.scale * var_156_137 * var_156_134.dir, var_156_134.scale * var_156_137, var_156_138 * 0.5, var_156_139 * 0.5)
			love.graphics.setColor(1, 1, 1, 1)
		end
	end

	local var_156_140 = var_0_105(arg_156_0, var_156_0, var_156_5)

	if var_156_140 and not var_156_0.diffActive then
		local var_156_141 = arg_156_0 and arg_156_0.virtual and arg_156_0.virtual.H or 720
		local var_156_142 = var_0_86(((var_156_0.y or 0) + var_156_141) / math.max(1, var_156_141), 0, 1) * (var_156_0.titleAlpha or 1)

		if var_156_142 > 0.001 then
			local var_156_143 = arg_156_0 and arg_156_0.scale or 1
			local var_156_144 = (var_156_140.cols or 3) * var_156_140.cardW * var_156_140.scale + ((var_156_140.cols or 3) - 1) * var_156_140.gap
			local var_156_145 = var_156_140.x0 + var_156_144 * 0.5
			local var_156_146 = math.max(1, var_0_87())
			local var_156_147 = var_156_140.y0 + var_156_140.cardH * var_156_140.scale + math.floor(12 * var_156_143 + 0.5)
			local var_156_148 = var_0_115(var_156_0)
			local var_156_149 = var_156_146 * 18
			local var_156_150 = var_156_146
			local var_156_151 = math.floor(var_156_145 - var_156_149 * 0.5 + 0.5)
			local var_156_152 = math.floor(var_156_147 - var_156_150 * 0.5 + 0.5)

			love.graphics.setColor(0.34, 0.34, 0.34, var_156_142 * 0.9)
			love.graphics.rectangle("fill", var_156_151, var_156_152, var_156_149, var_156_150)

			local var_156_153 = var_156_146 * 6
			local var_156_154 = var_156_150
			local var_156_155 = var_0_86((var_156_148 - 1) / 1, 0, 1)
			local var_156_156 = var_156_149 - var_156_153
			local var_156_157 = math.floor(var_156_151 + var_156_156 * var_156_155 + 0.5)
			local var_156_158 = math.floor(var_156_147 - var_156_154 * 0.5 + 0.5)

			love.graphics.setColor(0.78, 0.78, 0.78, var_156_142)
			love.graphics.rectangle("fill", var_156_157, var_156_158, var_156_153, var_156_154)
			love.graphics.setColor(1, 1, 1, 1)
		end
	end

	local var_156_159 = arg_156_0 and arg_156_0.stageSelectOverlay and arg_156_0.stageSelectOverlay.title or nil

	if var_0_38 and var_156_159 and var_156_159.enabled ~= false then
		local var_156_160 = arg_156_0 and arg_156_0.virtual and arg_156_0.virtual.H or 720
		local var_156_161 = var_0_86(((var_156_0.y or 0) + var_156_160) / math.max(1, var_156_160), 0, 1) * (var_156_0.titleAlpha or 1)
		local var_156_162 = tonumber(var_156_159.spriteScale or var_156_159.scale or 1) or 1
		local var_156_163 = var_0_34 and var_0_34.getHeight and var_0_34:getHeight() or var_156_2
		local var_156_164 = math.floor((var_156_159.yFrac or 0.18) * var_156_163 + 0.5)
		local var_156_165 = math.floor(var_156_1 * 0.5 + (var_156_159.offsetX or 0) + 0.5)
		local var_156_166 = math.floor(var_156_5 + var_156_164 + (var_156_159.offsetY or 0) + 0.5)
		local var_156_167, var_156_168 = var_0_38:getDimensions()

		love.graphics.setColor(1, 1, 1, var_156_161)
		love.graphics.draw(var_0_38, var_156_165, var_156_166, 0, var_156_162, var_156_162, var_156_167 * 0.5, 0)
		love.graphics.setColor(1, 1, 1, 1)
	end

	if var_0_35 then
		local var_156_169 = 0

		if arg_156_0 and arg_156_0.pauseOverlay and arg_156_0.pauseOverlay.ropeYOffsetPx ~= nil then
			var_156_169 = arg_156_0.pauseOverlay.ropeYOffsetPx
		elseif var_0_5 and var_0_5.pauseOverlay and var_0_5.pauseOverlay.ropeYOffsetPx ~= nil then
			var_156_169 = var_0_5.pauseOverlay.ropeYOffsetPx
		end

		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(var_0_35, 0, var_156_5 + math.floor(var_156_169 + 0.5))
	end

	love.graphics.setColor(1, 1, 1, 1)

	if var_156_2 > var_156_0.diffY then
		local var_156_170 = var_0_86((var_156_2 - var_156_0.diffY) / var_156_2, 0, 1)
		local var_156_171 = arg_156_0 and arg_156_0.menuSettings and arg_156_0.menuSettings.language or "ko"
		local var_156_172 = var_0_36
		local var_156_173 = false
		local var_156_174 = math.floor(tonumber(var_156_3 or 0) or 0)

		if var_0_37[var_156_174] then
			var_156_172 = var_0_37[var_156_174]
			var_156_173 = true
		end

		if var_156_172 then
			local var_156_175, var_156_176 = var_156_172:getDimensions()
			local var_156_177 = 1
			local var_156_178 = arg_156_0.virtual and arg_156_0.virtual.H and arg_156_0.virtual.W or var_0_34 and var_0_34:getWidth() + 100 or 1280

			if arg_156_0 and arg_156_0.virtual and arg_156_0.virtual.W then
				var_156_178 = arg_156_0.virtual.W
			end

			local var_156_179 = math.floor((var_156_178 - var_156_175 * var_156_177) / 2)
			local var_156_180 = arg_156_0 and arg_156_0.stageSelectOverlay and arg_156_0.stageSelectOverlay.difficultyTitle or {}
			local var_156_181 = tonumber(var_156_180.targetY) or 25
			local var_156_182 = var_156_173 and (var_156_0.diffActive or var_0_91.state == "anim" or var_0_91.state == "idle")
			local var_156_183 = var_156_181
			local var_156_184 = var_156_170

			if var_156_182 then
				var_156_183 = math.floor((var_0_91.y or var_156_181) + 0.5)
				var_156_184 = var_0_100(var_0_91) * var_156_170
			end

			if var_156_182 or not var_156_173 then
				love.graphics.setColor(1, 1, 1, var_156_184)
				love.graphics.draw(var_156_172, var_156_179, var_156_183, 0, var_156_177, var_156_177)
			end

			if not var_156_173 then
				local var_156_185 = (arg_156_0 and arg_156_0.stageSelectOverlay or {}).stageNames or {}
				local var_156_186 = var_156_3 or 1
				local var_156_187 = var_0_2.getText("menu_stage_name_" .. tostring(var_156_186), var_156_171)

				if var_156_187 == "menu_stage_name_" .. tostring(var_156_186) then
					var_156_187 = var_156_185[var_156_186] or "STAGE " .. tostring(var_156_186)
				end

				local var_156_188 = var_0_7 or love.graphics.getFont()
				local var_156_189 = love.graphics.getFont()

				love.graphics.setFont(var_156_188)

				local var_156_190 = 1.15
				local var_156_191 = var_156_188:getWidth(var_156_187) * var_156_190
				local var_156_192 = var_156_188:getHeight()
				local var_156_193 = var_156_179 + (var_156_175 * var_156_177 - var_156_191) / 2
				local var_156_194 = var_156_183 + (var_156_176 * var_156_177 - var_156_192 * var_156_190) / 2

				love.graphics.print(var_156_187, math.floor(var_156_193), math.floor(var_156_194), 0, var_156_190, var_156_190)
				love.graphics.setFont(var_156_189)
			end
		end

		local var_156_195 = 0
		local var_156_196 = var_0_117(arg_156_0, var_156_195)

		if var_156_196 then
			local var_156_197 = var_156_196.cardW
			local var_156_198 = var_156_196.cardH
			local var_156_199 = var_156_196.scale
			local var_156_200 = var_156_196.gap
			local var_156_201

			for iter_156_4 = 1, 3 do
				local var_156_202 = var_156_196.x0 + (iter_156_4 - 1) * (var_156_197 * var_156_199 + var_156_200)
				local var_156_203 = var_156_196.y0
				local var_156_204 = var_0_4._diffCard(iter_156_4)

				if var_156_204 then
					local var_156_205 = var_156_0.diffAppearProg and var_156_0.diffAppearProg[iter_156_4] or 0
					local var_156_206 = var_156_0.diffHoverProg and var_156_0.diffHoverProg[iter_156_4] or 0
					local var_156_207 = var_156_0.diffPressedProg and var_156_0.diffPressedProg[iter_156_4] or 0
					local var_156_208 = 0

					if var_156_205 > 0 then
						var_156_208 = 1 - math.exp(-6.5 * var_156_205) * math.cos(2.5 * math.pi * var_156_205)
					end

					local var_156_209 = math.exp(-4 * var_156_205) * 0.4
					local var_156_210 = 15
					local var_156_211 = 1 + var_156_209 * math.sin(var_156_205 * var_156_210)
					local var_156_212 = (1 + 0.08 * var_156_206) * (1 - 0.1 * var_156_207)
					local var_156_213 = var_156_199 * var_156_208 * var_156_212 * (2 - var_156_211)
					local var_156_214 = var_156_199 * var_156_208 * var_156_212 * var_156_211
					local var_156_215 = 0

					if var_156_0 and var_156_0.diffShakeFeedbacks and var_156_0.diffShakeFeedbacks[iter_156_4] and var_156_0.diffShakeFeedbacks[iter_156_4] > 0 then
						local var_156_216 = 0.28 - var_156_0.diffShakeFeedbacks[iter_156_4]
						local var_156_217 = 0.28
						local var_156_218 = 2.5
						local var_156_219 = 58
						local var_156_220 = math.min(1, var_156_216 / var_156_217)

						var_156_215 = math.sin(var_156_216 * var_156_219) * var_156_218 * (1 - var_156_220)
					end

					local var_156_221 = var_156_202 + var_156_197 * var_156_199 * 0.5 + var_156_215
					local var_156_222 = var_156_203 + var_156_198 * var_156_199 * 0.5
					local var_156_223 = var_0_86(var_156_205 * 8, 0, 1)

					if not var_156_0.diffActive then
						var_156_223 = var_0_86(var_156_205 * 100, 0, 1)
					end

					local var_156_224 = var_156_0.selectedStage or 1
					local var_156_225 = var_0_4.isEndlessWindow()
					local var_156_226 = not var_156_225 and _G.isDemoContentLocked and _G.isDemoContentLocked(var_156_224, iter_156_4)
					local var_156_227 = not var_156_225 and (var_156_226 or not var_0_136(var_156_224, iter_156_4))
					local var_156_228 = not var_156_227 and not var_156_225 and var_0_144(var_156_224, iter_156_4)
					local var_156_229 = var_156_0.diffActive == true and (var_156_0.diffAppearProg and var_156_0.diffAppearProg[1] or 0) >= 1 and (var_156_0.diffAppearProg and var_156_0.diffAppearProg[2] or 0) >= 1 and (var_156_0.diffAppearProg and var_156_0.diffAppearProg[3] or 0) >= 1
					local var_156_230 = not var_156_227 and not var_156_225 and var_156_229 and var_0_145(var_156_224, iter_156_4) or nil
					local var_156_231 = var_156_230 and (var_156_230.p or 0) or 0
					local var_156_232 = var_156_227 or var_156_228 or var_156_230 ~= nil

					if var_156_227 and var_156_0.diffHoverIdx == iter_156_4 and var_156_170 * var_156_223 > 0.05 then
						var_156_201 = {
							x = var_156_221 - var_156_197 * math.abs(var_156_213) * 0.5,
							y = var_156_222 - var_156_198 * math.abs(var_156_214) * 0.5,
							w = var_156_197 * math.abs(var_156_213),
							h = var_156_198 * math.abs(var_156_214),
							alpha = var_156_170 * var_156_223,
							fullVersion = var_156_226 == true
						}
					end

					if not var_156_232 then
						love.graphics.setColor(1, 1, 1, var_156_170 * var_156_223)
					else
						local var_156_233 = 0.4 + 0.6 * (var_156_230 and math.max(0, math.min(1, var_156_231)) or 0)

						love.graphics.setColor(var_156_233, var_156_233, var_156_233, var_156_170 * var_156_223)
					end

					love.graphics.draw(var_156_204, var_156_221, var_156_222, 0, var_156_213, var_156_214, var_156_204:getWidth() * 0.5, var_156_198 * 0.5)

					if var_156_225 then
						var_0_4._drawEndlessCardRecord(var_156_224, var_156_202 + var_156_197 * var_156_199 * 0.5, var_156_222, var_156_199, var_156_199, var_156_204:getWidth(), var_156_198, var_156_170 * var_156_223, var_156_0.diffHoverIdx == iter_156_4)
					elseif not var_156_227 and var_0_4.isDifficultyCleared and var_0_4.isDifficultyCleared(var_156_0.selectedStage or 1, iter_156_4) then
						var_0_150(iter_156_4, var_156_221, var_156_222, 0, var_156_213, var_156_214, var_156_197 * 0.5 - 15, -var_156_198 * 0.5 + 24, var_156_170 * var_156_223)
						var_0_4._drawCampaignRecord(var_156_224, iter_156_4, var_156_202 + var_156_197 * var_156_199 * 0.5, var_156_222, var_156_199, var_156_198, var_156_170 * var_156_223)
					end

					if (var_156_227 or var_156_228 and not var_156_230) and difficultyLockImg then
						local var_156_234, var_156_235 = difficultyLockImg:getDimensions()

						love.graphics.setColor(1, 1, 1, var_156_170 * var_156_223)
						love.graphics.draw(difficultyLockImg, var_156_221, var_156_222 + 3 * var_156_214, 0, var_156_213 * 2.2, var_156_214 * 2.2, var_156_234 * 0.5, var_156_235 * 0.5)
					elseif var_156_230 then
						var_0_148(var_156_221, var_156_222 + 3 * var_156_214, var_156_213, var_156_214, var_156_170 * var_156_223, var_156_230)
					end
				end
			end

			if var_156_201 then
				local var_156_236 = arg_156_0 and arg_156_0.menuSettings and arg_156_0.menuSettings.language or "ko"
				local var_156_237 = var_156_201.fullVersion and var_0_133(var_156_236) or var_0_2.getText("menu_difficulty_locked_hint", var_156_236)

				var_0_4._drawLockedCardHint(arg_156_0, var_156_201, var_156_237, var_156_201.alpha)
			end
		end

		local var_156_238 = var_0_4.getRunSave(var_156_0.selectedStage)
		local var_156_239 = tonumber(var_156_0.saveSlotAppearProg or 0) or 0
		local var_156_240 = var_156_238 and (var_156_0.diffActive or var_156_239 > 0.001) and var_0_118(arg_156_0) or nil

		if var_156_240 and var_0_56 then
			var_156_0.saveSlotRect = var_156_0.diffActive and var_156_239 >= 0.35 and var_156_240 or nil

			local var_156_241 = 0

			if var_156_239 > 0 then
				var_156_241 = 1 - math.exp(-6.5 * var_156_239) * math.cos(2.5 * math.pi * var_156_239)
			end

			local var_156_242 = var_0_86(var_156_239 * 8, 0, 1)

			if not var_156_0.diffActive then
				var_156_242 = var_0_86(var_156_239 * 100, 0, 1)
			end

			local var_156_243 = var_156_170 * var_156_242
			local var_156_244 = var_156_0.saveSlotHoverProg or 0
			local var_156_245 = var_156_0.saveSlotPressedProg or 0
			local var_156_246 = var_156_241 * (1 + var_156_244 * 0.08) * (1 - var_156_245 * 0.1)
			local var_156_247 = var_156_240.scale
			local var_156_248 = var_156_247 * var_156_246
			local var_156_249, var_156_250 = var_0_56:getDimensions()
			local var_156_251 = var_156_240.x + var_156_240.w * 0.5
			local var_156_252 = var_156_240.y + var_156_240.h * 0.5
			local var_156_253 = var_156_251 - var_156_249 * var_156_247 * 0.5
			local var_156_254 = var_156_252 - var_156_250 * var_156_247 * 0.5
			local var_156_255 = arg_156_0 and arg_156_0.menuSettings and arg_156_0.menuSettings.language or "ko"
			local var_156_256 = math.max(1, math.floor(tonumber(var_156_238.stage or var_156_0.selectedStage or 1) or 1))
			local var_156_257 = math.max(1, math.min(3, math.floor(tonumber(var_156_238.difficulty or 1) or 1)))
			local var_156_258 = "menu_stage_name_" .. tostring(var_156_256)
			local var_156_259 = var_0_2.getText(var_156_258, var_156_255)

			if var_156_259 == var_156_258 then
				var_156_259 = "STAGE " .. tostring(var_156_256)
			end

			local var_156_260 = {
				"difficulty_easy",
				"difficulty_normal",
				"difficulty_hard"
			}
			local var_156_261 = var_0_2.getText(var_156_260[var_156_257], var_156_255)

			if var_0_4.isEndlessWindow() then
				var_156_261 = var_0_2.getText("difficulty_endless", var_156_255)
			end

			local var_156_262 = var_0_2.getText("run_save_title", var_156_255)
			local var_156_263 = var_0_2.getText("run_save_wave", var_156_255):gsub("{wave}", tostring(math.max(1, math.floor(tonumber(var_156_238.wave or 1) or 1))))
			local var_156_264 = var_156_259 .. " - "
			local var_156_265 = var_156_264 .. var_156_261
			local var_156_266 = love.graphics.getFont()
			local var_156_267 = var_0_7 or var_156_266

			love.graphics.setFont(var_156_267)

			local var_156_268 = arg_156_0.stageSelectOverlay and arg_156_0.stageSelectOverlay.runSaveSlot or {}
			local var_156_269 = var_0_110(arg_156_0, var_156_256) or {}
			local var_156_270 = tonumber(var_156_268.infoTextScale or var_156_269.scale or 1.15) or 1.15
			local var_156_271 = var_156_270
			local var_156_272 = var_156_270
			local var_156_273 = var_156_253 + var_156_249 * (tonumber(var_156_268.textLeftFrac or 0.226) or 0.226) * var_156_247
			local var_156_274 = var_156_253 + var_156_249 * (tonumber(var_156_268.textRightFrac or 0.963) or 0.963) * var_156_247
			local var_156_275 = var_156_254 + var_156_250 * (tonumber(var_156_268.titleCenterYFrac or 0.283) or 0.283) * var_156_247
			local var_156_276 = var_156_254 + var_156_250 * (tonumber(var_156_268.subtitleCenterYFrac or 0.696) or 0.696) * var_156_247
			local var_156_277 = var_156_275 - var_156_267:getHeight() * var_156_271 * 0.5
			local var_156_278 = var_156_276 - var_156_267:getHeight() * var_156_272 * 0.5 + (tonumber(var_156_268.infoTextOffsetY or 0) or 0)
			local var_156_279
			local var_156_280 = 0
			local var_156_281 = var_156_267:getHeight() * var_156_271
			local var_156_282 = var_156_273

			if var_0_57 then
				local var_156_283, var_156_284 = var_0_57:getDimensions()

				var_156_279 = tonumber(var_156_268.titleSpriteScale or 1.5) or 1.5
				var_156_280 = var_156_283 * var_156_279
				var_156_281 = var_156_284 * var_156_279
				var_156_282 = var_156_273 + (tonumber(var_156_268.titleSpriteOffsetX or 0) or 0)
				var_156_277 = var_156_275 - var_156_281 * 0.5 + (tonumber(var_156_268.titleSpriteOffsetY or 0) or 0)
			end

			local var_156_285 = var_156_267:getWidth(var_156_263) * var_156_271
			local var_156_286 = var_156_273 + (tonumber(var_156_268.stageTextOffsetX or 0) or 0)
			local var_156_287 = var_156_274 - var_156_285 + (tonumber(var_156_268.waveTextOffsetX or 0) or 0)

			if var_156_286 + var_156_267:getWidth(var_156_265) * var_156_272 > var_156_287 - 6 then
				var_156_264 = ""
				var_156_265 = var_156_261
			end

			local function var_156_288(arg_158_0)
				return var_156_251 + (arg_158_0 - var_156_251) * var_156_246
			end

			local function var_156_289(arg_159_0)
				return var_156_252 + (arg_159_0 - var_156_252) * var_156_246
			end

			var_156_0._runSaveTextDebug = {
				spriteX = var_156_288(var_156_253),
				spriteY = var_156_289(var_156_254),
				spriteW = var_156_249 * var_156_248,
				spriteH = var_156_250 * var_156_248,
				panelLeft = var_156_288(var_156_273),
				panelRight = var_156_288(var_156_274),
				topY = var_156_289(var_156_277),
				topH = var_156_281 * var_156_246,
				bottomY = var_156_289(var_156_278),
				bottomH = var_156_267:getHeight() * var_156_272 * var_156_246,
				stageTextX = var_156_288(var_156_286),
				subtitleRight = var_156_288(var_156_286 + var_156_267:getWidth(var_156_265) * var_156_272),
				waveLeft = var_156_288(var_156_287),
				waveY = var_156_289(var_156_278),
				motionScale = var_156_246,
				titleTextScale = var_156_271 * var_156_246,
				subtitleTextScale = var_156_272 * var_156_246,
				titleSpriteUsed = var_0_57 ~= nil,
				titleSpriteX = var_156_288(var_156_282),
				titleRight = var_156_288(var_156_282 + var_156_280)
			}

			local function var_156_290(arg_160_0, arg_160_1, arg_160_2, arg_160_3)
				love.graphics.push()
				love.graphics.translate(math.floor(arg_160_1 + 0.5), math.floor(arg_160_2 + 0.5))
				love.graphics.scale(arg_160_3, arg_160_3)
				love.graphics.print(arg_160_0, 0, 0)
				love.graphics.pop()
			end

			local var_156_291 = {
				"easy",
				"normal",
				"hard"
			}
			local var_156_292 = var_156_268.difficultyTextColors or {}
			local var_156_293 = {
				{
					0.5607843137254902,
					0.8117647058823529,
					0.5294117647058824,
					1
				},
				{
					0.9098039215686274,
					0.7843137254901961,
					0.4588235294117647,
					1
				},
				{
					0.9098039215686274,
					0.47058823529411764,
					0.47058823529411764,
					1
				}
			}
			local var_156_294 = var_156_292[var_156_291[var_156_257]] or var_156_293[var_156_257]

			if var_0_4.isEndlessWindow() then
				var_156_294 = require("src.game.endless").COLOR
			end

			local function var_156_295(arg_161_0, arg_161_1, arg_161_2)
				love.graphics.push()
				love.graphics.translate(math.floor(arg_161_0 + 0.5), math.floor(arg_161_1 + 0.5))
				love.graphics.scale(arg_161_2, arg_161_2)
				love.graphics.setColor(0.84, 0.76, 0.66, var_156_243)
				love.graphics.print(var_156_264, 0, 0)
				love.graphics.setColor(var_156_294[1] or 1, var_156_294[2] or 1, var_156_294[3] or 1, (var_156_294[4] or 1) * var_156_243)
				love.graphics.print(var_156_261, var_156_267:getWidth(var_156_264), 0)
				love.graphics.pop()
			end

			love.graphics.push()
			love.graphics.translate(var_156_251, var_156_252)
			love.graphics.scale(var_156_246, var_156_246)
			love.graphics.translate(-var_156_251, -var_156_252)
			love.graphics.setColor(1, 1, 1, var_156_243)
			love.graphics.draw(var_0_56, math.floor(var_156_253 + 0.5), math.floor(var_156_254 + 0.5), 0, var_156_247, var_156_247)
			love.graphics.setColor(0.96, 0.9, 0.78, var_156_243)

			if not var_0_57 or not var_156_279 then
				var_156_290(var_156_262, var_156_273, var_156_277, var_156_271)
			else
				love.graphics.setColor(1, 1, 1, var_156_243)
				love.graphics.draw(var_0_57, math.floor(var_156_282 + 0.5), math.floor(var_156_277 + 0.5), 0, var_156_279, var_156_279)
				love.graphics.setColor(0.96, 0.9, 0.78, var_156_243)
			end

			love.graphics.setColor(0.84, 0.76, 0.66, var_156_243)
			var_156_295(var_156_286, var_156_278, var_156_272)
			love.graphics.setColor(0.84, 0.76, 0.66, var_156_243)
			var_156_290(var_156_263, var_156_287, var_156_278, var_156_271)
			love.graphics.pop()
			love.graphics.setFont(var_156_266)
			love.graphics.setColor(1, 1, 1, 1)
		end
	end

	if var_156_0.machineActive or require("src.ui.flow").machine_select.isActive() then
		require("src.ui.flow").machine_select.draw(arg_156_0, var_0_6, {
			font = var_0_7,
			lockedHint = var_0_4._drawLockedCardHint
		})
	end

	if var_156_0.showDebugUnlockPanel then
		local var_156_296 = var_156_0.diffActive and 660 or 760
		local var_156_297 = var_156_0.diffActive and 150 or 138
		local var_156_298 = (var_156_1 - var_156_296) * 0.5
		local var_156_299 = 20

		love.graphics.setColor(0, 0, 0, 0.75)
		love.graphics.rectangle("fill", var_156_298, var_156_299, var_156_296, var_156_297, 6, 6)
		love.graphics.setLineWidth(1.5)
		love.graphics.setColor(0.4, 0.4, 0.4, 0.8)
		love.graphics.rectangle("line", var_156_298, var_156_299, var_156_296, var_156_297, 6, 6)

		local var_156_300 = 200
		local var_156_301 = 34
		local var_156_302 = 40
		local var_156_303 = var_156_299 + ((var_156_0.diffActive and 92 or var_156_297) - var_156_301) * 0.5
		local var_156_304 = var_156_298 + (var_156_296 - (var_156_300 * 2 + var_156_302)) * 0.5
		local var_156_305 = var_156_304 + var_156_300 + var_156_302
		local var_156_306, var_156_307 = love.mouse.getPosition()
		local var_156_308 = var_156_306
		local var_156_309 = var_156_307

		if _G.toVirtual then
			var_156_308, var_156_309 = _G.toVirtual(var_156_306, var_156_307)
		end

		if var_156_0.diffActive then
			local var_156_310 = var_156_0.selectedStage or 1
			local var_156_311 = var_0_136(var_156_310, 2)

			if not (var_156_304 <= var_156_308 and var_156_308 <= var_156_304 + var_156_300 and var_156_303 <= var_156_309 and var_156_309 <= var_156_303 + var_156_301) then
				love.graphics.setColor(0.15, 0.15, 0.15, 0.8)
			else
				love.graphics.setColor(0.3, 0.35, 0.4, 0.9)
			end

			love.graphics.rectangle("fill", var_156_304, var_156_303, var_156_300, var_156_301, 4, 4)
			love.graphics.setColor(var_156_311 and {
				0.2,
				0.8,
				0.2,
				0.9
			} or {
				0.8,
				0.2,
				0.2,
				0.9
			})
			love.graphics.rectangle("line", var_156_304, var_156_303, var_156_300, var_156_301, 4, 4)

			local var_156_312 = love.graphics.getFont()

			love.graphics.setFont(var_0_3.developerFont(var_0_7 or var_156_312))
			love.graphics.setColor(1, 1, 1, 1)

			local var_156_313 = "일반: " .. (var_156_311 and "해금" or "잠김")
			local var_156_314 = love.graphics.getFont():getWidth(var_156_313)
			local var_156_315 = love.graphics.getFont():getHeight()

			love.graphics.print(var_156_313, math.floor(var_156_304 + (var_156_300 - var_156_314) * 0.5 + 0.5), math.floor(var_156_303 + (var_156_301 - var_156_315) * 0.5 + 0.5))

			local var_156_316 = var_0_136(var_156_310, 3)

			if var_156_305 <= var_156_308 and var_156_308 <= var_156_305 + var_156_300 and var_156_303 <= var_156_309 and var_156_309 <= var_156_303 + var_156_301 then
				love.graphics.setColor(0.3, 0.35, 0.4, 0.9)
			else
				love.graphics.setColor(0.15, 0.15, 0.15, 0.8)
			end

			love.graphics.rectangle("fill", var_156_305, var_156_303, var_156_300, var_156_301, 4, 4)
			love.graphics.setColor(var_156_316 and {
				0.2,
				0.8,
				0.2,
				0.9
			} or {
				0.8,
				0.2,
				0.2,
				0.9
			})
			love.graphics.rectangle("line", var_156_305, var_156_303, var_156_300, var_156_301, 4, 4)
			love.graphics.setColor(1, 1, 1, 1)

			local var_156_317 = "어려움: " .. (var_156_316 and "해금" or "잠김")
			local var_156_318 = love.graphics.getFont():getWidth(var_156_317)
			local var_156_319 = love.graphics.getFont():getHeight()

			love.graphics.print(var_156_317, math.floor(var_156_305 + (var_156_300 - var_156_318) * 0.5 + 0.5), math.floor(var_156_303 + (var_156_301 - var_156_319) * 0.5 + 0.5))

			var_156_0.debugMedalButtons = {}

			local var_156_320 = 180
			local var_156_321 = 28
			local var_156_322 = 18
			local var_156_323 = var_156_299 + 56
			local var_156_324 = var_156_320 * 3 + var_156_322 * 2
			local var_156_325 = math.floor(var_156_298 + (var_156_296 - var_156_324) * 0.5 + 0.5)
			local var_156_326 = {
				"쉬움 메달",
				"일반 메달",
				"어려움 메달"
			}

			for iter_156_5 = 1, 3 do
				local var_156_327 = var_156_325 + (iter_156_5 - 1) * (var_156_320 + var_156_322)
				local var_156_328 = var_0_4.isDifficultyCleared and var_0_4.isDifficultyCleared(var_156_310, iter_156_5)
				local var_156_329 = var_156_327 <= var_156_308 and var_156_308 <= var_156_327 + var_156_320 and var_156_323 <= var_156_309 and var_156_309 <= var_156_323 + var_156_321

				love.graphics.setColor(var_156_329 and {
					0.3,
					0.35,
					0.4,
					0.92
				} or {
					0.15,
					0.15,
					0.15,
					0.84
				})
				love.graphics.rectangle("fill", var_156_327, var_156_323, var_156_320, var_156_321, 4, 4)
				love.graphics.setColor(var_156_328 and {
					0.75,
					0.62,
					0.28,
					0.95
				} or {
					0.45,
					0.38,
					0.48,
					0.95
				})
				love.graphics.rectangle("line", var_156_327, var_156_323, var_156_320, var_156_321, 4, 4)
				love.graphics.setColor(1, 1, 1, 1)

				local var_156_330 = var_156_326[iter_156_5] .. ": " .. (var_156_328 and "획득" or "미획득")
				local var_156_331 = love.graphics.getFont():getWidth(var_156_330)
				local var_156_332 = love.graphics.getFont():getHeight()

				love.graphics.print(var_156_330, math.floor(var_156_327 + (var_156_320 - var_156_331) * 0.5 + 0.5), math.floor(var_156_323 + (var_156_321 - var_156_332) * 0.5 + 0.5))

				var_156_0.debugMedalButtons[iter_156_5] = {
					x = var_156_327,
					y = var_156_323,
					w = var_156_320,
					h = var_156_321,
					diffKey = iter_156_5,
					hovered = var_156_329
				}
			end

			var_156_0.debugPresetButtons = {}

			local var_156_333 = 200
			local var_156_334 = 26
			local var_156_335 = 40
			local var_156_336 = var_156_299 + 94
			local var_156_337 = math.floor(var_156_298 + (var_156_296 - (var_156_333 * 2 + var_156_335)) * 0.5 + 0.5)
			local var_156_338 = {
				"S" .. var_156_310 .. " 진입: 빠듯하게",
				"S" .. var_156_310 .. " 진입: 전부 구매"
			}

			for iter_156_6, iter_156_7 in ipairs({
				"tight",
				"full"
			}) do
				local var_156_339 = var_156_337 + (iter_156_6 - 1) * (var_156_333 + var_156_335)
				local var_156_340 = var_156_339 <= var_156_308 and var_156_308 <= var_156_339 + var_156_333 and var_156_336 <= var_156_309 and var_156_309 <= var_156_336 + var_156_334

				love.graphics.setColor(var_156_340 and {
					0.3,
					0.35,
					0.4,
					0.92
				} or {
					0.15,
					0.15,
					0.15,
					0.84
				})
				love.graphics.rectangle("fill", var_156_339, var_156_336, var_156_333, var_156_334, 4, 4)
				love.graphics.setColor(0.45, 0.62, 0.85, 0.95)
				love.graphics.rectangle("line", var_156_339, var_156_336, var_156_333, var_156_334, 4, 4)
				love.graphics.setColor(1, 1, 1, 1)

				local var_156_341 = love.graphics.getFont():getWidth(var_156_338[iter_156_6])
				local var_156_342 = love.graphics.getFont():getHeight()

				love.graphics.print(var_156_338[iter_156_6], math.floor(var_156_339 + (var_156_333 - var_156_341) * 0.5 + 0.5), math.floor(var_156_336 + (var_156_334 - var_156_342) * 0.5 + 0.5))

				var_156_0.debugPresetButtons[iter_156_6] = {
					x = var_156_339,
					y = var_156_336,
					w = var_156_333,
					h = var_156_334,
					mode = iter_156_7
				}
			end

			if var_156_0.debugPresetNote then
				love.graphics.setColor(0.85, 0.85, 0.85, 1)

				local var_156_343 = love.graphics.getFont():getWidth(var_156_0.debugPresetNote)

				love.graphics.print(var_156_0.debugPresetNote, math.floor(var_156_298 + (var_156_296 - var_156_343) * 0.5 + 0.5), var_156_336 + var_156_334 + 4)
			end

			if var_156_312 then
				love.graphics.setFont(var_156_312)
			end
		else
			var_156_0.debugMedalButtons = nil

			local var_156_344 = var_0_106(2)

			if var_156_304 <= var_156_308 and var_156_308 <= var_156_304 + var_156_300 and var_156_303 <= var_156_309 and var_156_309 <= var_156_303 + var_156_301 then
				love.graphics.setColor(0.3, 0.35, 0.4, 0.9)
			else
				love.graphics.setColor(0.15, 0.15, 0.15, 0.8)
			end

			love.graphics.rectangle("fill", var_156_304, var_156_303, var_156_300, var_156_301, 4, 4)
			love.graphics.setColor(var_156_344 and {
				0.2,
				0.8,
				0.2,
				0.9
			} or {
				0.8,
				0.2,
				0.2,
				0.9
			})
			love.graphics.rectangle("line", var_156_304, var_156_303, var_156_300, var_156_301, 4, 4)

			local var_156_345 = love.graphics.getFont()

			love.graphics.setFont(var_0_3.developerFont(var_0_7 or var_156_345))
			love.graphics.setColor(1, 1, 1, 1)

			local var_156_346 = "스테이지 2: " .. (var_156_344 and "해금" or "잠김")
			local var_156_347 = love.graphics.getFont():getWidth(var_156_346)
			local var_156_348 = love.graphics.getFont():getHeight()

			love.graphics.print(var_156_346, math.floor(var_156_304 + (var_156_300 - var_156_347) * 0.5 + 0.5), math.floor(var_156_303 + (var_156_301 - var_156_348) * 0.5 + 0.5))

			local var_156_349 = var_0_106(3)

			if var_156_305 <= var_156_308 and var_156_308 <= var_156_305 + var_156_300 and var_156_303 <= var_156_309 and var_156_309 <= var_156_303 + var_156_301 then
				love.graphics.setColor(0.3, 0.35, 0.4, 0.9)
			else
				love.graphics.setColor(0.15, 0.15, 0.15, 0.8)
			end

			love.graphics.rectangle("fill", var_156_305, var_156_303, var_156_300, var_156_301, 4, 4)
			love.graphics.setColor(var_156_349 and {
				0.2,
				0.8,
				0.2,
				0.9
			} or {
				0.8,
				0.2,
				0.2,
				0.9
			})
			love.graphics.rectangle("line", var_156_305, var_156_303, var_156_300, var_156_301, 4, 4)
			love.graphics.setColor(1, 1, 1, 1)

			local var_156_350 = "스테이지 3: " .. (var_156_349 and "해금" or "잠김")
			local var_156_351 = love.graphics.getFont():getWidth(var_156_350)
			local var_156_352 = love.graphics.getFont():getHeight()

			love.graphics.print(var_156_350, math.floor(var_156_305 + (var_156_300 - var_156_351) * 0.5 + 0.5), math.floor(var_156_303 + (var_156_301 - var_156_352) * 0.5 + 0.5))

			var_156_0.debugMedalButtons = {}

			local var_156_353 = 72
			local var_156_354 = 24
			local var_156_355 = 8
			local var_156_356 = 6
			local var_156_357 = 64
			local var_156_358 = {
				"쉬움",
				"일반",
				"어려움"
			}
			local var_156_359 = var_156_299 + 56
			local var_156_360 = math.floor(var_156_298 + (var_156_296 - (var_156_357 + var_156_353 * 3 + var_156_355 * 2)) * 0.5 + 0.5)

			for iter_156_8 = 1, 3 do
				local var_156_361 = var_156_359 + (iter_156_8 - 1) * (var_156_354 + var_156_356)
				local var_156_362 = "스테이지 " .. tostring(iter_156_8)

				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.print(var_156_362, var_156_360, math.floor(var_156_361 + 3 + 0.5))

				for iter_156_9 = 1, 3 do
					local var_156_363 = var_156_360 + var_156_357 + (iter_156_9 - 1) * (var_156_353 + var_156_355)
					local var_156_364 = var_0_4.isDifficultyCleared and var_0_4.isDifficultyCleared(iter_156_8, iter_156_9)
					local var_156_365 = var_156_363 <= var_156_308 and var_156_308 <= var_156_363 + var_156_353 and var_156_361 <= var_156_309 and var_156_309 <= var_156_361 + var_156_354

					love.graphics.setColor(var_156_365 and {
						0.3,
						0.35,
						0.4,
						0.92
					} or {
						0.15,
						0.15,
						0.15,
						0.84
					})
					love.graphics.rectangle("fill", var_156_363, var_156_361, var_156_353, var_156_354, 4, 4)
					love.graphics.setColor(var_156_364 and {
						0.75,
						0.62,
						0.28,
						0.95
					} or {
						0.45,
						0.38,
						0.48,
						0.95
					})
					love.graphics.rectangle("line", var_156_363, var_156_361, var_156_353, var_156_354, 4, 4)
					love.graphics.setColor(1, 1, 1, 1)

					local var_156_366 = var_156_358[iter_156_9] .. ":" .. (var_156_364 and "획득" or "미획득")
					local var_156_367 = love.graphics.getFont():getWidth(var_156_366)
					local var_156_368 = love.graphics.getFont():getHeight()

					love.graphics.print(var_156_366, math.floor(var_156_363 + (var_156_353 - var_156_367) * 0.5 + 0.5), math.floor(var_156_361 + (var_156_354 - var_156_368) * 0.5 + 0.5))

					var_156_0.debugMedalButtons[#var_156_0.debugMedalButtons + 1] = {
						x = var_156_363,
						y = var_156_361,
						w = var_156_353,
						h = var_156_354,
						stageKey = iter_156_8,
						diffKey = iter_156_9,
						hovered = var_156_365
					}
				end
			end

			if var_156_345 then
				love.graphics.setFont(var_156_345)
			end
		end

		var_156_0.debugButtons = var_156_0.debugButtons or {}
		var_156_0.debugButtons[1] = {
			stageKey = 2,
			x = var_156_304,
			y = var_156_303,
			w = var_156_300,
			h = var_156_301,
			hovered = hover1
		}
		var_156_0.debugButtons[2] = {
			stageKey = 3,
			x = var_156_305,
			y = var_156_303,
			w = var_156_300,
			h = var_156_301,
			hovered = hover2
		}
	end
end

local function var_0_152(arg_162_0, arg_162_1)
	local var_162_0 = arg_162_1 / 720
	local var_162_1 = 1280 * var_162_0
	local var_162_2 = var_0_87() * var_0_66
	local var_162_3 = math.max(1, math.floor(var_162_2 * var_162_0 + 0.5))
	local var_162_4, var_162_5 = love.graphics.getBlendMode()

	for iter_162_0, iter_162_1 in ipairs(var_0_64) do
		local var_162_6 = math.floor(iter_162_1.x)
		local var_162_7 = math.floor(iter_162_1.y)
		local var_162_8 = math.floor(var_162_7 * var_162_0 + 0.5)
		local var_162_9 = var_162_6 * var_162_0 % var_162_1 - var_162_1

		while var_162_9 < arg_162_0 do
			local var_162_10 = math.floor(var_162_9 + 0.5)

			if not iter_162_1.glow then
				local var_162_11 = iter_162_1.alpha + math.sin(iter_162_1.t * 2) * 0.1

				love.graphics.setColor(1, 0.95, 0.8, var_0_86(var_162_11, 0.06, 1))
				love.graphics.rectangle("fill", var_162_10, var_162_8, var_162_3, var_162_3)
			else
				local var_162_12 = 0.52 + 0.48 * math.sin(iter_162_1.t * 2.6 + (iter_162_1.phase or 0))
				local var_162_13 = var_0_86((iter_162_1.alpha or 0.5) * var_162_12, 0.08, 1)

				love.graphics.setBlendMode("add", "alphamultiply")

				for iter_162_2 = -1, 1 do
					for iter_162_3 = -1, 1 do
						local var_162_14 = math.abs(iter_162_3) + math.abs(iter_162_2)
						local var_162_15 = var_162_10 + iter_162_3 * var_162_3
						local var_162_16 = var_162_8 + iter_162_2 * var_162_3

						if var_162_14 == 0 then
							love.graphics.setColor(1, 0.95, 0.82, var_162_13 * 0.5)
						elseif var_162_14 == 1 then
							love.graphics.setColor(1, 0.78, 0.42, var_162_13 * 0.27)
						else
							love.graphics.setColor(1, 0.72, 0.38, var_162_13 * 0.13)
						end

						love.graphics.rectangle("fill", var_162_15, var_162_16, var_162_3, var_162_3)
					end
				end

				love.graphics.setBlendMode(var_162_4, var_162_5)
			end

			var_162_9 = var_162_9 + var_162_1
		end
	end

	love.graphics.setBlendMode(var_162_4, var_162_5)
end

function var_0_4.drawBackground(arg_163_0, arg_163_1)
	if not var_0_76 then
		var_0_126()
	end

	local var_163_0 = var_0_0.colors.bg

	love.graphics.setColor(var_163_0[1], var_163_0[2], var_163_0[3], 1)
	love.graphics.rectangle("fill", 0, 0, arg_163_0, arg_163_1)
	love.graphics.setColor(1, 1, 1, 1)

	if var_0_58 then
		var_0_58:send("time", love.timer.getTime() % 100)
		love.graphics.setShader(var_0_58)
	end

	for iter_163_0, iter_163_1 in ipairs(var_0_12) do
		local var_163_1 = iter_163_1.img
		local var_163_2, var_163_3 = var_163_1:getDimensions()

		if var_163_2 > 0 and var_163_3 > 0 then
			if iter_163_1.sheetAnim and iter_163_1.quads then
				local var_163_4 = iter_163_1.frameW or math.floor(var_163_2 / (iter_163_1.frameCount or 1))
				local var_163_5 = iter_163_1.frameH or var_163_3
				local var_163_6 = iter_163_1.frameCount or 1
				local var_163_7 = var_0_86(iter_163_1.frameIndex or 1, 1, var_163_6)
				local var_163_8 = iter_163_1.quads[var_163_7]

				if var_163_8 then
					if iter_163_1.splitComposite and iter_163_1.compositeW and iter_163_1.compositeH then
						local var_163_9 = iter_163_1.compositeW
						local var_163_10 = iter_163_1.compositeH
						local var_163_11 = math.max(arg_163_0 / var_163_9, arg_163_1 / var_163_10)
						local var_163_12 = var_163_9 * var_163_11
						local var_163_13 = var_163_10 * var_163_11
						local var_163_14 = math.floor((arg_163_0 - var_163_12) * 0.5 + 0.5)
						local var_163_15 = math.floor((arg_163_1 - var_163_13) * 0.5 + 0.5)
						local var_163_16 = math.floor((iter_163_1.offsetXInComposite or 0) * var_163_11 + 0.5)

						love.graphics.draw(var_163_1, var_163_8, var_163_14 + var_163_16, var_163_15, 0, var_163_11, var_163_11)
					else
						local var_163_17 = math.max(arg_163_0 / var_163_4, arg_163_1 / var_163_5)
						local var_163_18 = var_163_4 * var_163_17
						local var_163_19 = var_163_5 * var_163_17
						local var_163_20 = math.floor((arg_163_0 - var_163_18) * 0.5 + 0.5)
						local var_163_21 = math.floor((arg_163_1 - var_163_19) * 0.5 + 0.5)

						love.graphics.draw(var_163_1, var_163_8, var_163_20, var_163_21, 0, var_163_17, var_163_17)
					end
				end
			elseif iter_163_1.scrollMatchComposite then
				local var_163_22 = iter_163_1.compositeW or 519
				local var_163_23 = iter_163_1.compositeH or 286
				local var_163_24 = math.max(arg_163_0 / var_163_22, arg_163_1 / var_163_23)
				local var_163_25 = var_163_23 * var_163_24
				local var_163_26 = math.floor((arg_163_1 - var_163_25) * 0.5 + 0.5)
				local var_163_27 = var_163_2
				local var_163_28 = math.max(1, math.floor(var_163_27 * var_163_24 + 0.5))
				local var_163_29 = ((iter_163_1.x or 0) % var_163_27 + var_163_27) % var_163_27 * var_163_24
				local var_163_30 = math.floor(var_163_29 + 0.5) % var_163_28
				local var_163_31 = 1
				local var_163_32 = math.max(1, var_163_28 - var_163_31)
				local var_163_33 = math.floor(-var_163_28 + var_163_30)
				local var_163_34 = math.ceil(arg_163_0 + var_163_28 + var_163_32)

				while var_163_33 < var_163_34 do
					love.graphics.draw(var_163_1, var_163_33, var_163_26, 0, var_163_24, var_163_24)

					var_163_33 = var_163_33 + var_163_32
				end
			elseif iter_163_1.fullscreenCover then
				local var_163_35 = math.max(arg_163_0 / var_163_2, arg_163_1 / var_163_3)
				local var_163_36 = var_163_2 * var_163_35
				local var_163_37 = var_163_3 * var_163_35
				local var_163_38 = math.floor((arg_163_0 - var_163_36) * 0.5 + 0.5)
				local var_163_39 = math.floor((arg_163_1 - var_163_37) * 0.5 + 0.5)

				love.graphics.draw(var_163_1, var_163_38, var_163_39, 0, var_163_35, var_163_35)
			else
				local var_163_40 = arg_163_1 / var_163_3
				local var_163_41 = var_163_2 * var_163_40
				local var_163_42 = iter_163_1.x * var_163_40 % var_163_41
				local var_163_43 = -var_163_41 + var_163_42

				while var_163_43 < arg_163_0 do
					love.graphics.draw(var_163_1, var_163_43, 0, 0, var_163_40, var_163_40)

					var_163_43 = var_163_43 + var_163_41
				end
			end
		end
	end

	love.graphics.setShader()
	var_0_152(arg_163_0, arg_163_1)
end

function var_0_4.drawCurrency(arg_164_0)
	local var_164_0 = arg_164_0.virtual.W
	local var_164_1 = arg_164_0.virtual.H
	local var_164_2 = arg_164_0.fontTitle or love.graphics.getFont()

	if var_0_21 then
		local var_164_3, var_164_4 = var_0_21:getDimensions()
		local var_164_5 = 1.5
		local var_164_6 = 20
		local var_164_7 = 10
		local var_164_8 = tostring(math.floor(var_0_23))
		local var_164_9 = var_0_8 or var_0_7 or var_164_2

		love.graphics.setFont(var_164_9)

		local var_164_10 = 1.1
		local var_164_11 = var_164_9:getWidth(var_164_8) * var_164_10
		local var_164_12 = var_164_9:getHeight() * var_164_10
		local var_164_13 = var_164_3 * var_164_5 + var_164_7 + var_164_11
		local var_164_14 = var_164_0 - var_164_6 - var_164_13
		local var_164_15 = var_164_6

		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(var_0_21, math.floor(var_164_14), math.floor(var_164_15), 0, var_164_5, var_164_5)

		local var_164_16 = var_164_15 + (var_164_4 * var_164_5 - var_164_12) / 2

		love.graphics.print(var_164_8, math.floor(var_164_14 + var_164_3 * var_164_5 + var_164_7), math.floor(var_164_16), 0, var_164_10, var_164_10)

		for iter_164_0, iter_164_1 in ipairs(var_0_130) do
			local var_164_17 = var_0_86(tonumber(iter_164_1.alpha or 1 - iter_164_1.t / (iter_164_1.dur or 1)) or 1, 0, 1)

			love.graphics.setColor(iter_164_1.color[1], iter_164_1.color[2], iter_164_1.color[3], var_164_17)

			local var_164_18 = var_164_9:getWidth(iter_164_1.text) * var_164_10
			local var_164_19 = var_164_14 + var_164_3 * var_164_5 + var_164_7 + var_164_11 - var_164_18 + (iter_164_1.xOffset or 0)
			local var_164_20 = var_164_16 + var_164_12 + iter_164_1.yOffset

			love.graphics.print(iter_164_1.text, math.floor(var_164_19), math.floor(var_164_20), 0, var_164_10, var_164_10)
		end
	end
end

local function var_0_153(arg_165_0, arg_165_1, arg_165_2, arg_165_3)
	local var_165_0 = rawget(_G, "GameEditionMode")
	local var_165_1 = "v" .. require("src.data.constants").VERSION
	local var_165_2 = tonumber(require("src.data.constants").HOTFIX) or 0

	if var_165_2 > 0 then
		var_165_1 = var_165_1 .. " (" .. var_165_2 .. ")"
	end

	local var_165_3 = (var_165_0 == "demo" or var_165_0 == "semi_demo") and "Demo " .. var_165_1 or var_165_1

	if require("src.save").isReviewBuild() then
		var_165_3 = var_165_1 .. " for review"
	end

	local var_165_4 = var_0_8 or var_0_7 or arg_165_0 and arg_165_0.font or love.graphics.getFont()

	if not var_165_4 then
		return
	end

	love.graphics.setFont(var_165_4)
	love.graphics.setColor(0.6862745098039216, 0.6588235294117647, 0.6039215686274509, arg_165_3 or 1)

	local var_165_5 = 1
	local var_165_6 = 8
	local var_165_7 = arg_165_2 - var_165_4:getHeight() * var_165_5 - 8

	love.graphics.print(var_165_3, math.floor(var_165_6 + 0.5), math.floor(var_165_7 + 0.5), 0, var_165_5, var_165_5)
end

function var_0_4.drawUI(arg_166_0)
	local var_166_0 = arg_166_0.virtual.W
	local var_166_1 = arg_166_0.virtual.H
	local var_166_2 = arg_166_0.fontTitle or love.graphics.getFont()
	local var_166_3 = var_0_86(tonumber(var_0_4._menuFadeAlpha or 1) or 1, 0, 1)
	local var_166_4 = math.floor((var_0_4._menuLogoOffsetY or 0) + 0.5)
	local var_166_5 = math.floor((var_0_4._menuButtonsOffsetY or 0) + 0.5)
	local var_166_6 = arg_166_0 and arg_166_0.mainMenuLogo or {}

	var_0_125.targetY = tonumber(var_166_6.targetY) or 0

	if not var_0_13 then
		local var_166_7 = "Slot Tactics"

		love.graphics.setFont(var_166_2)

		local var_166_8 = 2
		local var_166_9 = var_166_2:getWidth(var_166_7) * var_166_8
		local var_166_10 = var_166_2:getHeight() * var_166_8

		love.graphics.setColor(1, 0.8, 0.2, var_166_3)
		love.graphics.print(var_166_7, (var_166_0 - var_166_9) / 2, var_166_1 * 0.15, 0, var_166_8, var_166_8)
	else
		love.graphics.setColor(1, 1, 1, var_166_3)

		local var_166_11, var_166_12 = var_0_13:getDimensions()
		local var_166_13 = tonumber(var_166_6.scale) or 1.7
		local var_166_14 = math.floor((var_166_6.offsetX or 0) + 0.5)
		local var_166_15 = math.floor((var_166_6.offsetY or 0) + 0.5)
		local var_166_16 = math.floor((var_166_0 - var_166_11 * var_166_13) / 2 + var_166_14)
		local var_166_17 = math.floor(var_0_125.y + var_166_4 + var_166_15)

		love.graphics.draw(var_0_13, var_166_16, var_166_17, 0, var_166_13, var_166_13)
	end

	local var_166_18 = math.floor(var_166_1 * 0.012 + 10 + 0.5)
	local var_166_19 = var_166_1 * 0.35 + var_166_18
	local var_166_20 = 37
	local var_166_21 = math.floor(var_166_1 * 0.028 - 10)
	local var_166_22 = var_0_7 or var_166_2

	love.graphics.setFont(var_166_22)

	local var_166_23 = arg_166_0 and arg_166_0.menuSettings and arg_166_0.menuSettings.language or "ko"
	local var_166_24
	local var_166_25

	if not var_0_24 then
		local var_166_26 = var_0_2.getText(var_0_4.buttons[1].textKey, var_166_23)
		local var_166_27 = var_166_22:getWidth(var_166_26) + 40

		var_166_25 = var_166_22:getHeight() + 20
	else
		local var_166_28 = var_0_24:getWidth()

		var_166_25 = var_0_24:getHeight()
	end

	if var_0_28 then
		love.graphics.setColor(1, 1, 1, var_166_3)

		local var_166_29, var_166_30 = var_0_28:getDimensions()

		if var_166_29 > 0 and var_166_30 > 0 then
			local var_166_31 = math.floor(var_166_19 + 0 * var_166_20 + var_166_25 / 2 + var_166_5)
			local var_166_32 = math.floor(var_166_19 + 2 * var_166_20 + var_166_25 / 2 + var_166_5)
			local var_166_33 = math.floor((var_166_31 + var_166_32) / 2 + var_166_21 + 0.5)

			var_0_4._ms().drawPlate(var_0_28, math.floor(var_166_0 / 2), var_166_33)
		end
	end

	love.graphics.setColor(1, 1, 1, var_166_3)
	var_0_4._ms().setPanel({
		cx = math.floor(var_166_0 / 2),
		startY = var_166_19,
		gap = var_166_20,
		layoutBH = var_166_25,
		offY = var_166_5,
		plateOffY = var_166_21
	})

	for iter_166_0, iter_166_1 in ipairs(var_0_4.buttons) do
		local var_166_34 = var_0_2.getText(iter_166_1.textKey, var_166_23)
		local var_166_35 = var_166_22:getWidth(var_166_34)
		local var_166_36 = var_166_22:getHeight()
		local var_166_37 = iter_166_1.scale or 1
		local var_166_38 = iter_166_1.id == "play" and var_0_25
		local var_166_39 = iter_166_1.id == "settings" and var_0_26
		local var_166_40 = iter_166_1.id == "exit" and var_0_27
		local var_166_41 = (var_166_38 or var_166_39 or var_166_40) and 2 or 1
		local var_166_42
		local var_166_43

		if var_166_38 then
			var_166_42 = var_0_25:getWidth()
			var_166_43 = var_0_25:getHeight()
		elseif var_166_39 then
			var_166_42 = var_0_26:getWidth()
			var_166_43 = var_0_26:getHeight()
		elseif var_166_40 then
			var_166_42 = var_0_27:getWidth()
			var_166_43 = var_0_27:getHeight()
		elseif var_0_24 then
			var_166_42 = var_0_24:getWidth()
			var_166_43 = var_0_24:getHeight()
		else
			var_166_42 = var_166_35 + 40
			var_166_43 = var_166_36 + 20
		end

		local var_166_44 = math.floor(var_166_0 / 2)
		local var_166_45 = math.floor(var_166_19 + (iter_166_0 - 1) * var_166_20 + var_166_25 / 2 + var_166_5)
		local var_166_46 = var_166_42 * var_166_37 * var_166_41
		local var_166_47 = var_166_43 * var_166_37 * var_166_41

		iter_166_1.rect = {
			x = var_166_44 - var_166_46 / 2,
			y = var_166_45 - var_166_47 / 2,
			w = var_166_46,
			h = var_166_47
		}

		local var_166_48 = var_0_4._ms().oldRowScale(iter_166_0)

		if var_166_48 < 0.02 then
			iter_166_1.rect = nil
		end

		love.graphics.push()
		love.graphics.translate(var_166_44, var_166_45)
		love.graphics.scale(1, math.max(0, var_166_48))
		love.graphics.translate(-var_166_44, -var_166_45)
		love.graphics.setColor(1, 1, 1, var_166_48 < 0.02 and 0 or var_166_3)

		if var_166_38 then
			love.graphics.draw(var_0_25, var_166_44, var_166_45, 0, var_166_37 * var_166_41, var_166_37 * var_166_41, math.floor(var_166_42 / 2), math.floor(var_166_43 / 2))
		elseif var_166_39 then
			love.graphics.draw(var_0_26, var_166_44, var_166_45, 0, var_166_37 * var_166_41, var_166_37 * var_166_41, math.floor(var_166_42 / 2), math.floor(var_166_43 / 2))
		elseif var_166_40 then
			love.graphics.draw(var_0_27, var_166_44, var_166_45, 0, var_166_37 * var_166_41, var_166_37 * var_166_41, math.floor(var_166_42 / 2), math.floor(var_166_43 / 2))
		elseif var_0_24 then
			love.graphics.draw(var_0_24, var_166_44, var_166_45, 0, var_166_37, var_166_37, math.floor(var_166_42 / 2), math.floor(var_166_43 / 2))

			local var_166_49 = var_166_37 * 1.1

			love.graphics.print(var_166_34, var_166_44, math.floor(var_166_45 - 2), 0, var_166_49, var_166_49, math.floor(var_166_35 / 2), math.floor(var_166_36 / 2))
		else
			local var_166_50 = var_166_37 * 1.1

			love.graphics.print(var_166_34, var_166_44, math.floor(var_166_45 - 2), 0, var_166_50, var_166_50, math.floor(var_166_35 / 2), math.floor(var_166_36 / 2))
		end

		love.graphics.pop()
	end

	var_0_4._ms().drawPanel(var_166_3)
	love.graphics.setColor(1, 1, 1, var_166_3)

	local var_166_51 = var_166_3 * (1 - var_0_4._ms().panelSwap())
	local var_166_52 = var_0_8 or var_0_7 or var_166_22

	love.graphics.setFont(var_166_52)

	var_0_4.upgradeRect = nil
	var_0_4.collectionRect = nil
	var_0_4.achievementRect = nil
	var_0_4.discordRect = nil

	local var_166_53
	local var_166_54
	local var_166_55 = require("src.ui.widgets").text_fit.upper
	local var_166_56 = var_166_55(var_0_2.getText("upgrade_title", var_166_23) or "")
	local var_166_57 = var_166_55(var_0_2.getText("menu_collection", var_166_23) or "")
	local var_166_58 = var_166_55(var_0_2.getText("menu_achievement", var_166_23) or "")
	local var_166_59 = 0
	local var_166_60 = 0

	if var_0_20 and var_0_14 then
		local var_166_61 = arg_166_0 and arg_166_0.mainMenuUpgradeButton or {}
		local var_166_62 = arg_166_0 and arg_166_0.mainMenuCollectionButton or {}
		local var_166_63 = arg_166_0 and arg_166_0.mainMenuAchievementButton or {}
		local var_166_64 = 1.1304347826086958
		local var_166_65 = var_166_52:getWidth(var_166_56) * (tonumber(var_166_61.labelScale) or 1.1)
		local var_166_66 = var_166_52:getWidth(var_166_57) * (tonumber(var_166_62.labelScale) or 1.1)
		local var_166_67 = var_0_20:getWidth() * (tonumber(var_166_61.iconScale) or tonumber(var_166_61.drawMul) or 1.5)
		local var_166_68 = var_0_14:getWidth() * (tonumber(var_166_62.iconScale) or tonumber(var_166_62.drawMul) or 1.5)
		local var_166_69 = (tonumber(var_166_62.offsetX) or 0) - (tonumber(var_166_62.gapFromUpgradePx) or 24) - (var_166_67 + var_166_68) / 2
		local var_166_70 = math.max(var_166_65 * var_166_64 + var_166_66, var_166_65 + var_166_66 * var_166_64) / 2 + 10

		var_166_59 = math.max(0, math.ceil(var_166_70 - var_166_69))

		if var_0_16 then
			local var_166_71 = var_166_52:getWidth(var_166_58) * (tonumber(var_166_63.labelScale) or 1.1)
			local var_166_72 = var_0_16:getWidth() * (tonumber(var_166_63.iconScale) or tonumber(var_166_63.drawMul) or 1.5)
			local var_166_73 = var_166_68 / 2 + (tonumber(var_166_63.gapFromCollectionPx) or 24) + var_166_72 / 2 + (tonumber(var_166_63.offsetX) or 0)
			local var_166_74 = math.max(var_166_66 * var_166_64 + var_166_71, var_166_66 + var_166_71 * var_166_64) / 2 + 10

			var_166_60 = math.max(0, math.ceil(var_166_74 - var_166_73))
		end

		local var_166_75 = math.max(var_166_59, var_0_16 and var_166_60 or 0)

		var_166_59, var_166_60 = var_166_75, var_166_75
	end

	if var_0_20 then
		local var_166_76 = arg_166_0 and arg_166_0.mainMenuUpgradeButton or {}
		local var_166_77 = tonumber(var_166_76.paddingRight)

		if var_166_77 == nil then
			var_166_77 = 40
		end

		local var_166_78 = tonumber(var_166_76.paddingBottom)

		if var_166_78 == nil then
			var_166_78 = var_166_77
		end

		local var_166_79 = math.floor((tonumber(var_166_76.offsetX) or 0) + 0.5)
		local var_166_80 = math.floor((tonumber(var_166_76.offsetY) or 0) + 0.5)
		local var_166_81 = tonumber(var_166_76.iconScale) or tonumber(var_166_76.drawMul) or 1.5
		local var_166_82, var_166_83 = var_0_20:getDimensions()
		local var_166_84 = var_166_82 * var_166_81
		local var_166_85 = math.floor(var_166_0 - var_166_77 - var_166_84 / 2 + var_166_79) - var_166_59
		local var_166_86 = math.floor(var_166_1 - var_166_78 - var_166_83 * var_166_81 / 2 + var_166_5 + var_166_80)

		var_166_53 = var_0_82(var_166_76, var_0_20, var_166_56, var_166_52, var_166_85, var_166_86)
		var_0_4.upgradeState = var_0_4.upgradeState or {
			scale = 1
		}
		var_0_4.upgradeRect = var_0_84(var_166_53, var_0_20, var_166_56, var_166_52, var_166_51, var_0_4.upgradeState.scale or 1, 0, false)
	end

	if var_0_18 then
		local var_166_87 = arg_166_0 and arg_166_0.mainMenuDiscordButton or {}
		local var_166_88 = tonumber(var_166_87.paddingLeft) or 26
		local var_166_89 = tonumber(var_166_87.paddingBottom) or 40
		local var_166_90 = tonumber(var_166_87.iconScale) or tonumber(var_166_87.drawMul) or 1.5
		local var_166_91, var_166_92 = var_0_18:getDimensions()
		local var_166_93 = var_0_2.getText("menu_discord", var_166_23) or "Discord"
		local var_166_94 = math.max(var_166_91 * var_166_90, var_166_52:getWidth(var_166_93) * (tonumber(var_166_87.labelScale) or 1.1))
		local var_166_95 = math.floor(var_166_88 + var_166_94 / 2 + (tonumber(var_166_87.offsetX) or 0))
		local var_166_96 = math.floor(var_166_1 - var_166_89 - var_166_92 * var_166_90 / 2 + var_166_5 + (tonumber(var_166_87.offsetY) or 0))
		local var_166_97 = var_0_82(var_166_87, var_0_18, var_166_93, var_166_52, var_166_95, var_166_96)

		var_0_4.discordState = var_0_4.discordState or {
			scale = 1
		}
		var_0_4.discordRect = var_0_84(var_166_97, var_0_18, var_166_93, var_166_52, var_166_51, var_0_4.discordState.scale or 1, 0, false)
	end

	if var_0_14 then
		local var_166_98 = arg_166_0 and arg_166_0.mainMenuCollectionButton or {}
		local var_166_99
		local var_166_100

		if not var_166_53 then
			local var_166_101 = tonumber(var_166_98.paddingRight) or 40
			local var_166_102 = tonumber(var_166_98.paddingBottom) or var_166_101
			local var_166_103 = tonumber(var_166_98.iconScale) or 1.5
			local var_166_104, var_166_105 = var_0_14:getDimensions()

			var_166_99 = math.floor(var_166_0 - var_166_101 - var_166_104 * var_166_103 / 2 + (tonumber(var_166_98.offsetX) or 0))
			var_166_100 = math.floor(var_166_1 - var_166_102 - var_166_105 * var_166_103 / 2 + var_166_5 + (tonumber(var_166_98.offsetY) or 0))
		else
			local var_166_106 = tonumber(var_166_98.gapFromUpgradePx) or 24
			local var_166_107 = tonumber(var_166_98.iconScale) or tonumber(var_166_98.drawMul) or 1.5
			local var_166_108 = var_0_14:getDimensions() * var_166_107

			var_166_99 = math.floor(var_166_53.iconScreenCx - var_166_53.idleIconW / 2 - var_166_106 - var_166_108 / 2 + (tonumber(var_166_98.offsetX) or 0)) + var_166_59
			var_166_100 = math.floor(var_166_53.iconScreenCy + (tonumber(var_166_98.offsetY) or 0))
		end

		var_166_54 = var_0_82(var_166_98, var_0_14, var_166_57, var_166_52, var_166_99, var_166_100)
		var_0_4.collectionState = var_0_4.collectionState or {
			scale = 1
		}

		local var_166_109 = 0

		if var_0_4.collectionShake then
			local var_166_110 = math.max(0.001, var_0_4.collectionShake.dur or 0.28)
			local var_166_111 = var_0_4.collectionShake.t or 0
			local var_166_112 = var_0_4.collectionShake.amp or 2.5
			local var_166_113 = var_0_4.collectionShake.freq or 58
			local var_166_114 = math.min(1, var_166_111 / var_166_110)

			var_166_109 = math.sin(var_166_111 * var_166_113) * var_166_112 * (1 - var_166_114)
		end

		local var_166_115 = var_0_14

		if var_0_15 and (var_0_4._collectionHovering or var_0_4.collectionState and var_0_4.collectionState.pressed) then
			var_166_115 = var_0_15
		end

		var_0_4.collectionRect = var_0_84(var_166_54, var_166_115, var_166_57, var_166_52, var_166_51, var_0_4.collectionState.scale or 1, var_166_109, var_0_4.collectionLocked == true)
	end

	if var_0_16 and var_166_54 then
		local var_166_116 = arg_166_0 and arg_166_0.mainMenuAchievementButton or {}
		local var_166_117 = tonumber(var_166_116.gapFromCollectionPx) or 24
		local var_166_118 = var_0_83(var_166_54, var_166_54.idleIconW, var_166_117, var_0_16, var_166_116) + var_166_60
		local var_166_119 = math.floor(var_166_54.iconScreenCy + (tonumber(var_166_116.offsetY) or 0))
		local var_166_120 = var_0_82(var_166_116, var_0_16, var_166_58, var_166_52, var_166_118, var_166_119)

		var_0_4.achievementState = var_0_4.achievementState or {
			scale = 1
		}

		local var_166_121 = 0

		if var_0_4.achievementShake then
			local var_166_122 = math.max(0.001, var_0_4.achievementShake.dur or 0.28)
			local var_166_123 = var_0_4.achievementShake.t or 0
			local var_166_124 = var_0_4.achievementShake.amp or 2.5
			local var_166_125 = var_0_4.achievementShake.freq or 58
			local var_166_126 = math.min(1, var_166_123 / var_166_122)

			var_166_121 = math.sin(var_166_123 * var_166_125) * var_166_124 * (1 - var_166_126)
		end

		local var_166_127 = var_0_16

		if var_0_17 and (var_0_4._achievementHovering or var_0_4.achievementState and var_0_4.achievementState.pressed) then
			var_166_127 = var_0_17
		end

		var_0_4.achievementRect = var_0_84(var_166_120, var_166_127, var_166_58, var_166_52, var_166_51, var_0_4.achievementState.scale or 1, var_166_121, var_0_4.achievementLocked == true)
	end

	if var_0_4.collectionLocked then
		var_0_132(arg_166_0, var_166_0, var_166_1, var_166_51, var_166_23, var_0_4.collectionRect, arg_166_0 and arg_166_0.mainMenuCollectionButton, var_0_4._collectionHintAlpha, var_0_4.collectionNeedsUpgrade and "menu_collection_upgrade_hint" or "menu_collection_locked_hint")
	end

	if var_0_4.achievementLocked then
		var_0_132(arg_166_0, var_166_0, var_166_1, var_166_51, var_166_23, var_0_4.achievementRect, arg_166_0 and arg_166_0.mainMenuAchievementButton, var_0_4._achievementHintAlpha, "menu_achievement_locked_hint")
	end

	var_0_153(arg_166_0, var_166_0, var_166_1, var_166_3)
	var_0_151(arg_166_0)
	var_0_4._drawEndlessMedalHints(arg_166_0)
	var_0_4._ms().draw(arg_166_0)

	if var_0_4.collection.isOpen() then
		var_0_4.collection.draw(arg_166_0, 1 - (var_0_4._menuFadeAlpha or 0))
	end

	local var_166_128 = package.loaded["src.ui.ranking"]

	if var_166_128 and var_166_128.isOpen() then
		var_166_128.draw()
	end

	local var_166_129 = package.loaded["src.ui.achievements"]

	if var_166_129 and var_166_129.isOpen() then
		var_166_129.draw()
	end
end

	if not var_0_4._portCreditFont then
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

function var_0_4.drawMessageWindow(arg_167_0, arg_167_1, arg_167_2, arg_167_3, arg_167_4)
	if not arg_167_0 then
		return
	end

	local var_167_0 = arg_167_4 or 1

	arg_167_1 = math.floor(arg_167_1 + 0.5)
	arg_167_2 = math.floor(arg_167_2 + 0.5)

	local var_167_1 = (arg_167_3 and arg_167_3.restartConfirm or {}).shadow or {}

	if var_167_1.enabled ~= false then
		local var_167_2 = math.floor((var_167_1.offsetX or 5) + 0.5)
		local var_167_3 = math.floor((var_167_1.offsetY or 5) + 0.5)
		local var_167_4 = var_167_1.color or {
			0,
			0,
			0,
			0.55
		}

		love.graphics.setColor(var_167_4[1] or 0, var_167_4[2] or 0, var_167_4[3] or 0, (var_167_4[4] or 0.55) * var_167_0)
		love.graphics.draw(arg_167_0, arg_167_1 + var_167_2, arg_167_2 + var_167_3)
	end

	love.graphics.setColor(1, 1, 1, var_167_0)
	love.graphics.draw(arg_167_0, arg_167_1, arg_167_2)
end

function var_0_4.drawExitConfirm(arg_168_0, arg_168_1)
	if not var_0_4.exitConfirm.active then
		return
	end

	local var_168_0 = arg_168_1 and arg_168_1.ui and arg_168_1.ui.messageWindow

	if not var_168_0 then
		return
	end

	local var_168_1 = var_0_4.exitConfirm
	local var_168_2 = arg_168_0 and arg_168_0.restartConfirm or {}
	local var_168_3 = arg_168_0.virtual.W
	local var_168_4 = arg_168_0.virtual.H
	local var_168_5 = var_168_0:getWidth()
	local var_168_6 = var_168_0:getHeight()
	local var_168_7 = var_168_2.centerY or math.floor(var_168_4 * (var_168_2.centerFracY or 0.5) + 0.5)
	local var_168_8 = var_168_2.boardOffsetY or 0

	var_168_1.targetY = math.floor(var_168_7 - var_168_6 * 0.5 + var_168_8 + 0.5)

	local var_168_9 = var_168_2.centerX or math.floor(var_168_3 * (var_168_2.centerFracX or 0.5) + 0.5)
	local var_168_10 = var_168_2.boardOffsetX or 0
	local var_168_11 = math.floor(var_168_9 - var_168_5 * 0.5 + var_168_10 + 0.5)
	local var_168_12 = math.floor(var_168_1.y + 0.5)

	var_0_4.drawMessageWindow(var_168_0, var_168_11, var_168_12, arg_168_0, 1)

	local var_168_13 = var_168_2.font or arg_168_0.coreMessage and arg_168_0.coreMessage.font or arg_168_0.font or love.graphics.getFont()

	love.graphics.setFont(var_168_13)

	local var_168_14 = arg_168_0 and arg_168_0.menuSettings and arg_168_0.menuSettings.language or "ko"
	local var_168_15 = var_168_1.prompt or var_0_2.getText("menu_exit_confirm", var_168_14)
	local var_168_16 = var_168_13:getWidth(var_168_15)
	local var_168_17 = var_168_13:getHeight()
	local var_168_18 = var_168_2.prompt or {}
	local var_168_19 = math.floor((var_168_3 - var_168_16) * 0.5 + (var_168_18.offsetX or 0) + 0.5)
	local var_168_20 = var_168_12 + math.max(var_168_18.topPadMinPx or 16, math.floor(var_168_6 * (var_168_18.yFrac or 0.24))) + (var_168_18.offsetY or 0)
	local var_168_21 = var_168_18.color or {
		0.898,
		0.886,
		0.941,
		1
	}

	love.graphics.setColor(var_168_21)
	love.graphics.print(var_168_15, var_168_19, var_168_20)

	local var_168_22 = var_0_2.getText("menu_yes", var_168_14)
	local var_168_23 = var_0_2.getText("menu_no", var_168_14)
	local var_168_24 = var_168_13:getWidth(var_168_22)
	local var_168_25 = var_168_13:getWidth(var_168_23)
	local var_168_26 = var_168_17
	local var_168_27 = var_168_2.hitPad and var_168_2.hitPad.x or 12
	local var_168_28 = var_168_2.hitPad and var_168_2.hitPad.y or 6
	local var_168_29 = var_168_2.yes or {}
	local var_168_30 = var_168_2.no or {}
	local var_168_31 = var_168_12 + var_168_6 - var_168_26 - math.max(var_168_2.bottomPadMinPx or 10, math.floor(var_168_6 * (var_168_29.yFracFromBottom or 0.1)))
	local var_168_32 = math.max(var_168_2.sidePadMinPx or 10, math.floor(var_168_5 * (var_168_29.xFrac or 0.06)))
	local var_168_33 = math.max(var_168_2.sidePadMinPx or 10, math.floor(var_168_5 * (var_168_30.xFrac or 0.06)))
	local var_168_34 = var_168_11 + var_168_32 + (var_168_29.offsetX or 0)
	local var_168_35 = var_168_11 + var_168_5 - var_168_33 - var_168_25 + (var_168_30.offsetX or 0)
	local var_168_36 = var_168_31 + (var_168_29.offsetY or 0)
	local var_168_37 = var_168_31 + (var_168_30.offsetY or 0)
	local var_168_38 = var_168_29.color or {
		0.949,
		0.902,
		0.788,
		1
	}
	local var_168_39 = var_168_30.color or {
		0.949,
		0.902,
		0.788,
		1
	}

	love.graphics.setColor(var_168_38)
	love.graphics.print(var_168_22, var_168_34, var_168_36)
	love.graphics.setColor(var_168_39)
	love.graphics.print(var_168_23, var_168_35, var_168_37)

	var_168_1.rectYes = {
		x = var_168_34 - var_168_27,
		y = var_168_36 - var_168_28,
		w = var_168_24 + var_168_27 * 2,
		h = var_168_26 + var_168_28 * 2
	}
	var_168_1.rectNo = {
		x = var_168_35 - var_168_27,
		y = var_168_37 - var_168_28,
		w = var_168_25 + var_168_27 * 2,
		h = var_168_26 + var_168_28 * 2
	}

	local var_168_40 = var_168_2.hoverUnderline

	if var_168_40 and var_168_40.enabled ~= false and not var_168_1.leaving then
		local var_168_41 = arg_168_0 and arg_168_0.battle and arg_168_0.battle.unitScale or 1
		local var_168_42 = math.max(1, math.floor((var_168_40.thicknessSourcePx or 1) * var_168_41 + 0.5))
		local var_168_43 = var_168_40.gapPx or 2
		local var_168_44 = var_168_40.padX or 0

		love.graphics.setColor(var_168_40.color or {
			0.9490196078431372,
			0.6509803921568628,
			0.3686274509803922,
			1
		})

		if var_168_1.ulYesProg and var_168_1.ulYesProg > 0 then
			local var_168_45 = var_168_34 - var_168_27 - var_168_44
			local var_168_46 = var_168_24 + var_168_27 * 2 + var_168_44 * 2
			local var_168_47 = math.max(1, math.floor(var_168_46 * var_168_1.ulYesProg + 0.5))
			local var_168_48 = var_168_36 + var_168_26 + var_168_43

			love.graphics.rectangle("fill", math.floor(var_168_45 + 0.5), math.floor(var_168_48 + 0.5), var_168_47, var_168_42)
		end

		if var_168_1.ulNoProg and var_168_1.ulNoProg > 0 then
			local var_168_49 = var_168_35 - var_168_27 - var_168_44
			local var_168_50 = var_168_25 + var_168_27 * 2 + var_168_44 * 2
			local var_168_51 = math.max(1, math.floor(var_168_50 * var_168_1.ulNoProg + 0.5))
			local var_168_52 = var_168_36 + var_168_26 + var_168_43

			love.graphics.rectangle("fill", math.floor(var_168_49 + 0.5), math.floor(var_168_52 + 0.5), var_168_51, var_168_42)
		end
	end

	love.graphics.setColor(1, 1, 1, 1)
end

function var_0_4.mousepressed(arg_169_0, arg_169_1, arg_169_2)
	local var_169_0 = package.loaded["src.ui.ranking"]

	if var_169_0 and var_169_0.isOpen() then
		var_169_0.mousepressed(arg_169_0, arg_169_1, arg_169_2)

		return nil
	end

	local var_169_1 = package.loaded["src.ui.achievements"]

	if var_169_1 and var_169_1.isOpen() then
		var_169_1.mousepressed(arg_169_0, arg_169_1, arg_169_2)

		return nil
	end

	if var_0_4.collection.isOpen() then
		var_0_4.collection.mousepressed(arg_169_0, arg_169_1, arg_169_2)

		return nil
	end

	if var_0_4.isModeSelectOpen() then
		var_0_4._ms().mousepressed(arg_169_0, arg_169_1, arg_169_2)

		return nil
	end

	if arg_169_2 == 2 and var_0_4.stageSelect and var_0_4.stageSelect.active and var_0_4.stageSelect.machineActive and require("src.ui.flow").machine_select.mousepressed(arg_169_0, arg_169_1, arg_169_2) then
		return nil
	end

	if arg_169_2 == 1 then
		if var_0_4.stageSelect and var_0_4.stageSelect.active then
			local var_169_2 = var_0_4.stageSelect

			if var_169_2.showDebugUnlockPanel then
				local var_169_3 = 500
				local var_169_4 = 50
				local var_169_5 = (var_0_5.virtual.W - var_169_3) * 0.5
				local var_169_6 = 20
				local var_169_7 = 200
				local var_169_8 = 34
				local var_169_9 = 40
				local var_169_10 = var_169_6 + (var_169_4 - var_169_8) * 0.5
				local var_169_11 = var_169_5 + (var_169_3 - (var_169_7 * 2 + var_169_9)) * 0.5
				local var_169_12 = var_169_11 + var_169_7 + var_169_9

				if var_169_2.diffActive and var_169_2.debugPresetButtons then
					for iter_169_0, iter_169_1 in ipairs(var_169_2.debugPresetButtons) do
						if arg_169_0 >= iter_169_1.x and arg_169_0 <= iter_169_1.x + iter_169_1.w and arg_169_1 >= iter_169_1.y and arg_169_1 <= iter_169_1.y + iter_169_1.h then
							var_0_4.applyDevUpgradePreset(var_169_2.selectedStage or 1, iter_169_1.mode)

							if var_0_30 then
								if var_0_30:isPlaying() then
									var_0_30:stop()
								end

								var_0_30:play()
							end

							return nil
						end
					end
				end

				if var_169_2.debugMedalButtons then
					for iter_169_2, iter_169_3 in ipairs(var_169_2.debugMedalButtons) do
						if arg_169_0 >= iter_169_3.x and arg_169_0 <= iter_169_3.x + iter_169_3.w and arg_169_1 >= iter_169_3.y and arg_169_1 <= iter_169_3.y + iter_169_3.h then
							if var_0_4.toggleDifficultyCleared then
								var_0_4.toggleDifficultyCleared(iter_169_3.stageKey or var_169_2.selectedStage or 1, iter_169_3.diffKey or 1)
							end

							if var_0_30 then
								if var_0_30:isPlaying() then
									var_0_30:stop()
								end

								var_0_30:play()
							end

							return nil
						end
					end
				end

				if not var_169_2.diffActive then
					if var_169_11 <= arg_169_0 and arg_169_0 <= var_169_11 + var_169_7 and var_169_10 <= arg_169_1 and arg_169_1 <= var_169_10 + var_169_8 then
						var_169_2.unlockedStages = var_169_2.unlockedStages or {
							true,
							false,
							false
						}
						var_169_2.unlockedStages[2] = not var_169_2.unlockedStages[2]

						if var_0_30 then
							if var_0_30:isPlaying() then
								var_0_30:stop()
							end

							var_0_30:play()
						end

						return nil
					end

					if var_169_12 <= arg_169_0 and arg_169_0 <= var_169_12 + var_169_7 and var_169_10 <= arg_169_1 and arg_169_1 <= var_169_10 + var_169_8 then
						var_169_2.unlockedStages = var_169_2.unlockedStages or {
							true,
							false,
							false
						}
						var_169_2.unlockedStages[3] = not var_169_2.unlockedStages[3]

						if var_0_30 then
							if var_0_30:isPlaying() then
								var_0_30:stop()
							end

							var_0_30:play()
						end

						return nil
					end
				else
					if var_169_11 <= arg_169_0 and arg_169_0 <= var_169_11 + var_169_7 and var_169_10 <= arg_169_1 and arg_169_1 <= var_169_10 + var_169_8 then
						var_169_2.unlockedDifficulties = var_169_2.unlockedDifficulties or {
							{
								true,
								false,
								false
							},
							{
								true,
								false,
								false
							},
							{
								true,
								false,
								false
							}
						}

						local var_169_13 = var_169_2.selectedStage or 1

						var_169_2.unlockedDifficulties[var_169_13] = var_169_2.unlockedDifficulties[var_169_13] or {
							true,
							false,
							false
						}
						var_169_2.unlockedDifficulties[var_169_13][2] = not var_169_2.unlockedDifficulties[var_169_13][2]

						if var_0_30 then
							if var_0_30:isPlaying() then
								var_0_30:stop()
							end

							var_0_30:play()
						end

						return nil
					end

					if var_169_12 <= arg_169_0 and arg_169_0 <= var_169_12 + var_169_7 and var_169_10 <= arg_169_1 and arg_169_1 <= var_169_10 + var_169_8 then
						var_169_2.unlockedDifficulties = var_169_2.unlockedDifficulties or {
							{
								true,
								false,
								false
							},
							{
								true,
								false,
								false
							},
							{
								true,
								false,
								false
							}
						}

						local var_169_14 = var_169_2.selectedStage or 1

						var_169_2.unlockedDifficulties[var_169_14] = var_169_2.unlockedDifficulties[var_169_14] or {
							true,
							false,
							false
						}
						var_169_2.unlockedDifficulties[var_169_14][3] = not var_169_2.unlockedDifficulties[var_169_14][3]

						if var_0_30 then
							if var_0_30:isPlaying() then
								var_0_30:stop()
							end

							var_0_30:play()
						end

						return nil
					end
				end
			end

			if var_169_2.machineActive and require("src.ui.flow").machine_select.mousepressed(arg_169_0, arg_169_1, arg_169_2) then
				return nil
			end

			if var_169_2.diffActive then
				local var_169_15 = var_169_2.saveSlotRect

				if var_0_4.getRunSave(var_169_2.selectedStage) and var_169_15 and arg_169_0 >= var_169_15.x and arg_169_0 <= var_169_15.x + var_169_15.w and arg_169_1 >= var_169_15.y and arg_169_1 <= var_169_15.y + var_169_15.h then
					var_169_2.saveSlotPressed = true

					return nil
				end

				if var_169_2.diffRects then
					for iter_169_4, iter_169_5 in ipairs(var_169_2.diffRects) do
						local var_169_16, var_169_17 = var_0_4._diffCard(iter_169_4)

						if iter_169_5.hidden then
							-- block empty
						elseif var_169_17 then
							if var_0_102(var_169_17, arg_169_0, arg_169_1, iter_169_5.x, iter_169_5.y, iter_169_5.s or 1, 3, 0.05) then
								var_169_2.diffPressedIdx = iter_169_4

								return nil
							end
						elseif arg_169_0 >= iter_169_5.x and arg_169_0 <= iter_169_5.x + iter_169_5.w and arg_169_1 >= iter_169_5.y and arg_169_1 <= iter_169_5.y + iter_169_5.h then
							var_169_2.diffPressedIdx = iter_169_4

							return nil
						end
					end
				end
			end

			var_169_2.pressedIndex = nil

			if require("src.ui.ranking").menuCrownPress(arg_169_0, arg_169_1) then
				return nil
			end

			if require("src.ui.ranking").menuPlacePress(arg_169_0, arg_169_1) then
				return nil
			end

			if var_169_2.back and var_169_2.back.rect then
				local var_169_18 = var_169_2.back.rect

				if arg_169_0 >= var_169_18.x and arg_169_0 <= var_169_18.x + var_169_18.w and arg_169_1 >= var_169_18.y and arg_169_1 <= var_169_18.y + var_169_18.h then
					var_169_2.back.pressed = true

					return nil
				end
			end

			if not var_169_2.diffActive and var_169_2.pageArrow and var_169_2.pageArrow.rect and (var_169_2.pageSlideT or 0) <= 0 then
				local var_169_19 = var_169_2.pageArrow.rect

				if arg_169_0 >= var_169_19.x and arg_169_0 <= var_169_19.x + var_169_19.w and arg_169_1 >= var_169_19.y and arg_169_1 <= var_169_19.y + var_169_19.h then
					var_169_2.pagePressed = var_0_107(var_169_2)

					return nil
				end
			end

			if var_169_2.stageRects and (var_169_2.pageSlideT or 0) <= 0 then
				for iter_169_6, iter_169_7 in ipairs(var_169_2.stageRects) do
					local var_169_20 = iter_169_6 == 1 and var_0_43 or var_0_44

					if var_169_20 then
						local var_169_21 = var_0_102(var_169_20, arg_169_0, arg_169_1, iter_169_7.x, iter_169_7.y, iter_169_7.s or 1, 3, 0.05)

						if not var_169_21 and iter_169_7.stageArtData and iter_169_7.stageArtX and iter_169_7.stageArtY then
							var_169_21 = var_0_102(iter_169_7.stageArtData, arg_169_0, arg_169_1, iter_169_7.stageArtX, iter_169_7.stageArtY, iter_169_7.s or 1, 3, 0.05)
						end

						if var_169_21 then
							var_169_2.pressedIndex = iter_169_6

							return nil
						end
					elseif arg_169_0 >= iter_169_7.x and arg_169_0 <= iter_169_7.x + iter_169_7.w and arg_169_1 >= iter_169_7.y and arg_169_1 <= iter_169_7.y + iter_169_7.h then
						var_169_2.pressedIndex = iter_169_6

						return nil
					end
				end
			end

			return nil
		end

		if var_0_4.exitConfirm.active then
			local var_169_22 = var_0_4.exitConfirm

			if var_169_22.rectYes and arg_169_0 >= var_169_22.rectYes.x and arg_169_0 <= var_169_22.rectYes.x + var_169_22.rectYes.w and arg_169_1 >= var_169_22.rectYes.y and arg_169_1 <= var_169_22.rectYes.y + var_169_22.rectYes.h then
				local var_169_23 = var_169_22.action or "exit"

				var_169_22.active = false
				var_169_22.leaving = false

				return var_169_23
			elseif var_169_22.rectNo and arg_169_0 >= var_169_22.rectNo.x and arg_169_0 <= var_169_22.rectNo.x + var_169_22.rectNo.w and arg_169_1 >= var_169_22.rectNo.y and arg_169_1 <= var_169_22.rectNo.y + var_169_22.rectNo.h then
				var_169_22.leaving = true

				return nil
			end

			return nil
		end

		if var_0_4.inputCooldown and var_0_4.inputCooldown > 0 then
			return nil
		end

		if var_0_4.discordRect then
			local var_169_24 = var_0_4.discordRect

			if arg_169_0 >= var_169_24.x and arg_169_0 <= var_169_24.x + var_169_24.w and arg_169_1 >= var_169_24.y and arg_169_1 <= var_169_24.y + var_169_24.h then
				var_0_4.discordState = var_0_4.discordState or {}
				var_0_4.discordState.pressed = true

				if var_0_30 then
					if var_0_30:isPlaying() then
						var_0_30:stop()
					end

					var_0_30:play()
				end

				if love.system and love.system.openURL then
					pcall(love.system.openURL, var_0_79)
				end

				var_0_4.inputCooldown = var_0_131

				return nil
			end
		end

		if var_0_4.collectionRect then
			local var_169_25 = var_0_4.collectionRect

			if arg_169_0 >= var_169_25.x and arg_169_0 <= var_169_25.x + var_169_25.w and arg_169_1 >= var_169_25.y and arg_169_1 <= var_169_25.y + var_169_25.h then
				var_0_4.collectionState = var_0_4.collectionState or {}
				var_0_4.collectionState.pressed = true

				return nil
			end
		end

		if var_0_4.achievementRect then
			local var_169_26 = var_0_4.achievementRect

			if arg_169_0 >= var_169_26.x and arg_169_0 <= var_169_26.x + var_169_26.w and arg_169_1 >= var_169_26.y and arg_169_1 <= var_169_26.y + var_169_26.h then
				var_0_4.achievementState = var_0_4.achievementState or {}
				var_0_4.achievementState.pressed = true

				return nil
			end
		end

		if var_0_4.upgradeRect then
			local var_169_27 = var_0_4.upgradeRect

			if arg_169_0 >= var_169_27.x and arg_169_0 <= var_169_27.x + var_169_27.w and arg_169_1 >= var_169_27.y and arg_169_1 <= var_169_27.y + var_169_27.h then
				var_0_4.upgradeState = var_0_4.upgradeState or {}
				var_0_4.upgradeState.pressed = true

				return nil
			end
		end

		local var_169_28 = var_0_81(var_0_4.buttons, arg_169_0, arg_169_1)

		if var_169_28 then
			local var_169_29 = var_0_4.buttons[var_169_28]

			if var_169_29.rect then
				var_169_29.pressed = true

				return nil
			end
		end
	end

	return nil
end

function var_0_4.mousereleased(arg_170_0, arg_170_1, arg_170_2)
	local var_170_0 = package.loaded["src.ui.ranking"]

	if var_170_0 and var_170_0.isOpen() then
		var_170_0.mousereleased(arg_170_0, arg_170_1, arg_170_2)

		return nil
	end

	local var_170_1 = package.loaded["src.ui.achievements"]

	if var_170_1 and var_170_1.isOpen() then
		var_170_1.mousereleased(arg_170_0, arg_170_1, arg_170_2)

		return nil
	end

	if var_0_4.collection.isOpen() then
		var_0_4.collection.mousereleased(arg_170_0, arg_170_1, arg_170_2)

		return nil
	end

	if var_0_4.isModeSelectOpen() then
		if var_0_4._ms().mousereleased(arg_170_0, arg_170_1, arg_170_2) == "back" then
			var_0_4.closeModeSelect()
		end

		return nil
	end

	if arg_170_2 == 1 then
		if var_0_4.stageSelect and var_0_4.stageSelect.active then
			local var_170_2 = var_0_4.stageSelect
			local var_170_3 = var_0_5 and var_0_5.virtual and var_0_5.virtual.H or 720

			if var_170_2.diffActive and var_170_2.saveSlotPressed then
				var_170_2.saveSlotPressed = false

				local var_170_4 = var_0_4.getRunSave(var_170_2.selectedStage)
				local var_170_5 = var_170_2.saveSlotRect

				if var_170_4 and var_170_5 and arg_170_0 >= var_170_5.x and arg_170_0 <= var_170_5.x + var_170_5.w and arg_170_1 >= var_170_5.y and arg_170_1 <= var_170_5.y + var_170_5.h then
					var_170_2.saveSlotClickFeedback = 0.12

					if var_0_30 then
						if var_0_30:isPlaying() then
							var_0_30:stop()
						end

						var_0_30:play()
					end

					local var_170_6 = var_170_2.selectedStage or var_170_4.stage or 1

					if var_170_2.newStages then
						var_170_2.newStages[var_170_6] = nil
					end

					return {
						type = "continue",
						stage = var_170_6,
						difficulty = var_170_4.difficulty or 1,
						endless = var_0_4.isEndlessWindow() or nil
					}
				end
			end

			if var_170_2.machineActive and require("src.ui.flow").machine_select.mousereleased(arg_170_0, arg_170_1, arg_170_2) then
				return nil
			end

			if var_170_2.diffActive and var_170_2.diffPressedIdx then
				local var_170_7 = var_170_2.diffPressedIdx
				local var_170_8 = var_170_2.diffRects and var_170_2.diffRects[var_170_7]

				var_170_2.diffPressedIdx = nil

				local var_170_9 = false

				if var_170_8 and not var_170_8.hidden then
					local var_170_10, var_170_11 = var_0_4._diffCard(var_170_7)

					if not var_170_11 then
						var_170_9 = arg_170_0 >= var_170_8.x and arg_170_0 <= var_170_8.x + var_170_8.w and arg_170_1 >= var_170_8.y and arg_170_1 <= var_170_8.y + var_170_8.h
					else
						var_170_9 = var_0_102(var_170_11, arg_170_0, arg_170_1, var_170_8.x, var_170_8.y, var_170_8.s or 1, 3, 0.05)
					end
				end

				if var_170_9 then
					local var_170_12 = var_0_4.isEndlessWindow()

					if not var_170_12 and not var_0_136(var_170_2.selectedStage, var_170_7) then
						var_170_2.diffShakeFeedbacks = var_170_2.diffShakeFeedbacks or {}
						var_170_2.diffShakeFeedbacks[var_170_7] = 0.28

						if var_0_29 then
							if var_0_29:isPlaying() then
								var_0_29:stop()
							end

							if not Controller or not Controller.muteHover or not Controller.muteHover() then
								var_0_29:play()
							end
						end
					else
						if var_0_30 then
							if var_0_30:isPlaying() then
								var_0_30:stop()
							end

							var_0_30:play()
						end

						local var_170_13 = var_170_2.selectedStage or 1
						local var_170_14 = 1

						if var_170_7 == 1 then
							var_170_14 = 1
						elseif var_170_7 == 2 then
							var_170_14 = 2
						elseif var_170_7 == 3 then
							var_170_14 = 3
						end

						if var_170_12 then
							var_170_14 = require("src.game.endless").DIFFICULTY
						end

						if var_0_4._openMachineSelect(var_170_2, var_170_13, var_170_14) then
							return nil
						end

						if var_170_2.newStages then
							var_170_2.newStages[var_170_13] = nil
						end

						return {
							type = "play",
							stage = var_170_13,
							difficulty = var_170_14,
							endless = var_170_12 or nil
						}
					end
				end
			end

			if require("src.ui.ranking").menuCrownRelease(arg_170_0, arg_170_1, var_170_2.selectedStage) then
				return nil
			end

			if require("src.ui.ranking").menuPlaceRelease(arg_170_0, arg_170_1) then
				return nil
			end

			if var_170_2.back and var_170_2.back.pressed then
				var_170_2.back.pressed = false

				if var_170_2.back.rect then
					local var_170_15 = var_170_2.back.rect

					if arg_170_0 >= var_170_15.x and arg_170_0 <= var_170_15.x + var_170_15.w and arg_170_1 >= var_170_15.y and arg_170_1 <= var_170_15.y + var_170_15.h then
						if var_0_30 then
							if var_0_30:isPlaying() then
								var_0_30:stop()
							end

							var_0_30:play()
						end

						if var_170_2.machineActive then
							var_0_4._closeMachineSelect()
						elseif var_170_2.diffActive then
							if var_0_37[math.floor(tonumber(var_170_2.selectedStage or 0) or 0)] then
								var_0_98(var_0_5 and var_0_5.stageSelectOverlay and var_0_5.stageSelectOverlay.difficultyTitle or nil)
							end

							var_170_2.diffActive = false
							var_170_2.diffTargetY = var_170_3
							var_170_2.diffClosing = true
						else
							var_0_121(var_0_5)
						end

						return nil
					end
				end
			end

			if var_170_2.pagePressed then
				local var_170_16 = var_170_2.pagePressed

				var_170_2.pagePressed = nil

				local var_170_17 = var_170_2.pageArrow and var_170_2.pageArrow.rect

				if not var_170_2.diffActive and var_170_17 and arg_170_0 >= var_170_17.x and arg_170_0 <= var_170_17.x + var_170_17.w and arg_170_1 >= var_170_17.y and arg_170_1 <= var_170_17.y + var_170_17.h then
					if var_0_30 then
						if var_0_30:isPlaying() then
							var_0_30:stop()
						end

						var_0_30:play()
					end

					var_0_116(var_170_2, var_170_16 == 1 and 2 or 1)

					return nil
				end
			end

			if var_170_2.pressedIndex and var_170_2.stageRects and var_170_2.stageRects[var_170_2.pressedIndex] and (var_170_2.pageSlideT or 0) <= 0 then
				local var_170_18 = var_170_2.pressedIndex
				local var_170_19 = var_170_2.stageRects[var_170_18]
				local var_170_20 = var_170_19.stageKey or var_0_108(var_170_2, var_170_18)

				var_170_2.pressedIndex = nil

				local var_170_21 = var_170_18 == 1 and var_0_43 or var_0_44
				local var_170_22 = false

				if var_170_21 then
					var_170_22 = var_0_102(var_170_21, arg_170_0, arg_170_1, var_170_19.x, var_170_19.y, var_170_19.s or 1, 3, 0.05)

					if not var_170_22 and var_170_19.stageArtData and var_170_19.stageArtX and var_170_19.stageArtY then
						var_170_22 = var_0_102(var_170_19.stageArtData, arg_170_0, arg_170_1, var_170_19.stageArtX, var_170_19.stageArtY, var_170_19.s or 1, 3, 0.05)
					end
				else
					var_170_22 = arg_170_0 >= var_170_19.x and arg_170_0 <= var_170_19.x + var_170_19.w and arg_170_1 >= var_170_19.y and arg_170_1 <= var_170_19.y + var_170_19.h
				end

				if var_170_22 then
					if not var_0_106(var_170_20) then
						var_170_2.shakeFeedbacks = var_170_2.shakeFeedbacks or {}
						var_170_2.shakeFeedbacks[var_170_18] = 0.28

						if var_0_29 then
							if var_0_29:isPlaying() then
								var_0_29:stop()
							end

							if not Controller or not Controller.muteHover or not Controller.muteHover() then
								var_0_29:play()
							end
						end
					else
						var_170_2.clickFeedbacks = var_170_2.clickFeedbacks or {}
						var_170_2.clickFeedbacks[var_170_18] = 0.15

						if var_0_30 then
							if var_0_30:isPlaying() then
								var_0_30:stop()
							end

							var_0_30:play()
						end

						var_170_2.selectedStage = var_170_20
						var_170_2.targetY = -var_170_3
						var_170_2.diffActive = true
						var_170_2.diffTargetY = 0
						var_170_2.diffClosing = false
						var_170_2.diffTimers = {
							0,
							0,
							0
						}
						var_170_2.diffAppearProg = {
							0,
							0,
							0
						}
						var_170_2.saveSlotAppearTimer = 0
						var_170_2.saveSlotAppearProg = 0

						var_0_97(var_0_5 and var_0_5.stageSelectOverlay and var_0_5.stageSelectOverlay.difficultyTitle or nil)
					end
				end
			end

			if not var_170_2.diffActive and var_170_2.stageRects and var_170_2.hoveredIndex and var_170_2.stageRects[var_170_2.hoveredIndex] and (var_170_2.pageSlideT or 0) <= 0 then
				local var_170_23 = var_170_2.hoveredIndex
				local var_170_24 = var_170_2.stageRects[var_170_23]
				local var_170_25 = var_170_24.stageKey or var_0_108(var_170_2, var_170_23)
				local var_170_26 = false
				local var_170_27 = var_170_23 == 1 and var_0_43 or var_0_44

				if var_170_27 then
					var_170_26 = var_0_102(var_170_27, arg_170_0, arg_170_1, var_170_24.x, var_170_24.y, var_170_24.s or 1, 3, 0.05)
				end

				if not var_170_26 and var_170_24.stageArtData and var_170_24.stageArtX and var_170_24.stageArtY then
					var_170_26 = var_0_102(var_170_24.stageArtData, arg_170_0, arg_170_1, var_170_24.stageArtX, var_170_24.stageArtY, var_170_24.s or 1, 3, 0.05)
				end

				if var_170_26 then
					if var_0_106(var_170_25) then
						if var_0_30 then
							if var_0_30:isPlaying() then
								var_0_30:stop()
							end

							var_0_30:play()
						end

						var_170_2.selectedStage = var_170_25
						var_170_2.targetY = -var_170_3
						var_170_2.diffActive = true
						var_170_2.diffTargetY = 0
						var_170_2.diffClosing = false
						var_170_2.diffTimers = {
							0,
							0,
							0
						}
						var_170_2.diffAppearProg = {
							0,
							0,
							0
						}
						var_170_2.saveSlotAppearTimer = 0
						var_170_2.saveSlotAppearProg = 0

						var_0_97(var_0_5 and var_0_5.stageSelectOverlay and var_0_5.stageSelectOverlay.difficultyTitle or nil)
					else
						var_170_2.shakeFeedbacks = var_170_2.shakeFeedbacks or {}
						var_170_2.shakeFeedbacks[var_170_23] = 0.28

						if var_0_29 then
							if var_0_29:isPlaying() then
								var_0_29:stop()
							end

							if not Controller or not Controller.muteHover or not Controller.muteHover() then
								var_0_29:play()
							end
						end
					end
				end
			end

			var_170_2.pressedIndex = nil

			return nil
		end

		if not var_0_4.exitConfirm.active and var_0_4.inputCooldown and var_0_4.inputCooldown > 0 then
			if var_0_4.upgradeState then
				var_0_4.upgradeState.pressed = false
			end

			if var_0_4.collectionState then
				var_0_4.collectionState.pressed = false
			end

			if var_0_4.achievementState then
				var_0_4.achievementState.pressed = false
			end

			if var_0_4.discordState then
				var_0_4.discordState.pressed = false
			end

			for iter_170_0, iter_170_1 in ipairs(var_0_4.buttons) do
				iter_170_1.pressed = false
			end

			return nil
		end

		if var_0_4.collectionState and var_0_4.collectionState.pressed then
			var_0_4.collectionState.pressed = false

			if var_0_4.collectionRect then
				local var_170_28 = var_0_4.collectionRect

				if arg_170_0 >= var_170_28.x and arg_170_0 <= var_170_28.x + var_170_28.w and arg_170_1 >= var_170_28.y and arg_170_1 <= var_170_28.y + var_170_28.h then
					if var_0_30 then
						if var_0_30:isPlaying() then
							var_0_30:stop()
						end

						var_0_30:play()
					end

					if var_0_4.collectionLocked then
						var_0_4.collectionShake = {
							freq = 58,
							t = 0,
							dur = 0.28,
							amp = 2.5
						}
					else
						var_0_127 = "collection"
						var_0_128 = var_0_129
						var_0_4.inputCooldown = var_0_131
					end

					return nil
				end
			end
		end

		if var_0_4.achievementState and var_0_4.achievementState.pressed then
			var_0_4.achievementState.pressed = false

			if var_0_4.achievementRect then
				local var_170_29 = var_0_4.achievementRect

				if arg_170_0 >= var_170_29.x and arg_170_0 <= var_170_29.x + var_170_29.w and arg_170_1 >= var_170_29.y and arg_170_1 <= var_170_29.y + var_170_29.h then
					if var_0_30 then
						if var_0_30:isPlaying() then
							var_0_30:stop()
						end

						var_0_30:play()
					end

					if var_0_4.achievementLocked then
						var_0_4.achievementShake = {
							freq = 58,
							t = 0,
							dur = 0.28,
							amp = 2.5
						}
					else
						var_0_127 = "achievement"
						var_0_128 = var_0_129
						var_0_4.inputCooldown = var_0_131
					end

					return nil
				end
			end
		end

		if var_0_4.upgradeState and var_0_4.upgradeState.pressed then
			var_0_4.upgradeState.pressed = false

			if var_0_4.upgradeRect then
				local var_170_30 = var_0_4.upgradeRect

				if arg_170_0 >= var_170_30.x and arg_170_0 <= var_170_30.x + var_170_30.w and arg_170_1 >= var_170_30.y and arg_170_1 <= var_170_30.y + var_170_30.h then
					if var_0_30 then
						if var_0_30:isPlaying() then
							var_0_30:stop()
						end

						var_0_30:play()
					end

					var_0_127 = "upgrade"
					var_0_128 = var_0_129
					var_0_4.inputCooldown = var_0_131

					return nil
				end
			end
		end

		for iter_170_2, iter_170_3 in ipairs(var_0_4.buttons) do
			if iter_170_3.pressed then
				iter_170_3.pressed = false

				if iter_170_3.rect and var_0_81(var_0_4.buttons, arg_170_0, arg_170_1) == iter_170_2 then
					if var_0_30 then
						if var_0_30:isPlaying() then
							var_0_30:stop()
						end

						var_0_30:play()
					end

					if iter_170_3.id ~= "exit" then
						var_0_127 = iter_170_3.id
					else
						var_0_127 = "open_exit_modal"
					end

					var_0_128 = var_0_129
					var_0_4.inputCooldown = var_0_131

					return nil
				end
			end
		end
	end

	return nil
end

return var_0_4
