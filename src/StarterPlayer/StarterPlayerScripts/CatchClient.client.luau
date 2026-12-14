local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local SteerLure = Remotes:WaitForChild("SteerLure")
local PullTap = Remotes:WaitForChild("PullTap")
local CatchState = Remotes:WaitForChild("CatchState")
local CancelDrop = Remotes:WaitForChild("CancelDrop")
local AquariumAction = Remotes:WaitForChild("AquariumAction")
local PlayerDataSync = Remotes:WaitForChild("PlayerDataSync")

local gui = Instance.new("ScreenGui")
gui.Name = "DeepCatchHUD"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local cashLabel = Instance.new("TextLabel")
cashLabel.Size = UDim2.fromOffset(220, 48)
cashLabel.Position = UDim2.fromOffset(16, 16)
cashLabel.BackgroundColor3 = Color3.fromRGB(15, 22, 35)
cashLabel.BackgroundTransparency = 0.25
cashLabel.TextColor3 = Color3.fromRGB(115, 245, 130)
cashLabel.Font = Enum.Font.GothamBlack
cashLabel.TextScaled = true
cashLabel.Text = "$0 (+$0/s)"
cashLabel.Parent = gui
Instance.new("UICorner", cashLabel).CornerRadius = UDim.new(0, 10)

local aqBtn = Instance.new("TextButton")
aqBtn.Size = UDim2.fromOffset(160, 48)
aqBtn.Position = UDim2.new(0, 16, 1, -68)
aqBtn.BackgroundColor3 = Color3.fromRGB(25, 145, 235)
aqBtn.TextColor3 = Color3.new(1, 1, 1)
aqBtn.Font = Enum.Font.GothamBold
aqBtn.TextScaled = true
aqBtn.Text = "Aquarium (0/10)"
aqBtn.Parent = gui
Instance.new("UICorner", aqBtn).CornerRadius = UDim.new(0, 10)

local aqPanel = Instance.new("Frame")
aqPanel.Size = UDim2.fromOffset(340, 360)
aqPanel.Position = UDim2.new(0, 16, 1, -438)
aqPanel.BackgroundColor3 = Color3.fromRGB(18, 24, 36)
aqPanel.BackgroundTransparency = 0.1
aqPanel.Visible = false
aqPanel.Parent = gui
Instance.new("UICorner", aqPanel).CornerRadius = UDim.new(0, 12)

local aqList = Instance.new("ScrollingFrame")
aqList.Size = UDim2.new(1, -16, 1, -16)
aqList.Position = UDim2.fromOffset(8, 8)
aqList.BackgroundTransparency = 1
aqList.CanvasSize = UDim2.fromOffset(0, 0)
aqList.AutomaticCanvasSize = Enum.AutomaticSize.Y
aqList.Parent = aqPanel
local layout = Instance.new("UIListLayout", aqList)
layout.Padding = UDim.new(0, 6)

aqBtn.MouseButton1Click:Connect(function()
	aqPanel.Visible = not aqPanel.Visible
end)

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.fromOffset(360, 44)
statusLabel.Position = UDim2.new(0.5, -180, 0, 16)
statusLabel.BackgroundColor3 = Color3.fromRGB(15, 20, 30)
statusLabel.BackgroundTransparency = 0.25
statusLabel.TextColor3 = Color3.new(1, 1, 1)
statusLabel.Font = Enum.Font.GothamBold
statusLabel.TextScaled = true
statusLabel.Text = "Walk into a glowing pier gap to fish!"
statusLabel.Parent = gui
Instance.new("UICorner", statusLabel).CornerRadius = UDim.new(0, 10)

local cancelBtn = Instance.new("TextButton")
cancelBtn.Size = UDim2.fromOffset(130, 48)
cancelBtn.Position = UDim2.new(1, -150, 1, -68)
cancelBtn.Text = "CANCEL"
cancelBtn.Font = Enum.Font.GothamBold
cancelBtn.TextScaled = true
cancelBtn.BackgroundColor3 = Color3.fromRGB(220, 75, 75)
cancelBtn.TextColor3 = Color3.new(1, 1, 1)
cancelBtn.Visible = false
cancelBtn.Parent = gui
Instance.new("UICorner", cancelBtn).CornerRadius = UDim.new(0, 10)

local pullBtn = Instance.new("TextButton")
pullBtn.Size = UDim2.fromOffset(220, 80)
pullBtn.Position = UDim2.new(0.5, -110, 1, -110)
pullBtn.Text = "TAP FAST! (+Luck)"
pullBtn.Font = Enum.Font.GothamBlack
pullBtn.TextScaled = true
pullBtn.BackgroundColor3 = Color3.fromRGB(60, 205, 115)
pullBtn.TextColor3 = Color3.new(1, 1, 1)
pullBtn.Visible = false
pullBtn.Parent = gui
Instance.new("UICorner", pullBtn).CornerRadius = UDim.new(0, 16)

