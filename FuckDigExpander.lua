local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("SwitchPanelGui")
if oldGui then
	oldGui:Destroy()
end

local targetPartName = "DrillZone"
local rangeValue = 12
local speedValue = 0.9
local hardnessValue = 0.93
local enabled = false
local savedSizes = {}
local savedPerfAttrs = {}

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SwitchPanelGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 999
screenGui.IgnoreGuiInset = true -- 忽略頂部狀態列偏移，讓座標計算更精準
screenGui.Parent = playerGui

-- 具備螢幕最大邊界限制的拖曳函式
local function makeDraggable(dragHandle, targetFrame)
	local dragging = false
	local dragOrigin = nil
	local frameOrigin = nil

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragOrigin = input.Position
			frameOrigin = targetFrame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragOrigin
			local viewportSize = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
			local frameSize = targetFrame.AbsoluteSize

			-- 換算目前實際像素座標
			local currentX = (frameOrigin.X.Scale * viewportSize.X) + frameOrigin.X.Offset + delta.X
			local currentY = (frameOrigin.Y.Scale * viewportSize.Y) + frameOrigin.Y.Offset + delta.Y

			-- 計算最大允許座標（螢幕寬高 - UI 自身寬高）
			local maxX = math.max(0, viewportSize.X - frameSize.X)
			local maxY = math.max(0, viewportSize.Y - frameSize.Y)

			-- 限制在 0 到最大座標之間
			local clampedX = math.clamp(currentX, 0, maxX)
			local clampedY = math.clamp(currentY, 0, maxY)

			targetFrame.Position = UDim2.new(0, clampedX, 0, clampedY)
		end
	end)
end

-- 懸浮開關按鈕：預設貼齊螢幕右側（距離右邊 16px，距離頂部 15%）
local floatBtn = Instance.new("TextButton")
floatBtn.Name = "FloatingToggleBtn"
floatBtn.Size = UDim2.new(0, 88, 0, 36)
floatBtn.Position = UDim2.new(1, -104, 0.15, 0)
floatBtn.BackgroundColor3 = Color3.fromRGB(45, 110, 210)
floatBtn.BorderSizePixel = 0
floatBtn.Text = "Toggle"
floatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
floatBtn.TextScaled = true
floatBtn.Font = Enum.Font.GothamBold
floatBtn.ZIndex = 20
floatBtn.Parent = screenGui

local floatCorner = Instance.new("UICorner")
floatCorner.CornerRadius = UDim.new(0, 8)
floatCorner.Parent = floatBtn

local frame = Instance.new("Frame")
frame.Name = "Panel"
frame.Size = UDim2.new(0, 300, 0, 212)
frame.Position = UDim2.new(0.5, -150, 0.5, -106)
frame.BackgroundColor3 = Color3.fromRGB(24, 27, 33)
frame.BorderSizePixel = 2
frame.BorderColor3 = Color3.fromRGB(130, 140, 160)
frame.Active = true
frame.Visible = true
frame.ZIndex = 10
frame.Parent = screenGui

local frameCorner = Instance.new("UICorner")
frameCorner.CornerRadius = UDim.new(0, 10)
frameCorner.Parent = frame

local dragBar = Instance.new("TextLabel")
dragBar.Name = "DragBar"
dragBar.Size = UDim2.new(1, 0, 0, 30)
dragBar.Position = UDim2.new(0, 0, 0, 0)
dragBar.BackgroundColor3 = Color3.fromRGB(45, 50, 62)
dragBar.BorderSizePixel = 0
dragBar.Text = "  Ultra 挖掘擴大器 V1.0"
dragBar.TextColor3 = Color3.fromRGB(255, 255, 255)
dragBar.TextScaled = true
dragBar.Font = Enum.Font.GothamBold
dragBar.TextXAlignment = Enum.TextXAlignment.Left
dragBar.ZIndex = 11
dragBar.Parent = frame

local dragCorner = Instance.new("UICorner")
dragCorner.CornerRadius = UDim.new(0, 10)
dragCorner.Parent = dragBar

