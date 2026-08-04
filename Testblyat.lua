local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer

local WALK_SPEED = 16
local SPRINT_SPEED = 28

local MAX_STAMINA = 100
local stamina = MAX_STAMINA
local drain = 20
local regen = 15

local sprinting = false

local function setupCharacter(character)
	local humanoid = character:WaitForChild("Humanoid")
	local camera = workspace.CurrentCamera

	humanoid.WalkSpeed = WALK_SPEED

	local function updateFOV(target)
		TweenService:Create(
			camera,
			TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			{FieldOfView = target}
		):Play()
	end

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.KeyCode == Enum.KeyCode.LeftShift and stamina > 0 then
			sprinting = true
			humanoid.WalkSpeed = SPRINT_SPEED
			updateFOV(80)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.LeftShift then
			sprinting = false
			humanoid.WalkSpeed = WALK_SPEED
			updateFOV(70)
		end
	end)

	game:GetService("RunService").Heartbeat:Connect(function(dt)
		if sprinting then
			stamina -= drain * dt
			if stamina <= 0 then
				stamina = 0
				sprinting = false
				humanoid.WalkSpeed = WALK_SPEED
				updateFOV(70)
			end
		else
			stamina = math.min(MAX_STAMINA, stamina + regen * dt)
		end
	end)
end

if player.Character then
	setupCharacter(player.Character)
end

player.CharacterAdded:Connect(setupCharacter)
