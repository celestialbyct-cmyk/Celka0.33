--[[
    Celka Client v1.7.1 (Color Update & Fling Adjust)
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local guiVisible = true
local flyEnabled = false
local espBoxEnabled = false
local espSkeletonEnabled = false
local flingEnabled = false
local speedGlitchEnabled = false
local rgbEnabled = false

local moveForwardFlag, moveBackwardFlag, moveLeftFlag, moveRightFlag, moveUpFlag, moveDownFlag = false, false, false, false, false, false

local accent = Color3.fromRGB(230, 50, 50)
local bgDark = Color3.fromRGB(12, 12, 12)
local textLight = Color3.fromRGB(240, 240, 245)

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CelkaClient_v171"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.Parent = CoreGui

local espStorage = Instance.new("Folder")
espStorage.Name = "CelkaESP_Storage"
espStorage.Parent = screenGui

-- Обновление элементов при смене цвета
local dynamicElements = {}
local function updateAccentColor(newColor)
    accent = newColor
    for _, obj in ipairs(dynamicElements) do
        if obj:IsA("UIStroke") then
            obj.Color = newColor
        elseif obj:IsA("TextButton") or obj:IsA("TextLabel") then
            if obj:GetAttribute("IsToggle") and obj:GetAttribute("Active") then
                obj.BackgroundColor3 = Color3.fromRGB(70, 25, 25) -- сохраняем тон подсвеченного табла
            else
                obj.TextColor3 = newColor
            end
        end
    end
end

-- RGB Поток
RunService.Heartbeat:Connect(function()
    if rgbEnabled then
        local hue = (tick() % 5) / 5
        updateAccentColor(Color3.fromHSV(hue, 0.8, 0.9))
    end
end)

-- УВЕДОМЛЕНИЯ
local notifyContainer = Instance.new("Frame")
notifyContainer.Size = UDim2.new(0, 250, 0, 400)
notifyContainer.Position = UDim2.new(0, 20, 1, -420)
notifyContainer.BackgroundTransparency = 1
notifyContainer.Parent = screenGui

local notifyLayout = Instance.new("UIListLayout")
notifyLayout.Parent = notifyContainer
notifyLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
notifyLayout.SortOrder = Enum.SortOrder.LayoutOrder
notifyLayout.Padding = UDim.new(0, 8)

local function showNotification(title, message)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 45)
    frame.BackgroundColor3 = bgDark
    frame.BackgroundTransparency = 0.1
    frame.Parent = notifyContainer
    
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)
    local stroke = Instance.new("UIStroke", frame)
    stroke.Color = accent; stroke.Thickness = 1
    table.insert(dynamicElements, stroke)
    
    local tLabel = Instance.new("TextLabel")
    tLabel.Size = UDim2.new(1, -10, 0, 18); tLabel.Position = UDim2.new(0, 10, 0, 4)
    tLabel.BackgroundTransparency = 1; tLabel.Text = title; tLabel.TextColor3 = accent
    tLabel.Font = Enum.Font.GothamBold; tLabel.TextSize = 12; tLabel.TextXAlignment = Enum.TextXAlignment.Left
    tLabel.Parent = frame
    table.insert(dynamicElements, tLabel)
    
    local mLabel = Instance.new("TextLabel")
    mLabel.Size = UDim2.new(1, -10, 0, 18); mLabel.Position = UDim2.new(0, 10, 0, 22)
    mLabel.BackgroundTransparency = 1; mLabel.Text = message; mLabel.TextColor3 = textLight
    mLabel.Font = Enum.Font.Gotham; mLabel.TextSize = 11; mLabel.TextXAlignment = Enum.TextXAlignment.Left
    mLabel.Parent = frame
    
    task.delay(3, function()
        local infoOut = TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
        local hideTween = TweenService:Create(frame, infoOut, {Position = UDim2.new(-1.3, 0, 0, 0), BackgroundTransparency = 1})
        hideTween:Play()
        hideTween.Completed:Connect(function() 
            frame:Destroy() 
        end)
    end)
end

-- ВАТЕРМАРКА
local watermark = Instance.new("Frame")
watermark.Size = UDim2.new(0, 210, 0, 25)
watermark.Position = UDim2.new(1, -225, 0, 35)
watermark.BackgroundColor3 = bgDark
watermark.Parent = screenGui
Instance.new("UICorner", watermark).CornerRadius = UDim.new(0, 4)
local wmStroke = Instance.new("UIStroke", watermark)
wmStroke.Color = accent; wmStroke.Thickness = 1
table.insert(dynamicElements, wmStroke)

