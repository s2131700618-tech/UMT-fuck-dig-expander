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

local rangeEnabled = false
local perfEnabled = false

local savedSizes = {}
local savedPerfAttrs = {}

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SwitchPanelGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 999
screenGui.Parent = playerGui

local function clampToScreen(targetFrame, targetX, targetY)
	local camera = workspace.CurrentCamera
	local viewSize = camera and camera.ViewportSize or Vector2.new(1280, 720)
	local frameSize = targetFrame.AbsoluteSize

	local minX = 0
	local minY = 0
	local maxX = math.max(0, viewSize.X - frameSize.X)
	local maxY = math.max(0, viewSize.Y - frameSize.Y)

	local clampedX = math.clamp(targetX, minX, maxX)
	local clampedY = math.clamp(targetY, minY, maxY)

	return UDim2.new(0, clampedX, 0, clampedY)
end

local function makeDraggable(dragHandle, targetFrame)
	local dragging = false
	local dragOrigin = nil
	local frameOriginAbs = nil

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragOrigin = input.Position
			frameOriginAbs = targetFrame.AbsolutePosition
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and frameOriginAbs and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragOrigin
			local nextX = frameOriginAbs.X + delta.X
			local nextY = frameOriginAbs.Y + delta.Y
			targetFrame.Position = clampToScreen(targetFrame, nextX, nextY)
		end
	end)
end

local floatBtn = Instance.new("TextButton")
floatBtn.Name = "FloatingToggleBtn"
floatBtn.Size = UDim2.new(0, 88, 0, 36)
floatBtn.Position = UDim2.new(0, 20, 0.5, 0)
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
frame.Size = UDim2.new(0, 232, 0, 256)
frame.Position = UDim2.new(0.5, -116, 0.5, -128)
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
dragBar.Text = "  Ultra 挖掘擴大器 V0.2Ω"
dragBar.TextColor3 = Color3.fromRGB(255, 255, 255)
dragBar.TextScaled = true
dragBar.Font = Enum.Font.GothamBold
dragBar.TextXAlignment = Enum.TextXAlignment.Left
dragBar.ZIndex = 11
dragBar.Parent = frame

local dragCorner = Instance.new("UICorner")
dragCorner.CornerRadius = UDim.new(0, 10)
dragCorner.Parent = dragBar

-- 範圍區（上限 1000）
local box = Instance.new("TextBox")
box.Name = "RangeBox"
box.Size = UDim2.new(0.42, 0, 0, 34)
box.Position = UDim2.new(0.05, 0, 0, 38)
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

local rangeBtn = Instance.new("TextButton")
rangeBtn.Name = "RangeSwitchButton"
rangeBtn.Size = UDim2.new(0.46, 0, 0, 34)
rangeBtn.Position = UDim2.new(0.49, 0, 0, 38)
rangeBtn.BackgroundColor3 = Color3.fromRGB(210, 60, 60)
rangeBtn.BorderSizePixel = 0
rangeBtn.Text = "範圍：關"
rangeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
rangeBtn.TextScaled = true
rangeBtn.Font = Enum.Font.GothamBold
rangeBtn.ZIndex = 12
rangeBtn.Parent = frame

local rangeBtnCorner = Instance.new("UICorner")
rangeBtnCorner.CornerRadius = UDim.new(0, 6)
rangeBtnCorner.Parent = rangeBtn

-- 速度/強度區（上限各 100）
local speedBox = Instance.new("TextBox")
speedBox.Name = "SpeedBox"
speedBox.Size = UDim2.new(0.43, 0, 0, 32)
speedBox.Position = UDim2.new(0.05, 0, 0, 84)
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
hardBox.Size = UDim2.new(0.43, 0, 0, 32)
hardBox.Position = UDim2.new(0.52, 0, 0, 84)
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
hintLabel.Position = UDim2.new(0.05, 0, 0, 120)
hintLabel.BackgroundTransparency = 1
hintLabel.Text = "左：DrillSpeedPct / 右：DrillHardnessPct"
hintLabel.TextColor3 = Color3.fromRGB(185, 195, 210)
hintLabel.TextScaled = true
hintLabel.Font = Enum.Font.Gotham
hintLabel.ZIndex = 11
hintLabel.Parent = frame

local perfBtn = Instance.new("TextButton")
perfBtn.Name = "PerfSwitchButton"
perfBtn.Size = UDim2.new(0.9, 0, 0, 44)
perfBtn.Position = UDim2.new(0.05, 0, 0, 146)
perfBtn.BackgroundColor3 = Color3.fromRGB(210, 60, 60)
perfBtn.BorderSizePixel = 0
perfBtn.Text = "速度/強度：關"
perfBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
perfBtn.TextScaled = true
perfBtn.Font = Enum.Font.GothamBold
perfBtn.ZIndex = 12
perfBtn.Parent = frame

local perfBtnCorner = Instance.new("UICorner")
perfBtnCorner.CornerRadius = UDim.new(0, 8)
perfBtnCorner.Parent = perfBtn

local statusLabel = Instance.new("TextLabel")
statusLabel.Name = "StatusLabel"
statusLabel.Size = UDim2.new(0.9, 0, 0, 36)
statusLabel.Position = UDim2.new(0.05, 0, 0, 198)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "範圍上限 1000 / 速強上限 100 / 螢幕邊界限制"
statusLabel.TextColor3 = Color3.fromRGB(155, 175, 200)
statusLabel.TextScaled = true
statusLabel.Font = Enum.Font.Gotham
statusLabel.ZIndex = 11
statusLabel.Parent = frame

