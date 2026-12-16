--!strict
-- Global settings. Change these before playing effects, e.g.
--   VFXForge.Config.MaxActiveParts = 200

local Config = {
	-- Hard cap on how many VFXForge parts may exist at once.
	-- Effects that would exceed it spawn fewer pieces (or none).
	MaxActiveParts = 400,

	-- Name of the Workspace folder that holds temporary effect parts.
	ContainerName = "VFXForge_Effects",

	-- Fallback color for effects when no color is passed.
	DefaultColor = Color3.fromRGB(255, 170, 60),
}

return Config
