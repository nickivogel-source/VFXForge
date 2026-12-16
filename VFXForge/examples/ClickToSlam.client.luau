-- Example: put VFXForge in ReplicatedStorage and this LocalScript in
-- StarterPlayerScripts. Click the ground to play an effect.
-- Press 1-6 to switch presets.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local VFXForge = require(ReplicatedStorage:WaitForChild("VFXForge"))

local presets = VFXForge.listPresets()
local current = 1
print("[VFXForge example] Presets:", table.concat(presets, ", "))

local mouse = Players.LocalPlayer:GetMouse()

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		VFXForge.play(presets[current], mouse.Hit.Position, {
			color = Color3.fromRGB(255, 140, 40),
		})
	elseif input.KeyCode.Value >= Enum.KeyCode.One.Value and input.KeyCode.Value <= Enum.KeyCode.Nine.Value then
		local index = input.KeyCode.Value - Enum.KeyCode.One.Value + 1
		if presets[index] then
			current = index
			print("[VFXForge example] Selected:", presets[current])
		end
	end
end)