local wmLabel = Instance.new("TextLabel")
wmLabel.Size = UDim2.new(1, 0, 1, 0); wmLabel.BackgroundTransparency = 1
wmLabel.Text = "celka.cc | mobile | FPS: --"; wmLabel.TextColor3 = textLight
wmLabel.TextSize = 11; wmLabel.Font = Enum.Font.Code; wmLabel.Parent = watermark

local fpsCount = 0
RunService.Heartbeat:Connect(function() fpsCount = fpsCount + 1 end)
task.spawn(function()
    while task.wait(1) do
        wmLabel.Text = "celka.cc | mobile | FPS: " .. tostring(fpsCount)
        fpsCount = 0
    end
end)

-- ОСНОВНОЙ ИНТЕРФЕЙС
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 45, 0, 45); toggleBtn.Position = UDim2.new(1, -60, 1, -60)
toggleBtn.BackgroundColor3 = bgDark; toggleBtn.Text = "CC"; toggleBtn.TextColor3 = accent
toggleBtn.Font = Enum.Font.GothamBold; toggleBtn.TextSize = 14; toggleBtn.Parent = screenGui
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(1, 0)
local tStroke = Instance.new("UIStroke", toggleBtn)
tStroke.Color = accent; tStroke.Thickness = 1.5
table.insert(dynamicElements, toggleBtn)
table.insert(dynamicElements, tStroke)

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 450, 0, 320); mainFrame.Position = UDim2.new(0.5, -225, 0.5, -160)
mainFrame.BackgroundColor3 = bgDark; mainFrame.Active = true; mainFrame.Draggable = true; mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 8)

toggleBtn.Activated:Connect(function()
    guiVisible = not guiVisible
    mainFrame.Visible = guiVisible
end)

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 120, 1, 0); sidebar.BackgroundColor3 = Color3.fromRGB(18, 18, 18); sidebar.Parent = mainFrame
Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 8)

local mainBtn = Instance.new("TextButton")
mainBtn.Size = UDim2.new(1, -10, 0, 30); mainBtn.Position = UDim2.new(0, 5, 0, 15)
mainBtn.Text = "Main"; mainBtn.TextColor3 = textLight; mainBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 40); mainBtn.Parent = sidebar

local espBtn = Instance.new("TextButton")
espBtn.Size = UDim2.new(1, -10, 0, 30); espBtn.Position = UDim2.new(0, 5, 0, 50)
espBtn.Text = "ESP"; espBtn.TextColor3 = textLight; espBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 25); espBtn.Parent = sidebar

local mainContent = Instance.new("Frame")
mainContent.Size = UDim2.new(1, -130, 1, -20); mainContent.Position = UDim2.new(0, 125, 0, 10)
mainContent.BackgroundTransparency = 1; mainContent.Parent = mainFrame

local espContent = Instance.new("Frame")
espContent.Size = UDim2.new(1, -130, 1, -20); espContent.Position = UDim2.new(0, 125, 0, 10)
espContent.BackgroundTransparency = 1; espContent.Visible = false; espContent.Parent = mainFrame

mainBtn.Activated:Connect(function()
    mainContent.Visible = true; espContent.Visible = false
    mainBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 40); espBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
end)

espBtn.Activated:Connect(function()
    mainContent.Visible = false; espContent.Visible = true
    espBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 40); mainBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
end)

local function createToggle(parent, text, pos, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 140, 0, 30); btn.Position = pos; btn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    btn.Text = text .. ": OFF"; btn.TextColor3 = textLight; btn.Font = Enum.Font.GothamSemibold; btn.TextSize = 11; btn.Parent = parent
    btn:SetAttribute("IsToggle", true)
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    
    local state = false
    btn.Activated:Connect(function()
        state = not state
        btn:SetAttribute("Active", state)
        btn.Text = text .. (state and ": ON" or ": OFF")
        btn.BackgroundColor3 = state and Color3.fromRGB(55, 35, 35) or Color3.fromRGB(30, 30, 35)
        showNotification(text, state and "Активировано" or "Выключено")
        callback(state)
    end)
    return btn
end

createToggle(mainContent, "Fly Mode", UDim2.new(0, 10, 0, 10), function(val) flyEnabled = val end)
createToggle(mainContent, "Touch Fling", UDim2.new(0, 10, 0, 45), function(val) flingEnabled = val end)
createToggle(mainContent, "Speed Glitch", UDim2.new(0, 10, 0, 80), function(val) speedGlitchEnabled = val end)

