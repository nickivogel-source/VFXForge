--!strict
-- Ready-made combinations of the basic effects.
-- Every preset takes (cframe, options) and returns a Handle.
-- Common options: color (Color3), scale (number, default 1), shake (bool, default true).

local Config = require(script.Parent.Core.Config)
local Handle = require(script.Parent.Core.Handle)
local Burst = require(script.Parent.Effects.Burst)
local Cracks = require(script.Parent.Effects.Cracks)
local Debris = require(script.Parent.Effects.Debris)
local Flash = require(script.Parent.Effects.Flash)
local Shockwave = require(script.Parent.Effects.Shockwave)
local CameraShake = require(script.Parent.Camera.CameraShake)

type Options = { [string]: any }
export type Preset = (CFrame, Options) -> Handle.Handle

local DUST_TEXTURE = "rbxasset://textures/particles/smoke_main.dds"

local function common(o: Options): (Color3, number, boolean)
	return o.color or Config.DefaultColor, o.scale or 1, o.shake ~= false
end

local function dust(cf: CFrame, s: number, count: number): Handle.Handle
	return Burst(cf, {
		texture = DUST_TEXTURE,
		color = Color3.fromRGB(150, 140, 125),
		count = count,
		size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 2 * s),
			NumberSequenceKeypoint.new(1, 6 * s),
		}),
		lifetime = NumberRange.new(0.8, 1.6),
		speed = NumberRange.new(10 * s, 22 * s),
		spread = 85,
		lightEmission = 0,
		drag = 5,
		acceleration = Vector3.new(0, 3, 0),
	})
end

local function shake(enabled: boolean, cf: CFrame, magnitude: number, duration: number): () -> ()
	if not enabled then
		return function() end
	end
	return CameraShake({ magnitude = magnitude, rotation = magnitude * 2, duration = duration, position = cf.Position })
end

local Presets: { [string]: Preset } = {}

Presets.GroundSlam = function(cf, o)
	local color, s, doShake = common(o)
	local h = Handle.new()
	h:add(Cracks(cf, { length = 12 * s, count = 7 }))
	h:add(Shockwave(cf * CFrame.new(0, 0.3, 0), { radius = 16 * s, color = color }))
	h:add(Debris(cf, { count = 10, speed = NumberRange.new(20 * s, 35 * s) }))
	h:add(dust(cf, s, 25))
	h:add(Flash(cf * CFrame.new(0, 1, 0), { color = color, sphereSize = 5 * s }))
	h:add(shake(doShake, cf, 0.6 * s, 0.45))
	return h
end

Presets.HeavyImpact = function(cf, o)
	local color, s, doShake = common(o)
	local h = Handle.new()
	h:add(Cracks(cf, { length = 20 * s, count = 9, segments = 6, glowColor = color, lifetime = 4 }))
	h:add(Shockwave(cf * CFrame.new(0, 0.3, 0), { radius = 28 * s, color = color, duration = 0.8 }))
	h:delay(0.12, function()
		h:add(Shockwave(cf * CFrame.new(0, 0.3, 0), { radius = 18 * s, color = Color3.new(1, 1, 1), duration = 0.6 }))
	end)
	h:add(Debris(cf, { count = 18, speed = NumberRange.new(30 * s, 55 * s), size = NumberRange.new(0.8 * s, 2.2 * s) }))
	h:add(dust(cf, s * 1.4, 40))
	h:add(Burst(cf * CFrame.new(0, 1, 0), { color = color, count = 50, speed = NumberRange.new(25 * s, 45 * s) }))
	h:add(Flash(cf * CFrame.new(0, 1.5, 0), { color = color, sphereSize = 9 * s, brightness = 12, range = 40 }))
	h:add(shake(doShake, cf, 1.2 * s, 0.7))
	return h
end

Presets.RadialShockwave = function(cf, o)
	local color, s, doShake = common(o)
	local h = Handle.new()
	for i = 0, 2 do
		h:delay(i * 0.12, function()
			h:add(Shockwave(cf * CFrame.new(0, 0.3 + i * 0.2, 0), {
				radius = (24 - i * 5) * s,
				color = color,
				duration = 0.7 - i * 0.1,
			}))
		end)
	end
	h:add(shake(doShake, cf, 0.35 * s, 0.4))
	return h
end

Presets.DustExplosion = function(cf, o)
	local _, s, doShake = common(o)
	local h = Handle.new()
	h:add(dust(cf, s * 1.6, 60))
	h:add(Debris(cf, { count = 8, size = NumberRange.new(0.3, 0.8), speed = NumberRange.new(15 * s, 30 * s) }))
	h:add(shake(doShake, cf, 0.3 * s, 0.4))
	return h
end

Presets.EnergyBurst = function(cf, o)
	local color, s, doShake = common(o)
	local h = Handle.new()
	local center = cf * CFrame.new(0, 2 * s, 0)
	h:add(Burst(center, { color = color, count = 70, spread = 180, speed = NumberRange.new(20 * s, 40 * s), size = 1.4 * s }))
	h:add(Flash(center, { color = color, sphereSize = 8 * s, brightness = 10 }))
	h:add(Shockwave(center, { radius = 14 * s, color = color, height = 0.25, duration = 0.5 }))
	h:add(shake(doShake, cf, 0.4 * s, 0.35))
	return h
end

Presets.GlowingGroundCracks = function(cf, o)
	local color, s = common(o)
	local h = Handle.new()
	h:add(Cracks(cf, {
		length = 16 * s,
		count = 8,
		segments = 6,
		branchChance = 0.4,
		glowColor = color,
		growTime = 0.07,
		lifetime = 5,
		fadeTime = 1.5,
	}))
	return h
end

return Presets
