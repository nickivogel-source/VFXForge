--!strict
-- One-shot particle burst (sparks, dust, magic...) using a ParticleEmitter.

local Config = require(script.Parent.Parent.Core.Config)
local Handle = require(script.Parent.Parent.Core.Handle)
local Util = require(script.Parent.Parent.Core.Util)

local DEFAULTS = {
	count = 40,
	texture = "rbxasset://textures/particles/sparkles_main.dds",
	color = Config.DefaultColor,
	size = 1 :: number | NumberSequence,
	lifetime = NumberRange.new(0.4, 0.9) :: number | NumberRange,
	speed = NumberRange.new(15, 30) :: number | NumberRange,
	spread = 180,
	lightEmission = 1,
	drag = 4,
	acceleration = Vector3.zero,
	rotSpeed = NumberRange.new(-90, 90) :: number | NumberRange,
}

export type Options = typeof(DEFAULTS)

return function(cframe: CFrame, options: { [string]: any }?): Handle.Handle
	local o = Util.merge(DEFAULTS, options)
	local handle = Handle.new()
	if Util.budget(1) < 1 then
		return handle
	end

	local holder = handle:add(Util.newPart({
		Name = "Burst",
		Size = Vector3.one * 0.2,
		CFrame = cframe,
		Transparency = 1,
	}))
	local attachment = Instance.new("Attachment")
	attachment.Parent = holder

	local lifetime = Util.toNumberRange(o.lifetime)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Enabled = false
	emitter.Texture = o.texture
	emitter.Color = ColorSequence.new(o.color)
	emitter.Size = Util.toSizeSequence(o.size)
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.7, 0.3),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Lifetime = lifetime
	emitter.Speed = Util.toNumberRange(o.speed)
	emitter.SpreadAngle = Vector2.new(o.spread, o.spread)
	emitter.EmissionDirection = Enum.NormalId.Top
	emitter.LightEmission = o.lightEmission
	emitter.Drag = o.drag
	emitter.Acceleration = o.acceleration
	emitter.RotSpeed = Util.toNumberRange(o.rotSpeed)
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.Parent = attachment
	holder.Parent = Util.getContainer()

	emitter:Emit(o.count)
	handle:destroyAfter(lifetime.Max + 0.1)
	return handle
end
