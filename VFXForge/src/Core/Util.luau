--!strict
local Workspace = game:GetService("Workspace")

local Config = require(script.Parent.Config)

local Util = {}

Util.Random = Random.new()

local activeParts = 0

-- Copies defaults and applies overrides on top.
function Util.merge<T>(defaults: T, overrides: { [string]: any }?): T
	local out = table.clone(defaults :: any)
	if overrides then
		for key, value in overrides do
			out[key] = value
		end
	end
	return out
end

function Util.getContainer(): Instance
	local folder = Workspace:FindFirstChild(Config.ContainerName)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = Config.ContainerName
		folder.Parent = Workspace
	end
	return folder :: Instance
end

-- How many more parts may be spawned right now (0 .. wanted).
function Util.budget(wanted: number): number
	return math.clamp(Config.MaxActiveParts - activeParts, 0, wanted)
end

function Util.activeParts(): number
	return activeParts
end

-- Creates an anchored, non-colliding effect part with the given properties.
function Util.newPart(props: { [string]: any }): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	for key, value in props do
		(part :: any)[key] = value
	end
	activeParts += 1
	part.Destroying:Once(function()
		activeParts -= 1
	end)
	return part
end

-- Casts down from slightly above `position` and ignores effect parts.
function Util.raycastGround(position: Vector3, depth: number?): RaycastResult?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { Util.getContainer() }
	local reach = (depth or 20) + 4
	return Workspace:Raycast(position + Vector3.new(0, 4, 0), Vector3.new(0, -reach, 0), params)
end

-- Turns a number into a NumberSequence that shrinks to 0, or passes sequences through.
function Util.toSizeSequence(value: number | NumberSequence): NumberSequence
	if typeof(value) == "number" then
		return NumberSequence.new({
			NumberSequenceKeypoint.new(0, value),
			NumberSequenceKeypoint.new(1, 0),
		})
	end
	return value :: NumberSequence
end

function Util.toNumberRange(value: number | NumberRange): NumberRange
	if typeof(value) == "number" then
		return NumberRange.new(value)
	end
	return value :: NumberRange
end

function Util.randomIn(range: NumberRange): number
	return Util.Random:NextNumber(range.Min, range.Max)
end

return Util
