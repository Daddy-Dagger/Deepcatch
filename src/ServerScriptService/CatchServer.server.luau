local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))
local AquariumService = require(ServerScriptService:WaitForChild("AquariumService"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local StartDrop = Remotes:WaitForChild("StartDrop")
local SteerLure = Remotes:WaitForChild("SteerLure")
local PullTap = Remotes:WaitForChild("PullTap")
local CatchState = Remotes:WaitForChild("CatchState")
local CancelDrop = Remotes:WaitForChild("CancelDrop")
local AquariumAction = Remotes:WaitForChild("AquariumAction")

local FishPool = Workspace:WaitForChild("FishPool")
local LuresFolder = Workspace:WaitForChild("Lures")
FishPool:ClearAllChildren()

local activeFish = {}
local sessions = {}
local triggerCooldown = {}

local function spawnFish(fishDef)
	local part = Instance.new("Part")
	part.Name = fishDef.Name
	part.Size = fishDef.Size
	part.Color = fishDef.Color
	part.Material = Enum.Material.Plastic
	part.TopSurface = Enum.SurfaceType.Studs
	part.Anchored = true
	part.CanCollide = false

	local minY = math.min(fishDef.DepthRange[1], fishDef.DepthRange[2])
	local maxY = math.max(fishDef.DepthRange[1], fishDef.DepthRange[2])
	-- Shared CenterZ plane so steering in X/Y always intersects fish
	part.Position = Vector3.new(math.random(-35, 35), math.random(minY, maxY), GameConfig.Pool.CenterZ)
	part.Parent = FishPool

	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(140, 40)
	bb.StudsOffset = Vector3.new(0, fishDef.Size.Y * 0.8 + 1, 0)
	bb.AlwaysOnTop = false
	bb.MaxDistance = 140
	bb.Parent = part

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = string.format("%s\n[%s]", fishDef.Name, fishDef.Rarity)
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.4
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Parent = bb

	activeFish[part] = {
		Def = fishDef,
		Part = part,
		Dir = (math.random(0, 1) == 0) and -1 or 1,
		LockedBy = nil,
	}
end

-- Spawn 2 of each fish (10 total) so there's always fish nearby
for _ = 1, 2 do
	for _, fishDef in ipairs(GameConfig.FishTypes) do
		spawnFish(fishDef)
	end
end

local function cleanupSession(player, reason)
	local s = sessions[player]
	if not s then return end
	if s.Lure and s.Lure.Parent then s.Lure:Destroy() end
	if s.TargetFish and activeFish[s.TargetFish] and activeFish[s.TargetFish].LockedBy == player then
		activeFish[s.TargetFish].LockedBy = nil
	end
	sessions[player] = nil
	triggerCooldown[player] = os.clock() + 1.5
	if reason then CatchState:FireClient(player, { State = reason }) end
end

local function startFishingForPlayer(player, startX)
	if sessions[player] then return end
	if triggerCooldown[player] and os.clock() < triggerCooldown[player] then return end

	local lure = Instance.new("Part")
	lure.Name = player.Name .. "_Lure"
	lure.Shape = Enum.PartType.Ball
	lure.Size = Vector3.new(2.4, 2.4, 2.4)
	lure.Color = Color3.fromRGB(255, 240, 90)
	lure.Material = Enum.Material.Neon
	lure.Anchored = true
	lure.CanCollide = false
	lure.Position = Vector3.new(
		math.clamp(startX or 0, GameConfig.Pool.MinX, GameConfig.Pool.MaxX),
		GameConfig.Pool.DropStartY,
		GameConfig.Pool.CenterZ
	)
	lure.Parent = LuresFolder

	sessions[player] = {
		Player = player,
		State = "Dropping",
		Lure = lure,
		SteerInput = Vector2.zero,
		BiteProgress = 0,
		TargetFish = nil,
		PullProgress = 0,
		Tension = 0,
		ThrashTimer = 0,
		IsThrashing = false,
		ThrashWarnTime = 0,
		LastTapTime = 0,
		TapRate = 0,
		LuckBonus = 0,
	}
	CatchState:FireClient(player, { State = "Dropping", Lure = lure })
end

local map = Workspace:FindFirstChild("BermudaMap")
local pier = map and map:FindFirstChild("Pier")
if pier then
	for _, inst in ipairs(pier:GetChildren()) do
		if inst.Name:sub(1, 14) == "FishingTrigger" and inst:IsA("BasePart") then
			inst.Touched:Connect(function(hit)
				local player = hit.Parent and Players:GetPlayerFromCharacter(hit.Parent)
				if player then
					startFishingForPlayer(player, math.clamp(inst.Position.X, -35, 35))
				end
			end)
		end
	end
end

AquariumAction.OnServerEvent:Connect(function(player, action, arg)
	AquariumService.HandleAction(player, action, arg)
end)

StartDrop.OnServerEvent:Connect(function(player, targetX)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root or root.Position.Magnitude > 220 then return end
	startFishingForPlayer(player, tonumber(targetX) or root.Position.X)
end)

SteerLure.OnServerEvent:Connect(function(player, dir)
	local s = sessions[player]
	if not s or (s.State ~= "Dropping" and s.State ~= "Chasing") then return end
	if typeof(dir) ~= "Vector2" then return end
	if dir.Magnitude > 1 then dir = dir.Unit end
	s.SteerInput = dir
end)

CancelDrop.OnServerEvent:Connect(function(player)
	cleanupSession(player, "Cancel")
end)

PullTap.OnServerEvent:Connect(function(player)
	local s = sessions[player]
	if not s or s.State ~= "Pulling" then return end

	local now = os.clock()
	local dtTap = now - s.LastTapTime
	local minInterval = 1 / GameConfig.Pull.MaxTapRatePerSec
	if dtTap < minInterval then return end
	s.LastTapTime = now

	local instantRate = math.min(1 / math.max(dtTap, minInterval), GameConfig.Pull.MaxTapRatePerSec)
	s.TapRate = s.TapRate * 0.6 + instantRate * 0.4
	s.LuckBonus = math.max(s.LuckBonus, math.clamp(s.TapRate / GameConfig.Pull.MaxTapRatePerSec, 0, 1) * GameConfig.Pull.MaxTapLuckBonus)

	if s.IsThrashing and (now - s.ThrashWarnTime) >= GameConfig.Pull.ThrashGraceSec then
		s.Tension = math.min(1, s.Tension + GameConfig.Pull.ThrashTensionPerTap)
		if s.Tension >= 1 then cleanupSession(player, "Snapped") return end
	else
		local fishData = s.TargetFish and activeFish[s.TargetFish]
		local diff = fishData and fishData.Def.PullDifficulty or 1.0
		s.PullProgress = math.min(1, s.PullProgress + GameConfig.Pull.TapProgressBase * diff)
		if s.PullProgress >= 1 then
			local caughtPart = s.TargetFish
			local def = fishData and fishData.Def
			local luckBonus = s.LuckBonus
			cleanupSession(player, nil)
			if caughtPart and activeFish[caughtPart] then
				activeFish[caughtPart] = nil
				caughtPart:Destroy()
				task.delay(2.5, function() spawnFish(def) end)
			end
			if def then
				local rollRes = AquariumService.RollCatch(player, def, luckBonus)
				CatchState:FireClient(player, {
					State = "Success",
					FishName = def.Name,
					Rarity = def.Rarity,
					LuckBonusPct = math.floor(luckBonus * 100 + 0.5),
					RollResult = rollRes,
				})
			end
			return
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	cleanupSession(player, nil)
	triggerCooldown[player] = nil
end)

RunService.Heartbeat:Connect(function(dt)
	for part, data in pairs(activeFish) do
		if part.Parent then
			local speed = data.LockedBy and data.Def.DodgeSpeed or data.Def.SwimSpeed
			local pos = part.Position
			local nextX = pos.X + data.Dir * speed * dt
			if nextX > 45 then nextX = 45; data.Dir = -1
			elseif nextX < -45 then nextX = -45; data.Dir = 1 end
			part.Position = Vector3.new(nextX, pos.Y, GameConfig.Pool.CenterZ)
		end
	end

	local now = os.clock()
	for player, s in pairs(sessions) do
		if s.State == "Dropping" or s.State == "Chasing" then
			local pos = s.Lure.Position
			local dropDy = (s.State == "Dropping") and -GameConfig.Propeller.DropSpeed * dt or 0
			local nextX = math.clamp(pos.X + s.SteerInput.X * GameConfig.Propeller.SteerSpeed * dt, GameConfig.Pool.MinX, GameConfig.Pool.MaxX)
			local nextY = math.clamp(pos.Y + dropDy + s.SteerInput.Y * GameConfig.Propeller.SteerSpeed * dt, GameConfig.Pool.MinY, GameConfig.Pool.MaxY)
			s.Lure.Position = Vector3.new(nextX, nextY, GameConfig.Pool.CenterZ)
			if s.State == "Dropping" and nextY <= -5 then s.State = "Chasing" end

			-- Find closest unlocked fish (and attract it slightly if within BiteRadius)
			local closestFish, closestDist = nil, GameConfig.Propeller.BiteRadius
			for part, data in pairs(activeFish) do
				if not data.LockedBy or data.LockedBy == player then
					local d = (part.Position - s.Lure.Position).Magnitude
					if d < closestDist then closestDist = d; closestFish = part end
				end
			end

			if closestFish then
				local data = activeFish[closestFish]
				-- Fish swims toward lure once inside bite radius for snappy <3s bite
				local toLure = (s.Lure.Position - closestFish.Position)
				if toLure.Magnitude > 1.5 then
					closestFish.Position += toLure.Unit * 10 * dt
				end
				s.BiteProgress = math.min(1, s.BiteProgress + dt / math.min(data.Def.BiteTime, 1.8))
				if s.BiteProgress >= 1 then
					data.LockedBy = player
					s.TargetFish = closestFish
					s.State = "Pulling"
					s.ThrashTimer = 0
					s.IsThrashing = false
					CatchState:FireClient(player, { State = "Pulling", FishName = data.Def.Name, Rarity = data.Def.Rarity })
				end
			else
				s.BiteProgress = math.max(0, s.BiteProgress - GameConfig.Propeller.BiteDecayRate * dt)
			end

			if s.State ~= "Pulling" then
				CatchState:FireClient(player, {
					State = s.State,
					Depth = math.max(0, math.floor(GameConfig.Pool.DropStartY - nextY)),
					Bite = s.BiteProgress,
				})
			end
		elseif s.State == "Pulling" then
			local fishData = s.TargetFish and activeFish[s.TargetFish]
			if not fishData then cleanupSession(player, "Cancel") else
				s.Lure.Position = s.TargetFish.Position + Vector3.new(0, 2, 0)
				s.Tension = math.max(0, s.Tension - GameConfig.Pull.TensionDecayPerSec * dt)
				s.ThrashTimer += dt
				if not s.IsThrashing and s.ThrashTimer >= fishData.Def.ThrashInterval then
					s.IsThrashing = true; s.ThrashTimer = 0; s.ThrashWarnTime = now
				elseif s.IsThrashing and s.ThrashTimer >= fishData.Def.ThrashDuration then
					s.IsThrashing = false; s.ThrashTimer = 0
				end
				CatchState:FireClient(player, {
					State = "Pulling",
					Progress = s.PullProgress,
					Tension = s.Tension,
					Thrashing = s.IsThrashing,
					LuckBonusPct = math.floor(s.LuckBonus * 100 + 0.5),
					FishName = fishData.Def.Name,
					Rarity = fishData.Def.Rarity,
				})
			end
		end
	end
end)