-- СЕКЦИЯ СМЕНЫ ЦВЕТОВ (Группа Main)
local colorLabel = Instance.new("TextLabel")
colorLabel.Size = UDim2.new(0, 200, 0, 20); colorLabel.Position = UDim2.new(0, 10, 0, 125)
colorLabel.BackgroundTransparency = 1; colorLabel.Text = "UI Theme Color:"; colorLabel.TextColor3 = textLight
colorLabel.Font = Enum.Font.GothamBold; colorLabel.TextSize = 12; colorLabel.TextXAlignment = Enum.TextXAlignment.Left
colorLabel.Parent = mainContent

local function createColorBtn(name, color, pos, isRgb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 65, 0, 28); b.Position = pos; b.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
    b.Text = name; b.TextColor3 = isRgb and Color3.fromRGB(200, 200, 200) or color; b.Font = Enum.Font.GothamBold; b.TextSize = 11; b.Parent = mainContent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
    
    b.Activated:Connect(function()
        rgbEnabled = isRgb
        if not isRgb then
            updateAccentColor(color)
        end
        showNotification("Theme Changed", "Установлен цвет: " .. name)
    end)
end

createColorBtn("Red", Color3.fromRGB(230, 50, 50), UDim2.new(0, 10, 0, 150), false)
createColorBtn("Blue", Color3.fromRGB(50, 120, 240), UDim2.new(0, 80, 0, 150), false)
createColorBtn("Green", Color3.fromRGB(50, 200, 100), UDim2.new(0, 150, 0, 150), false)
createColorBtn("RGB", Color3.fromRGB(255, 255, 255), UDim2.new(0, 220, 0, 150), true)

createToggle(espContent, "Box ESP", UDim2.new(0, 10, 0, 10), function(val) espBoxEnabled = val end)
createToggle(espContent, "Skeleton ESP", UDim2.new(0, 10, 0, 45), function(val) espSkeletonEnabled = val end)

-- ДЖОЙСТИК ФЛАЯ
local joyPanel = Instance.new("Frame")
joyPanel.Size = UDim2.new(0, 240, 0, 120); joyPanel.Position = UDim2.new(0.5, -120, 1, -150)
joyPanel.BackgroundTransparency = 1; joyPanel.Visible = false; joyPanel.Parent = screenGui

local function addJoy(text, pos, size, press, release)
    local b = Instance.new("TextButton")
    b.Size = size or UDim2.new(0, 45, 0, 45); b.Position = pos; b.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    b.Text = text; b.TextColor3 = textLight; b.Font = Enum.Font.GothamBold; b.Parent = joyPanel
    Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
    
    b.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then press() end
    end)
    b.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then release() end
    end)
end

addJoy("▲", UDim2.new(0.5, -22, 0, 0), nil, function() moveUpFlag = true end, function() moveUpFlag = false end)
addJoy("▼", UDim2.new(0.5, -22, 0, 70), nil, function() moveDownFlag = true end, function() moveDownFlag = false end)
addJoy("◀", UDim2.new(0, 20, 0.5, -22), nil, function() moveLeftFlag = true end, function() moveLeftFlag = false end)
addJoy("▶", UDim2.new(0, 175, 0.5, -22), nil, function() moveRightFlag = true end, function() moveRightFlag = false end)
addJoy("⬆", UDim2.new(0.5, 35, 0, 0), UDim2.new(0, 35, 0, 35), function() moveForwardFlag = true end, function() moveForwardFlag = false end)
addJoy("⬇", UDim2.new(0.5, -70, 0, 0), UDim2.new(0, 35, 0, 35), function() moveBackwardFlag = true end, function() moveBackwardFlag = false end)

-- ПОЛЕТ И ГЛИТЧ
local wasFlying = false
RunService.RenderStepped:Connect(function()
    joyPanel.Visible = flyEnabled
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    
    if flyEnabled and root and hum then
        wasFlying = true
        hum.PlatformStand = true
        local camCF = Camera.CFrame
        local dir = Vector3.new(0,0,0)
        
        if moveForwardFlag then dir = dir + camCF.LookVector end
        if moveBackwardFlag then dir = dir - camCF.LookVector end
        if moveLeftFlag then dir = dir - camCF.RightVector end
        if moveRightFlag then dir = dir + camCF.RightVector end
        if moveUpFlag then dir = dir + Vector3.new(0, 1, 0) end
        if moveDownFlag then dir = dir - Vector3.new(0, 1, 0) end
        
        root.Velocity = dir.Magnitude > 0 and dir.Unit * 60 or Vector3.new(0, 0, 0)
        root.CFrame = CFrame.new(root.Position, root.Position + camCF.LookVector)
    else
        if wasFlying and hum and root then
            wasFlying = false
            hum.PlatformStand = false
            root.Velocity = Vector3.new(0, 0, 0)
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end
        if hum then
            hum.WalkSpeed = speedGlitchEnabled and 100 or 16
        end
    end
end)

