local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

------------------------------------------------
-- CONFIG
------------------------------------------------
local MAX_WALK_SPEED = 24 -- normal + slight sprint allowed
local MAX_HUMAN_JUMP_VELOCITY = 70

local CHECK_INTERVAL = 0.5

------------------------------------------------
-- BAN FUNCTION
------------------------------------------------
local function applyBan(player, reason)
	if player.UserId == game.CreatorId then return end

	local config = {
		UserIds = {player.UserId},
		Duration = -1,
		DisplayReason =
			"\n\nPERMANENT BAN\nReason: " ..
			reason ..
			"\nWild West Anti-Cheat System",
		PrivateReason = "Detected by Wild West AntiCheat",
		ExcludeAnyAssociatedAccounts = true
	}

	pcall(function()
		game.Players:BanAsync(config)
	end)
end

------------------------------------------------
-- SAFE STATE CHECK
------------------------------------------------
local function isRidingHorse(character)
	-- If you later add horses, set Attribute "RidingHorse = true"
	return character:GetAttribute("RidingHorse") == true
end

------------------------------------------------
-- PLAYER CHECK LOOP
------------------------------------------------
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)

		local humanoid = character:WaitForChild("Humanoid")
		local rootPart = character:WaitForChild("HumanoidRootPart")

		local lastCheck = 0

		RunService.Heartbeat:Connect(function(dt)
			lastCheck += dt
			if lastCheck < CHECK_INTERVAL then return end
			lastCheck = 0

			if not character or not humanoid or humanoid.Health <= 0 then return end

			------------------------------------------------
			-- HORSE EXCEPTION (IMPORTANT)
			------------------------------------------------
			if isRidingHorse(character) then
				return
			end

			------------------------------------------------
			-- SPEED HACK CHECK
			------------------------------------------------
			if humanoid.WalkSpeed > MAX_WALK_SPEED then
				applyBan(player, "Speed Hack Detected")
				return
			end

			------------------------------------------------
			-- FLY / TELEPORT CHECK
			------------------------------------------------
			local velocityY = rootPart.AssemblyLinearVelocity.Y

			if humanoid:GetState() == Enum.HumanoidStateType.Freefall then
				if velocityY > MAX_HUMAN_JUMP_VELOCITY then
					applyBan(player, "Fly / Teleport Exploit")
					return
				end
			end

			------------------------------------------------
			-- HEALTH EXPLOIT CHECK
			------------------------------------------------
			if humanoid.MaxHealth > 100 or humanoid.Health > 100 then
				applyBan(player, "God Mode / Health Exploit")
				return
			end
		end)
	end)
end)
