--!strict
-- Noise-based camera shake that fades out. Client only; on the server it
-- does nothing. Returns a function that stops the shake early.

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Util = require(script.Parent.Parent.Core.Util)

local DEFAULTS = {
	magnitude = 0.6, -- studs of positional offset
	rotation = 1.2, -- degrees of rotational offset
	frequency = 18,
	duration = 0.5,
	position = nil :: Vector3?, -- source of the shake (optional)
	maxDistance = 80, -- no shake beyond this distance from `position`
}

export type Options = typeof(DEFAULTS)

local counter = 0

return function(options: { [string]: any }?): () -> ()
	local o = Util.merge(DEFAULTS, options)
	local camera = Workspace.CurrentCamera
	if not RunService:IsClient() or not camera then
		return function() end
	end

	local strength = 1
	if o.position then
		local dist = (camera.CFrame.Position - o.position).Magnitude
		strength = math.clamp(1 - dist / o.maxDistance, 0, 1)
		if strength <= 0 then
			return function() end
		end
	end

	counter += 1
	local name = "VFXForgeShake" .. counter
	local start = os.clock()
	local seed = Util.Random:NextNumber(0, 1000) + 0.5
	local stopped = false

	local function stop()
		if not stopped then
			stopped = true
			RunService:UnbindFromRenderStep(name)
		end
	end

	RunService:BindToRenderStep(name, Enum.RenderPriority.Camera.Value + 1, function()
		local t = os.clock() - start
		if t >= o.duration then
			stop()
			return
		end
		local fade = (1 - t / o.duration) ^ 2 * strength
		local n = t * o.frequency
		local function noise(axis: number): number
			return math.noise(n, seed, axis * 10.3)
		end
		local pos = Vector3.new(noise(1), noise(2), noise(3)) * o.magnitude * fade
		local rot = math.rad(o.rotation) * fade
		camera.CFrame = camera.CFrame
			* CFrame.new(pos)
			* CFrame.Angles(noise(4) * rot, noise(5) * rot, noise(6) * rot)
	end)

	return stop
end
