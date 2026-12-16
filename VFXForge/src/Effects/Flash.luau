--!strict
-- Short light flash with an optional expanding glowing sphere.

local TweenService = game:GetService("TweenService")

local Config = require(script.Parent.Parent.Core.Config)
local Handle = require(script.Parent.Parent.Core.Handle)
local Util = require(script.Parent.Parent.Core.Util)

local DEFAULTS = {
	color = Config.DefaultColor,
	brightness = 8,
	range = 24,
	duration = 0.35,
	sphere = true,
	sphereSize = 6,
}

export type Options = typeof(DEFAULTS)

return function(cframe: CFrame, options: { [string]: any }?): Handle.Handle
	local o = Util.merge(DEFAULTS, options)
	local handle = Handle.new()
	if Util.budget(1) < 1 then
		return handle
	end
	local info = TweenInfo.new(o.duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	local part = handle:add(Util.newPart({
		Name = "Flash",
		Shape = Enum.PartType.Ball,
		Size = Vector3.one * (o.sphereSize * 0.3),
		CFrame = cframe,
		Color = o.color,
		Material = Enum.Material.Neon,
		Transparency = if o.sphere then 0.2 else 1,
	}))
	local light = Instance.new("PointLight")
	light.Color = o.color
	light.Brightness = o.brightness
	light.Range = o.range
	light.Shadows = false
	light.Parent = part
	part.Parent = Util.getContainer()

	TweenService:Create(light, info, { Brightness = 0 }):Play()
	if o.sphere then
		TweenService:Create(part, info, { Size = Vector3.one * o.sphereSize, Transparency = 1 }):Play()
	end

	handle:destroyAfter(o.duration + 0.05)
	return handle
end
