--!strict
-- Procedural radial/branching ground cracks that grow outward, follow the
-- terrain height, then fade out.

local TweenService = game:GetService("TweenService")

local Handle = require(script.Parent.Parent.Core.Handle)
local Util = require(script.Parent.Parent.Core.Util)

local DEFAULTS = {
	count = 8, -- main crack arms
	length = 14, -- studs per arm
	segments = 6, -- pieces per arm
	jitter = 0.5, -- radians of random bend per segment
	branchChance = 0.3, -- chance per segment to spawn a side branch
	thickness = 0.45,
	color = Color3.fromRGB(28, 24, 24),
	glowColor = nil :: Color3?, -- set to make cracks glow (Neon)
	growTime = 0.05, -- seconds per segment
	lifetime = 3,
	fadeTime = 0.8,
}

export type Options = typeof(DEFAULTS)

local function project(point: Vector3): Vector3
	local hit = Util.raycastGround(point, 8)
	if hit then
		return hit.Position + hit.Normal * 0.04
	end
	return point
end

return function(cframe: CFrame, options: { [string]: any }?): Handle.Handle
	local o = Util.merge(DEFAULTS, options)
	local handle = Handle.new()
	local container = Util.getContainer()
	local rng = Util.Random
	local parts: { Part } = {}

	local material = if o.glowColor then Enum.Material.Neon else Enum.Material.SmoothPlastic
	local color = o.glowColor or o.color
	local growInfo = TweenInfo.new(o.growTime, Enum.EasingStyle.Linear)

	local function segment(from: Vector3, to: Vector3, width: number, startDelay: number)
		if Util.budget(1) < 1 then
			return
		end
		local dist = (to - from).Magnitude
		if dist < 0.05 then
			return
		end
		local part = handle:add(Util.newPart({
			Name = "Crack",
			Size = Vector3.new(width, 0.08, 0.01),
			CFrame = CFrame.lookAt(from, to) * CFrame.new(0, 0, -0.005),
			Color = color,
			Material = material,
			Transparency = 1,
		}))
		part.Parent = container
		table.insert(parts, part)
		handle:delay(startDelay, function()
			part.Transparency = 0
			TweenService:Create(part, growInfo, {
				CFrame = CFrame.lookAt(from:Lerp(to, 0.5), to),
				Size = Vector3.new(width, 0.08, dist + width * 0.5),
			}):Play()
		end)
	end

	local function arm(start: Vector3, angle: number, length: number, segs: number, width: number, depth: number, delay0: number)
		local step = length / segs
		local pos = start
		for s = 1, segs do
			angle += rng:NextNumber(-o.jitter, o.jitter)
			local nextPos = project(pos + Vector3.new(math.cos(angle), 0, math.sin(angle)) * step)
			local w = width * (1 - (s - 1) / segs * 0.8)
			local d = delay0 + (s - 1) * o.growTime
			segment(pos, nextPos, w, d)
			if depth < 1 and s < segs and rng:NextNumber() < o.branchChance then
				local side = if rng:NextNumber() < 0.5 then -1 else 1
				arm(nextPos, angle + side * rng:NextNumber(0.5, 1.1), length * 0.45, math.max(2, segs // 2), w * 0.7, depth + 1, d + o.growTime)
			end
			pos = nextPos
		end
	end

	local center = project(cframe.Position)
	for i = 1, o.count do
		local angle = (i / o.count) * math.pi * 2 + rng:NextNumber(-0.3, 0.3)
		local len = o.length * rng:NextNumber(0.7, 1.15)
		arm(center, angle, len, o.segments, o.thickness, 0, 0)
	end

	local fadeStart = math.max(0, o.lifetime - o.fadeTime)
	handle:delay(fadeStart, function()
		local info = TweenInfo.new(o.fadeTime)
		for _, part in parts do
			if part.Parent then
				TweenService:Create(part, info, { Transparency = 1 }):Play()
			end
		end
	end)
	handle:destroyAfter(o.lifetime)
	return handle
end