local box = Instance.new("TextBox")
box.Name = "RangeBox"
box.Size = UDim2.new(0.9, 0, 0, 30)
box.Position = UDim2.new(0.05, 0, 0, 36)
box.BackgroundColor3 = Color3.fromRGB(15, 17, 21)
box.BorderColor3 = Color3.fromRGB(95, 105, 125)
box.Text = tostring(rangeValue)
box.TextColor3 = Color3.fromRGB(255, 255, 255)
box.TextScaled = true
box.Font = Enum.Font.GothamBold
box.ClearTextOnFocus = false
box.ZIndex = 11
box.Parent = frame

local boxCorner = Instance.new("UICorner")
boxCorner.CornerRadius = UDim.new(0, 6)
boxCorner.Parent = box

local speedBox = Instance.new("TextBox")
speedBox.Name = "SpeedBox"
speedBox.Size = UDim2.new(0.43, 0, 0, 30)
speedBox.Position = UDim2.new(0.05, 0, 0, 74)
speedBox.BackgroundColor3 = Color3.fromRGB(15, 17, 21)
speedBox.BorderColor3 = Color3.fromRGB(95, 105, 125)
speedBox.Text = tostring(speedValue)
speedBox.TextColor3 = Color3.fromRGB(140, 215, 255)
speedBox.TextScaled = true
speedBox.Font = Enum.Font.GothamBold
speedBox.ClearTextOnFocus = false
speedBox.ZIndex = 11
speedBox.Parent = frame

local speedCorner = Instance.new("UICorner")
speedCorner.CornerRadius = UDim.new(0, 6)
speedCorner.Parent = speedBox

local hardBox = Instance.new("TextBox")
hardBox.Name = "HardnessBox"
hardBox.Size = UDim2.new(0.43, 0, 0, 30)
hardBox.Position = UDim2.new(0.52, 0, 0, 74)
hardBox.BackgroundColor3 = Color3.fromRGB(15, 17, 21)
hardBox.BorderColor3 = Color3.fromRGB(95, 105, 125)
hardBox.Text = tostring(hardnessValue)
hardBox.TextColor3 = Color3.fromRGB(255, 200, 110)
hardBox.TextScaled = true
hardBox.Font = Enum.Font.GothamBold
hardBox.ClearTextOnFocus = false
hardBox.ZIndex = 11
hardBox.Parent = frame

local hardCorner = Instance.new("UICorner")
hardCorner.CornerRadius = UDim.new(0, 6)
hardCorner.Parent = hardBox

local hintLabel = Instance.new("TextLabel")
hintLabel.Name = "HintLabel"
hintLabel.Size = UDim2.new(0.9, 0, 0, 20)
hintLabel.Position = UDim2.new(0.05, 0, 0, 108)
hintLabel.BackgroundTransparency = 1
hintLabel.Text = "左：DrillSpeedPct / 右：DrillHardnessPct"
hintLabel.TextColor3 = Color3.fromRGB(185, 195, 210)
hintLabel.TextScaled = true
hintLabel.Font = Enum.Font.Gotham
hintLabel.ZIndex = 11
hintLabel.Parent = frame

local switchBtn = Instance.new("TextButton")
switchBtn.Name = "SwitchButton"
switchBtn.Size = UDim2.new(0.9, 0, 0, 66)
switchBtn.Position = UDim2.new(0.05, 0, 0, 134)
switchBtn.BackgroundColor3 = Color3.fromRGB(210, 60, 60)
switchBtn.BorderSizePixel = 0
switchBtn.Text = "開關：關閉"
switchBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
switchBtn.TextScaled = true
switchBtn.Font = Enum.Font.GothamBold
switchBtn.ZIndex = 12
switchBtn.Parent = frame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 8)
btnCorner.Parent = switchBtn

makeDraggable(floatBtn, floatBtn)
makeDraggable(dragBar, frame)

floatBtn.MouseButton1Click:Connect(function()
	frame.Visible = not frame.Visible
	if frame.Visible then
		floatBtn.BackgroundColor3 = Color3.fromRGB(45, 110, 210)
		frame.Position = UDim2.new(0.5, -150, 0.5, -106)
	else
		floatBtn.BackgroundColor3 = Color3.fromRGB(90, 95, 110)
	end
end)

