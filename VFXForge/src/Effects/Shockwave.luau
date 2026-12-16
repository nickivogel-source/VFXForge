--!strict
-- Expanding flat ring made of segments that fly outward and fade.

local TweenService = game:GetService("TweenService")

local Config = require(script.Parent.Parent.Core.Config)
local Handle = require(script.Parent.Parent.Core.Handle)
local Util = require(script.Parent.Parent.Core.Util)

local DEFAULTS = {
	radius = 20,
	duration = 0.6,
	segments = 24,
	height = 0.4,
	thickness = 0.6,
	color = Config.DefaultColor,
	transparency = 0.1,
	material = Enum.Material.Neon,
	startRadius = 1,
}

export type Options = typeof(DEFAULTS)

return function(cframe: CFrame, options: { [string]: any }?): Handle.Handle
	local o = Util.merge(DEFAULTS, options)
	local handle = Handle.new()
	local count = Util.budget(o.segments)
	if count < 3 then
		return handle
	end

	local container = Util.getContainer()
	local info = TweenInfo.new(o.duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	-- Slight overlap so segments read as one continuous ring.
	local function segLength(r: number): number
		return 2 * math.pi * r / count * 1.15
	end

	for i = 1, count do
		local angle = (i / count) * math.pi * 2
		local around = cframe * CFrame.Angles(0, angle, 0)
		local part = handle:add(Util.newPart({
			Name = "ShockwaveSegment",
			Size = Vector3.new(segLength(o.startRadius), o.height, o.thickness),
			CFrame = around * CFrame.new(0, 0, -o.startRadius),
			Color = o.color,
			Material = o.material,
			Transparency = o.transparency,
		}))
		part.Parent = container
		TweenService:Create(part, info, {
			CFrame = around * CFrame.new(0, 0, -o.radius),
			Size = Vector3.new(segLength(o.radius), o.height * 0.3, o.thickness * 0.3),
			Transparency = 1,
		}):Play()
	end

	handle:destroyAfter(o.duration + 0.05)
	return handle
end
