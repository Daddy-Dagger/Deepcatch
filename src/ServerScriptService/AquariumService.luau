local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local PlayerDataSync = Remotes:WaitForChild("PlayerDataSync")

local AquariumService = {}
local playerState = {}
local plotOwners = {}

local function getPlotFolder()
	local map = Workspace:FindFirstChild("BermudaMap")
	return map and map:FindFirstChild("Plots")
end

local function updatePlotSign(plotIdx, text)
	local plots = getPlotFolder()
	local sign = plots and plots:FindFirstChild("PlotSign_" .. plotIdx)
	local sg = sign and sign:FindFirstChildOfClass("SurfaceGui")
	local lbl = sg and sg:FindFirstChildOfClass("TextLabel")
	if lbl then lbl.Text = text end
end

local function rollWeighted(tableList, luckBonus)
	local total = 0
	local weights = {}
	for i, entry in ipairs(tableList) do
		local w = entry.Chance
		if i > 1 and luckBonus > 0 then
			w = w * (1 + luckBonus * 2)
		end
		weights[i] = w
		total += w
	end
	local r = math.random() * total
	local acc = 0
	for i, w in ipairs(weights) do
		acc += w
		if r <= acc then return tableList[i] end
	end
	return tableList[1]
end

function AquariumService.GetIncomePerSec(player)
	local st = playerState[player]
	if not st then return 0 end
	local sum = 0
	for _, f in ipairs(st.Fish) do sum += f.CashPerSec end
	return sum
end

function AquariumService.Sync(player)
	local st = playerState[player]
	if not st then return end
	local ls = player:FindFirstChild("leaderstats")
	local cashVal = ls and ls:FindFirstChild("Cash")
	if cashVal then cashVal.Value = math.floor(st.Cash) end

	PlayerDataSync:FireClient(player, {
		Cash = math.floor(st.Cash),
		IncomePerSec = AquariumService.GetIncomePerSec(player),
		Fish = st.Fish,
		MaxSlots = GameConfig.Aquarium.MaxSlots,
		PlotIdx = st.PlotIdx,
	})
end

function AquariumService.RefreshVisuals(player)
	local st = playerState[player]
	if not st or not st.PlotIdx then return end
	if st.VisualFolder then st.VisualFolder:ClearAllChildren() end

	local plots = getPlotFolder()
	local water = plots and plots:FindFirstChild("AquariumWater_" .. st.PlotIdx)
	if not water or not st.VisualFolder then return end

	for i, f in ipairs(st.Fish) do
		local p = Instance.new("Part")
		p.Name = "AqFish_" .. i
		p.Size = Vector3.new(1.4, 0.9, 0.8) * (f.Scale or 1)
		p.Color = f.DisplayColor or Color3.fromRGB(255, 135, 45)
		p.Material = (f.Mutation == "Glowing" or f.Mutation == "Void") and Enum.Material.Neon or Enum.Material.Plastic
		p.TopSurface = Enum.SurfaceType.Studs
		p.Anchored = true
		p.CanCollide = false
		local xOff = -7 + ((i - 1) % 5) * 3.5
		local yOff = (i <= 5) and 1.2 or -1.2
		local zOff = ((i % 2 == 0) and 0.8 or -0.8)
		p.CFrame = water.CFrame * CFrame.new(xOff, yOff, zOff)
		p.Parent = st.VisualFolder
	end
end

function AquariumService.InitPlayer(player)
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	ls.Parent = player
	local cash = Instance.new("IntValue")
	cash.Name = "Cash"
	cash.Value = 0
	cash.Parent = ls

	local assignedPlot = nil
	for idx = 1, 6 do
		if not plotOwners[idx] then
			plotOwners[idx] = player
			assignedPlot = idx
			updatePlotSign(idx, player.Name)
			break
		end
	end

	local vf = Instance.new("Folder")
	vf.Name = "AquariumVisuals_" .. player.UserId
	vf.Parent = Workspace

	playerState[player] = {
		PlotIdx = assignedPlot,
		Cash = 0,
		Fish = {},
		PendingFish = nil,
		VisualFolder = vf,
	}
	AquariumService.Sync(player)