local function applyToSinglePart(part)
	if not part or not part:IsA("BasePart") or not part.Parent then return end
	if not savedSizes[part] then
		savedSizes[part] = part.Size
	end
	pcall(function()
		part.Size = Vector3.new(rangeValue, rangeValue, 2)
	end)
end

local function applyPerfAttrs(searchRoot)
	for _, obj in ipairs(searchRoot:GetDescendants()) do
		if obj:IsA("Folder") and obj.Name == "PerformanceFolder" then
			local curSpeed = obj:GetAttribute("DrillSpeedPct")
			local curHard = obj:GetAttribute("DrillHardnessPct")
			if curSpeed ~= nil or curHard ~= nil then
				if not savedPerfAttrs[obj] then
					savedPerfAttrs[obj] = {
						DrillSpeedPct = curSpeed,
						DrillHardnessPct = curHard,
					}
				end
				pcall(function()
					if curSpeed ~= nil then
						obj:SetAttribute("DrillSpeedPct", speedValue)
					end
					if curHard ~= nil then
						obj:SetAttribute("DrillHardnessPct", hardnessValue)
					end
				end)
			end
		end
	end
end

local function restorePartsAndAttrs()
	for part, oldSize in pairs(savedSizes) do
		if part and part.Parent then
			pcall(function()
				part.Size = oldSize
			end)
		end
	end
	table.clear(savedSizes)

	for folder, oldAttrs in pairs(savedPerfAttrs) do
		if folder and folder.Parent then
			pcall(function()
				if oldAttrs.DrillSpeedPct ~= nil then
					folder:SetAttribute("DrillSpeedPct", oldAttrs.DrillSpeedPct)
				end
				if oldAttrs.DrillHardnessPct ~= nil then
					folder:SetAttribute("DrillHardnessPct", oldAttrs.DrillHardnessPct)
				end
			end)
		end
	end
	table.clear(savedPerfAttrs)
end

local function applyRangeXYZOnce()
	local vehiclesFolder = workspace:FindFirstChild("Vehicles")
	local searchRoot = vehiclesFolder or workspace

	for _, obj in ipairs(searchRoot:GetDescendants()) do
		if obj:IsA("BasePart") and obj.Name == targetPartName then
			applyToSinglePart(obj)
		end
	end
	applyPerfAttrs(searchRoot)
end

workspace.DescendantAdded:Connect(function(desc)
	if not enabled then return end
	if desc:IsA("BasePart") and desc.Name == targetPartName then
		task.delay(0.35, function()
			if enabled and desc and desc.Parent then
				applyToSinglePart(desc)
			end
		end)
	elseif desc:IsA("Folder") and desc.Name == "PerformanceFolder" then
		task.delay(0.35, function()
			if enabled and desc and desc.Parent then
				applyPerfAttrs(desc.Parent)
			end
		end)
	end
end)

box.FocusLost:Connect(function()
	local n = tonumber(box.Text)
	if n and n > 0 then
		rangeValue = math.clamp(n, 1, 1000)
	end
	box.Text = tostring(rangeValue)
	if enabled then
		applyRangeXYZOnce()
	end
end)

speedBox.FocusLost:Connect(function()
	local n = tonumber(speedBox.Text)
	if n and n >= 0 then
		speedValue = math.clamp(n, 0, 100)
	end
	speedBox.Text = tostring(speedValue)
	if enabled then
		applyRangeXYZOnce()
	end
end)

hardBox.FocusLost:Connect(function()
	local n = tonumber(hardBox.Text)
	if n and n >= 0 then
		hardnessValue = math.clamp(n, 0, 100)
	end
	hardBox.Text = tostring(hardnessValue)
	if enabled then
		applyRangeXYZOnce()
	end
end)

switchBtn.MouseButton1Click:Connect(function()
	enabled = not enabled
	if enabled then
		switchBtn.Text = "開關：開啟"
		switchBtn.BackgroundColor3 = Color3.fromRGB(50, 170, 90)
		applyRangeXYZOnce()
	else
		switchBtn.Text = "開關：關閉"
		switchBtn.BackgroundColor3 = Color3.fromRGB(210, 60, 60)
		restorePartsAndAttrs()
	end
end)
