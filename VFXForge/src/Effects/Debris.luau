--!strict
-- Physical rock fragments launched outward. Takes material/color from the
-- ground under the impact unless set explicitly.

local TweenService = game:GetService("TweenService")

local Handle = require(script.Parent.Parent.Core.Handle)
local Util = require(script.Parent.Parent.Core.Util)

local DEFAULTS = {
	count = 12,
	size = NumberRange.new(0.6, 1.6),
	speed = NumberRange.new(25, 45),
	upward = 0.8, -- 0 = flat, 1 = mostly up
	lifetime = 2.5,
	fadeTime = 0.5,
	color = nil :: Color3?,
	material = nil :: Enum.Material?,
	collide = true,
}

export type Options = typeof(DEFAULTS)

return function(cframe: CFrame, options: { [string]: any }?): Handle.Handle
	local o = Util.merge(DEFAULTS, options)
	local handle = Handle.new()
	local count = Util.budget(o.count)
	if count == 0 then
		return handle
	end

	local rng = Util.Random
	local hit = Util.raycastGround(cframe.Position, 8)
	local color = o.color or (hit and hit.Instance:IsA("BasePart") and (hit.Instance :: BasePart).Color) or Color3.fromRGB(110, 100, 90)
	local material = o.material or (hit and hit.Material) or Enum.Material.Slate
	if material == Enum.Material.Air or material == Enum.Material.Water then
		material = Enum.Material.Slate
	end
	local origin = (if hit then hit.Position else cframe.Position) + Vector3.new(0, 1, 0)
	local container = Util.getContainer()
	local sizeRange = Util.toNumberRange(o.size)
	local speedRange = Util.toNumberRange(o.speed)
	local parts: { Part } = {}

	for _ = 1, count do
		local s = Util.randomIn(sizeRange)
		local angle = rng:NextNumber(0, math.pi * 2)
		local dir = Vector3.new(math.cos(angle), o.upward * rng:NextNumber(0.6, 1.4), math.sin(angle)).Unit
		local part = handle:add(Util.newPart({
			Name = "Debris",
			Size = Vector3.new(s, s * rng:NextNumber(0.6, 1), s * rng:NextNumber(0.6, 1.2)),
			CFrame = CFrame.new(origin + dir * 0.5) * CFrame.Angles(rng:NextNumber(0, 6.28), rng:NextNumber(0, 6.28), 0),
			Color = color,
			Material = material,
			CastShadow = true,
		}))
		part.Anchored = false
		part.CanCollide = o.collide
		part.Parent = container
		part.AssemblyLinearVelocity = dir * Util.randomIn(speedRange)
		part.AssemblyAngularVelocity = Vector3.new(rng:NextNumber(-10, 10), rng:NextNumber(-10, 10), rng:NextNumber(-10, 10))
		table.insert(parts, part)
	end

	handle:delay(math.max(0, o.lifetime - o.fadeTime), function()
		local info = TweenInfo.new(o.fadeTime)
		for _, part in parts do
			if part.Parent then
				TweenService:Create(part, info, { Transparency = 1, Size = part.Size * 0.3 }):Play()
			end
		end
	end)
	handle:destroyAfter(o.lifetime)
	return handle
end