end

function AquariumService.CleanupPlayer(player)
	local st = playerState[player]
	if st then
		if st.PlotIdx and plotOwners[st.PlotIdx] == player then
			plotOwners[st.PlotIdx] = nil
			updatePlotSign(st.PlotIdx, tostring(st.PlotIdx))
		end
		if st.VisualFolder then st.VisualFolder:Destroy() end
	end
	playerState[player] = nil
end

function AquariumService.RollCatch(player, fishDef, luckBonus)
	local st = playerState[player]
	if not st then return nil end

	local sizeRoll = rollWeighted(GameConfig.SizeRolls, luckBonus or 0)
	local mutRoll = rollWeighted(GameConfig.MutationRolls, luckBonus or 0)
	local rarityMult = GameConfig.RarityMultipliers[fishDef.Rarity] or 1
	local cashPerSec = GameConfig.Aquarium.ZoneBaseCashPerSec * rarityMult * sizeRoll.Mult * mutRoll.Mult
	local sellValue = cashPerSec * GameConfig.Aquarium.SellSecondsMultiplier

	local caught = {
		Id = fishDef.Id,
		Name = fishDef.Name,
		Rarity = fishDef.Rarity,
		Size = sizeRoll.Name,
		Scale = sizeRoll.Scale,
		Mutation = mutRoll.Name,
		DisplayColor = mutRoll.Color or fishDef.Color,
		CashPerSec = cashPerSec,
		SellValue = sellValue,
	}

	local isFull = (#st.Fish >= GameConfig.Aquarium.MaxSlots)
	local lowestVal = math.huge
	if isFull then
		for _, f in ipairs(st.Fish) do
			if f.CashPerSec < lowestVal then lowestVal = f.CashPerSec end
		end
		st.PendingFish = caught
	else
		table.insert(st.Fish, caught)
		AquariumService.RefreshVisuals(player)
		AquariumService.Sync(player)
	end

	return {
		Fish = caught,
		AquariumFull = isFull,
		LowestDiff = isFull and (cashPerSec - lowestVal) or 0,
	}
end

function AquariumService.HandleAction(player, action, arg)
	local st = playerState[player]
	if not st then return end

	if action == "Sell" then
		local idx = tonumber(arg)
		if idx and st.Fish[idx] then
			local removed = table.remove(st.Fish, idx)
			st.Cash += removed.SellValue
			AquariumService.RefreshVisuals(player)
			AquariumService.Sync(player)
		end
	elseif action == "ReplaceLowest" and st.PendingFish then
		local lowestIdx, lowestVal = 1, math.huge
		for i, f in ipairs(st.Fish) do
			if f.CashPerSec < lowestVal then lowestVal = f.CashPerSec; lowestIdx = i end
		end
		local old = st.Fish[lowestIdx]
		if old then st.Cash += old.SellValue end
		st.Fish[lowestIdx] = st.PendingFish
		st.PendingFish = nil
		AquariumService.RefreshVisuals(player)
		AquariumService.Sync(player)
	elseif action == "SellPending" and st.PendingFish then
		st.Cash += st.PendingFish.SellValue
		st.PendingFish = nil
		AquariumService.Sync(player)
	end
end

task.spawn(function()
	while true do
		task.wait(1)
		for player, st in pairs(playerState) do
			local inc = AquariumService.GetIncomePerSec(player)
			if inc > 0 then
				st.Cash += inc
				AquariumService.Sync(player)
			end
		end
	end
end)

Players.PlayerAdded:Connect(AquariumService.InitPlayer)
Players.PlayerRemoving:Connect(AquariumService.CleanupPlayer)
for _, p in ipairs(Players:GetPlayers()) do
	AquariumService.InitPlayer(p)
end

return AquariumService