task.defer(function()
	floatBtn.Position = clampToScreen(floatBtn, floatBtn.AbsolutePosition.X, floatBtn.AbsolutePosition.Y)
	frame.Position = clampToScreen(frame, frame.AbsolutePosition.X, frame.AbsolutePosition.Y)
end)

makeDraggable(floatBtn, floatBtn)
makeDraggable(dragBar, frame)

floatBtn.MouseButton1Click:Connect(function()
	frame.Visible = not frame.Visible
	if frame.Visible then
		floatBtn.BackgroundColor3 = Color3.fromRGB(45, 110, 210)
		frame.Position = UDim2.new(0.5, -116, 0.5, -128)
	else
		floatBtn.BackgroundColor3 = Color3.fromRGB(90, 95, 110)
	end
end)

local function getSearchRoot()
	return workspace:FindFirstChild("Vehicles") or workspace
end

local function applyRangeToPart(part)
	if not part or not part:IsA("BasePart") or not part.Parent then return end
	if not savedSizes[part] then
		savedSizes[part] = part.Size
	end
	local origSize = savedSizes[part]
	pcall(function()
		part.Size = Vector3.new(rangeValue, rangeValue, origSize.Z)
	end)
end

local function restoreRangeParts()
	for part, oldSize in pairs(savedSizes) do
		if part and part.Parent then
			pcall(function()
				part.Size = oldSize
			end)
		end
	end
	table.clear(savedSizes)
end

local function applyRangeOnce()
	local root = getSearchRoot()
	for _, obj in ipairs(root:GetDescendants()) do
		if obj:IsA("BasePart") and obj.Name == targetPartName then
			applyRangeToPart(obj)
		end
	end
end

local function applyPerfToFolder(folder)
	if not folder or not folder:IsA("Folder") or folder.Name ~= "PerformanceFolder" or not folder.Parent then return end
	local curSpeed = folder:GetAttribute("DrillSpeedPct")
	local curHard = folder:GetAttribute("DrillHardnessPct")
	if curSpeed ~= nil or curHard ~= nil then
		if not savedPerfAttrs[folder] then
			savedPerfAttrs[folder] = {
				DrillSpeedPct = curSpeed,
				DrillHardnessPct = curHard,
			}
		end
		pcall(function()
			if curSpeed ~= nil then
				folder:SetAttribute("DrillSpeedPct", speedValue)
			end
			if curHard ~= nil then
				folder:SetAttribute("DrillHardnessPct", hardnessValue)
			end
		end)
	end
end

local function restorePerfAttrs()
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

local function applyPerfOnce()
	local root = getSearchRoot()
	for _, obj in ipairs(root:GetDescendants()) do
		if obj:IsA("Folder") and obj.Name == "PerformanceFolder" then
			applyPerfToFolder(obj)
		end
	end
end

workspace.DescendantAdded:Connect(function(desc)
	if rangeEnabled and desc:IsA("BasePart") and desc.Name == targetPartName then
		task.delay(0.35, function()
			if rangeEnabled and desc and desc.Parent then
				applyRangeToPart(desc)
			end
		end)
	elseif perfEnabled and desc:IsA("Folder") and desc.Name == "PerformanceFolder" then
		task.delay(0.35, function()
			if perfEnabled and desc and desc.Parent then
				applyPerfToFolder(desc)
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
	if rangeEnabled then
		rangeBtn.Text = "範圍：開 (" .. tostring(rangeValue) .. ")"
	end
	if rangeEnabled then
		applyRangeOnce()
	end
end)

speedBox.FocusLost:Connect(function()
	local n = tonumber(speedBox.Text)
	if n and n >= 0 then
		speedValue = math.clamp(n, 0, 100)
	end
	speedBox.Text = tostring(speedValue)
	if perfEnabled then
		applyPerfOnce()
	end
end)

hardBox.FocusLost:Connect(function()
	local n = tonumber(hardBox.Text)
	if n and n >= 0 then
		hardnessValue = math.clamp(n, 0, 100)
	end
	hardBox.Text = tostring(hardnessValue)
	if perfEnabled then
		applyPerfOnce()
	end
end)

rangeBtn.MouseButton1Click:Connect(function()
	rangeEnabled = not rangeEnabled
	if rangeEnabled then
		rangeBtn.Text = "範圍：開 (" .. tostring(rangeValue) .. ")"
		rangeBtn.BackgroundColor3 = Color3.fromRGB(50, 170, 90)
		applyRangeOnce()
	else
		rangeBtn.Text = "範圍：關"
		rangeBtn.BackgroundColor3 = Color3.fromRGB(210, 60, 60)
		restoreRangeParts()
	end
end)

perfBtn.MouseButton1Click:Connect(function()
	perfEnabled = not perfEnabled
	if perfEnabled then
		perfBtn.Text = "速度/強度：開"
		perfBtn.BackgroundColor3 = Color3.fromRGB(50, 170, 90)
		applyPerfOnce()
	else
		perfBtn.Text = "速度/強度：關"
		perfBtn.BackgroundColor3 = Color3.fromRGB(210, 60, 60)
		restorePerfAttrs()
	end
end)