-- СТАБИЛИЗАЦИЯ И ХИТБОКС ДЛЯ TOUCH FLING (Фикс улетов персонажа)
local flingPart = nil
RunService.Heartbeat:Connect(function()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    
    if flingEnabled and root and char:FindFirstChildOfClass("Humanoid") and char:FindFirstChildOfClass("Humanoid").Health > 0 then
        -- Жестко держим собственную угловую скорость в нуле, чтобы тело не закручивало
        root.RotVelocity = Vector3.new(0, 0, 0)
        
        if not flingPart or not flingPart.Parent then
            flingPart = Instance.new("Part")
            flingPart.Name = "CelkaFling_Hitbox"
            flingPart.Size = Vector3.new(5, 5, 5)
            flingPart.Transparency = 1
            flingPart.CanCollide = false
            flingPart.Massless = true
            flingPart.Parent = char
            
            local weld = Instance.new("Weld")
            weld.Part0 = root
            weld.Part1 = flingPart
            weld.C0 = CFrame.new(0, 0, 0)
            weld.Parent = flingPart
        end
        
        -- Выносим вращение только на внешний объект, при этом смещаем его немного вперед по движению
        flingPart.RotVelocity = Vector3.new(0, 95000, 0)
        flingPart.Velocity = root.Velocity + Vector3.new(0, 0.1, 0)
        
        for _, part in ipairs(char:GetChildren()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    else
        if flingPart then
            flingPart:Destroy()
            flingPart = nil
        end
    end
end)

-- CORE ESP
local function updateESP()
    espStorage:ClearAllChildren()
    if not (espBoxEnabled or espSkeletonEnabled) then return end
    
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local char = p.Character
            local hum = char:FindFirstChildOfClass("Humanoid")
            local root = char.HumanoidRootPart
            
            if hum and hum.Health > 0 then
                if espBoxEnabled then
                    local box = Instance.new("BoxHandleAdornment")
                    box.Size = Vector3.new(4, 5.5, 2.5)
                    box.Color3 = accent
                    box.AlwaysOnTop = true
                    box.ZIndex = 5
                    box.Transparency = 0.6
                    box.Adornee = root
                    box.Parent = espStorage
                end
                
                if espSkeletonEnabled then
                    local function drawBone(partA, partB)
                        if partA and partB then
                            local a = Instance.new("CylinderHandleAdornment")
                            a.Height = (partA.Position - partB.Position).Magnitude
                            a.Radius = 0.15
                            a.Color3 = accent
                            a.AlwaysOnTop = true
                            a.ZIndex = 4
                            a.Transparency = 0.3
                            a.Adornee = partA
                            
                            RunService.RenderStepped:Connect(function()
                                if partA and partB and a.Parent then
                                    local mag = (partA.Position - partB.Position).Magnitude
                                    a.Height = mag
                                    a.CFrame = CFrame.new(Vector3.new(0,0,0), partB.Position - partA.Position) * CFrame.new(0, 0, -mag/2)
                                end
                            end)
                            a.Parent = espStorage
                        end
                    end
                    
                    local head = char:FindFirstChild("Head")
                    local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
                    local lArm = char:FindFirstChild("Left Arm") or char:FindFirstChild("LeftUpperArm")
                    local rArm = char:FindFirstChild("Right Arm") or char:FindFirstChild("RightUpperArm")
                    local lLeg = char:FindFirstChild("Left Leg") or char:FindFirstChild("LeftUpperLeg")
                    local rLeg = char:FindFirstChild("Right Leg") or char:FindFirstChild("RightUpperLeg")
                    
                    if torso then
                        if head then drawBone(torso, head) end
                        if lArm then drawBone(torso, lArm) end
                        if rArm then drawBone(torso, rArm) end
                        if lLeg then drawBone(torso, lLeg) end
                        if rLeg then drawBone(torso, rLeg) end
                    end
                end
            end
        end
    end
end

task.spawn(function()
    while task.wait(0.3) do
        pcall(updateESP)
    end
end)

showNotification("Celka Client", "Интерфейс обновлен. Добавлен выбор тем.")
