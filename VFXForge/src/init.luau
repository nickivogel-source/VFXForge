--!strict
-- VFXForge: procedural impact, crack, shockwave and camera-shake effects for Roblox.
-- https://github.com/<your-github-name>/VFXForge  (MIT License)

local Config = require(script.Core.Config)
local Handle = require(script.Core.Handle)
local Util = require(script.Core.Util)
local Presets = require(script.Presets)

local VFXForge = {}

VFXForge.Version = "0.1.0"
VFXForge.Config = Config
VFXForge.Handle = Handle
VFXForge.Presets = Presets

VFXForge.Effects = {
	Shockwave = require(script.Effects.Shockwave),
	Cracks = require(script.Effects.Cracks),
	Debris = require(script.Effects.Debris),
	Flash = require(script.Effects.Flash),
	Burst = require(script.Effects.Burst),
}

VFXForge.CameraShake = require(script.Camera.CameraShake)

-- Plays a preset by name at a CFrame or Vector3.
-- Returns a Handle; call handle:destroy() to stop and clean up early.
function VFXForge.play(presetName: string, at: CFrame | Vector3, options: { [string]: any }?): Handle.Handle
	local preset = Presets[presetName]
	if not preset then
		error(("[VFXForge] unknown preset %q. Available: %s"):format(
			tostring(presetName),
			table.concat(VFXForge.listPresets(), ", ")
		), 2)
	end
	local cframe = if typeof(at) == "Vector3" then CFrame.new(at) else at :: CFrame
	return preset(cframe, options or {})
end

function VFXForge.listPresets(): { string }
	local names = {}
	for name in Presets do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

-- Number of VFXForge parts currently alive (useful for debugging limits).
function VFXForge.activeParts(): number
	return Util.activeParts()
end

return VFXForge