local revealFrame = Instance.new("Frame")
revealFrame.Size = UDim2.fromOffset(320, 210)
revealFrame.Position = UDim2.new(0.5, -160, 0.5, -105)
revealFrame.BackgroundColor3 = Color3.fromRGB(20, 28, 45)
revealFrame.Visible = false
revealFrame.Parent = gui
Instance.new("UICorner", revealFrame).CornerRadius = UDim.new(0, 14)

local revealTitle = Instance.new("TextLabel")
revealTitle.Size = UDim2.new(1, -16, 0, 44)
revealTitle.Position = UDim2.fromOffset(8, 10)
revealTitle.BackgroundTransparency = 1
revealTitle.TextColor3 = Color3.fromRGB(255, 230, 90)
revealTitle.Font = Enum.Font.GothamBlack
revealTitle.TextScaled = true
revealTitle.Parent = revealFrame

local revealBody = Instance.new("TextLabel")
revealBody.Size = UDim2.new(1, -16, 0, 86)
revealBody.Position = UDim2.fromOffset(8, 56)
revealBody.BackgroundTransparency = 1
revealBody.TextColor3 = Color3.new(1, 1, 1)
revealBody.Font = Enum.Font.GothamBold
revealBody.TextScaled = true
revealBody.Parent = revealFrame

local btnReplace = Instance.new("TextButton")
btnReplace.Size = UDim2.fromOffset(144, 44)
btnReplace.Position = UDim2.fromOffset(10, 154)
btnReplace.BackgroundColor3 = Color3.fromRGB(60, 205, 115)
btnReplace.TextColor3 = Color3.new(1, 1, 1)
btnReplace.Font = Enum.Font.GothamBold
btnReplace.TextScaled = true
btnReplace.Text = "Replace Lowest"
btnReplace.Visible = false
btnReplace.Parent = revealFrame
Instance.new("UICorner", btnReplace).CornerRadius = UDim.new(0, 8)

local btnSellPending = Instance.new("TextButton")
btnSellPending.Size = UDim2.fromOffset(144, 44)
btnSellPending.Position = UDim2.fromOffset(166, 154)
btnSellPending.BackgroundColor3 = Color3.fromRGB(235, 145, 45)
btnSellPending.TextColor3 = Color3.new(1, 1, 1)
btnSellPending.Font = Enum.Font.GothamBold
btnSellPending.TextScaled = true
btnSellPending.Text = "Sell"
btnSellPending.Visible = false
btnSellPending.Parent = revealFrame
Instance.new("UICorner", btnSellPending).CornerRadius = UDim.new(0, 8)

btnReplace.MouseButton1Click:Connect(function()
	AquariumAction:FireServer("ReplaceLowest")
	revealFrame.Visible = false
end)
btnSellPending.MouseButton1Click:Connect(function()
	AquariumAction:FireServer("SellPending")
	revealFrame.Visible = false
end)

local currentState = "Idle"
local activeLure = nil
local touchSteer = Vector2.zero
local dragStartPos = nil

cancelBtn.MouseButton1Click:Connect(function() CancelDrop:FireServer() end)
pullBtn.MouseButton1Click:Connect(function()
	if currentState == "Pulling" then PullTap:FireServer() end
end)

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.Space or input.UserInputType == Enum.UserInputType.MouseButton1 then
		if currentState == "Pulling" then PullTap:FireServer() end
	end
	if input.UserInputType == Enum.UserInputType.Touch then dragStartPos = input.Position end
end)

UserInputService.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch and dragStartPos then
		local delta = input.Position - dragStartPos
		touchSteer = (delta.Magnitude > 8) and Vector2.new(delta.X, -delta.Y).Unit or Vector2.zero
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch then
		dragStartPos = nil; touchSteer = Vector2.zero
	end
end)

PlayerDataSync.OnClientEvent:Connect(function(data)
	cashLabel.Text = string.format("$%d (+$%d/s)", data.Cash or 0, data.IncomePerSec or 0)
	local fishList = data.Fish or {}
	aqBtn.Text = string.format("Aquarium (%d/%d)", #fishList, data.MaxSlots or 10)

	for _, c in ipairs(aqList:GetChildren()) do
		if c:IsA("Frame") then c:Destroy() end
	end
	for i, f in ipairs(fishList) do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 38)
		row.BackgroundColor3 = Color3.fromRGB(32, 42, 62)
		row.Parent = aqList
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -86, 1, 0)
		lbl.Position = UDim2.fromOffset(8, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextColor3 = Color3.new(1, 1, 1)
		lbl.Font = Enum.Font.GothamBold
		lbl.TextScaled = true
		lbl.Text = string.format("%s (%s/%s) +$%d/s", f.Name, f.Size, f.Mutation, f.CashPerSec)
		lbl.Parent = row

		local sell = Instance.new("TextButton")
		sell.Size = UDim2.fromOffset(74, 30)
		sell.Position = UDim2.new(1, -78, 0, 4)
		sell.BackgroundColor3 = Color3.fromRGB(235, 145, 45)
		sell.TextColor3 = Color3.new(1, 1, 1)
		sell.Font = Enum.Font.GothamBold
		sell.TextScaled = true
		sell.Text = "Sell $" .. f.SellValue
		sell.Parent = row
		Instance.new("UICorner", sell).CornerRadius = UDim.new(0, 6)
		sell.MouseButton1Click:Connect(function()
			AquariumAction:FireServer("Sell", i)
		end)
	end
end)

local function showSequentialReveal(rollRes, luckPct)
	local f = rollRes.Fish
	revealFrame.Visible = true
	btnReplace.Visible = false
	btnSellPending.Visible = false
	revealTitle.Text = string.format("%s [%s]", f.Name, f.Rarity)
	revealBody.Text = string.format("Tap Luck: +%d%%\nRolling Size...", luckPct or 0)
	task.delay(0.55, function()
		if not revealFrame.Visible then return end
		revealBody.Text = string.format("Size: %s\nRolling Mutation...", f.Size)
		task.delay(0.55, function()
			if not revealFrame.Visible then return end
			revealBody.Text = string.format("Size: %s | Mutation: %s\nEarning: +$%d/sec", f.Size, f.Mutation, f.CashPerSec)
			if rollRes.AquariumFull then
				btnReplace.Visible = true
				btnSellPending.Visible = true
				btnReplace.Text = string.format("Swap (%+d/s)", rollRes.LowestDiff)
				btnSellPending.Text = "Sell $" .. f.SellValue
			else
				task.delay(2.2, function() revealFrame.Visible = false end)
			end
		end)
	end)
end

CatchState.OnClientEvent:Connect(function(data)
	currentState = data.State
	if data.Lure then activeLure = data.Lure end

	if currentState == "Dropping" or currentState == "Chasing" then
		cancelBtn.Visible = true
		pullBtn.Visible = false
		revealFrame.Visible = false
		statusLabel.Text = string.format("Depth: %dm | Bite: %d%%", data.Depth or 0, math.floor((data.Bite or 0) * 100))
	elseif currentState == "Pulling" then
		pullBtn.Visible = true
		if data.Thrashing then
			pullBtn.BackgroundColor3 = Color3.fromRGB(235, 65, 65)
			pullBtn.Text = "STOP! THRASHING!"
		else
			pullBtn.BackgroundColor3 = Color3.fromRGB(60, 205, 115)
			pullBtn.Text = "TAP FAST! (+Luck)"
		end
		statusLabel.Text = string.format("%s [%s] | Pull: %d%% | Tension: %d%% | Luck: +%d%%",
			data.FishName or "Fish", data.Rarity or "",
			math.floor((data.Progress or 0) * 100),
			math.floor((data.Tension or 0) * 100),
			data.LuckBonusPct or 0)
	elseif currentState == "Success" then
		currentState = "Idle"; activeLure = nil; pullBtn.Visible = false; cancelBtn.Visible = false
		statusLabel.Text = "Walk into a glowing pier gap to fish!"
		if data.RollResult then
			showSequentialReveal(data.RollResult, data.LuckBonusPct)
		end
	elseif currentState == "Snapped" or currentState == "Cancel" then
		local wasSnap = (currentState == "Snapped")
		currentState = "Idle"; activeLure = nil; pullBtn.Visible = false; cancelBtn.Visible = false
		statusLabel.Text = wasSnap and "LINE SNAPPED!" or "Walk into a glowing pier gap to fish!"
	end
end)

RunService.RenderStepped:Connect(function()
	if (currentState == "Dropping" or currentState == "Chasing" or currentState == "Pulling") and activeLure and activeLure.Parent then
		camera.CameraType = Enum.CameraType.Scriptable
		local targetPos = activeLure.Position
		camera.CFrame = CFrame.lookAt(targetPos + Vector3.new(0, 4, -36), targetPos)

		if currentState == "Dropping" or currentState == "Chasing" then
			local x, y = 0, 0
			if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then x -= 1 end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then x += 1 end
			if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then y += 1 end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then y -= 1 end
			local kb = Vector2.new(x, y)
			SteerLure:FireServer((kb.Magnitude > 0) and kb or touchSteer)
		end
	else
		if camera.CameraType == Enum.CameraType.Scriptable then
			camera.CameraType = Enum.CameraType.Custom
		end
	end
end)
