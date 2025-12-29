local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local mouse = player:GetMouse()

-- Chequeo Blox Fruits
if game.PlaceId ~= 2753915549 then
    warn("❌ Este script solo funciona en Blox Fruits!")
    return
end

-- Variables
local autoGunsEnabled = false
local fruitStealEnabled = false
local gachaLuckEnabled = false
local tradeFreezeEnabled = false

local gunConn, stealConn, gachaConn

-- Lista frutas buenas para Gacha Luck
local goodFruits = {"Dragon", "Leopard", "Kitsune", "Dough", "Venom", "Shadow", "Control", "Spirit", "Mammoth", "T-Rex", "Gravity"}

-- Posiciones Zioles por Sea
local ziolesPos = {
    [1] = CFrame.new(1404, 16, 4407),
    [2] = CFrame.new(-5331, 1.4, -12),
    [3] = CFrame.new(-12473, 3.5, -7510)
}

-- GUI PRINCIPAL (estilo Redz: negro/rojo, draggable)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "WoodBroHub"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 450, 0, 550)
mainFrame.Position = UDim2.new(0.5, -225, 0.5, -275)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 15)
corner.Parent = mainFrame

-- Título draggable
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 60)
titleBar.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
titleBar.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 15)
titleCorner.Parent = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 1, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "🔥 WOOD BRO HUB v1.0 🔥"
titleLabel.TextColor3 = Color3.new(1, 1, 1)
titleLabel.TextScaled = true
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Parent = titleBar

-- Scroll para features
local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -20, 1, -80)
scroll.Position = UDim2.new(0, 10, 0, 70)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 8
scroll.Parent = mainFrame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 10)
layout.Parent = scroll

-- Función crear toggle
local function createToggle(name, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 50)
    frame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    frame.Parent = scroll

    local cr = Instance.new("UICorner")
    cr.CornerRadius = UDim.new(0, 10)
    cr.Parent = frame

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextScaled = true
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.25, 0, 0.8, 0)
    btn.Position = UDim2.new(0.7, 0, 0.1, 0)
    btn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    btn.Text = "OFF"
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamBold
    btn.Parent = frame

    local btnCr = Instance.new("UICorner")
    btnCr.CornerRadius = UDim.new(0, 8)
    btnCr.Parent = btn

    local toggled = false
    btn.MouseButton1Click:Connect(function()
        toggled = not toggled
        btn.Text = toggled and "ON" or "OFF"
        btn.BackgroundColor3 = toggled and Color3.fromRGB(0, 200, 0) or Color3.fromRGB(200, 0, 0)
        callback(toggled)
    end)
    btn.TouchTap:Connect(function()
        toggled = not toggled
        btn.Text = toggled and "ON" or "OFF"
        btn.BackgroundColor3 = toggled and Color3.fromRGB(0, 200, 0) or Color3.fromRGB(200, 0, 0)
        callback(toggled)
    end)
end

-- Drag GUI
local dragging = false
local dragInput, dragStart, startPos

titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end
end)

titleBar.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- AUTO GUNS (disparo automático + munición infinita)
createToggle("Auto Guns (Auto Fire + Inf Ammo)", function(enabled)
    autoGunsEnabled = enabled
    if enabled then
        if gunConn then gunConn:Disconnect() end
        gunConn = RunService.Heartbeat:Connect(function()
            pcall(function()
                local tool = player.Character:FindFirstChildOfClass("Tool")
                if tool and tool:FindFirstChild("Handle") and tool:FindFirstChild("GunScript") then
                    tool.GunScript.Server.Disabled = false
                    tool.GunScript.Client.Disabled = false
                    -- Auto fire
                    if mouse.Target then
                        tool:Activate()
                    end
                    -- Inf ammo bypass
                    if tool:FindFirstChild("Ammo") then
                        tool.Ammo.Value = 9999
                    end
                end
            end)
        end)
    else
        if gunConn then gunConn:Disconnect() end
    end
end)

-- FRUIT STEALER
createToggle("Fruit Stealer (Roba frutas ajenas)", function(enabled)
    fruitStealEnabled = enabled
    if enabled then
        if stealConn then stealConn:Disconnect() end
        stealConn = RunService.Heartbeat:Connect(function()
            pcall(function()
                local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                if root then
                    for _, v in pairs(Workspace:GetChildren()) do
                        if v:IsA("Tool") and v:FindFirstChild("Handle") and v.Handle:FindFirstChild("Mesh") then
                            local dist = (root.Position - v.Handle.Position).Magnitude
                            if dist > 10 then
                                v.Handle.CFrame = root.CFrame * CFrame.new(0, 5, 0)
                            end
                        end
                    end
                end
            end)
        end)
    else
        if stealConn then stealConn:Disconnect() end
    end
end)

-- GACHA LUCK (roll hasta Mythical)
createToggle("Gacha Luck (Roll hasta Mythical)", function(enabled)
    gachaLuckEnabled = enabled
    if enabled then
        if gachaConn then gachaConn:Disconnect() end
        local sea = player.Data.Level.Value < 700 and 1 or player.Data.Level.Value < 1500 and 2 or 3
        local root = player.Character:FindFirstChild("HumanoidRootPart")
        if root then root.CFrame = ziolesPos[sea] end
        
        gachaConn = RunService.Heartbeat:Connect(function()
            pcall(function()
                if player.Data.Beli.Value < 750000 then return end
                local fruit = ReplicatedStorage.Remotes.CommF_:InvokeServer("PurchaseDealer", true)
                if fruit and fruit ~= "" then
                    if table.find(goodFruits, fruit) then
                        print("🎉 MYTHICAL OBTENIDA: " .. fruit)
                        gachaLuckEnabled = false
                        return
                    else
                        ReplicatedStorage.Remotes.CommF_:InvokeServer("StoreFruit", fruit, "")
                    end
                end
            end)
        end)
    else
        if gachaConn then gachaConn:Disconnect() end
    end
end)

-- TRADE FREEZE + AUTO ACCEPT (experimental)
createToggle("Trade Freeze + Auto Accept", function(enabled)
    tradeFreezeEnabled = enabled
    if enabled then
        -- Freeze target (necesitas mirar al jugador)
        spawn(function()
            while tradeFreezeEnabled do
                task.wait()
                local target = mouse.Target and mouse.Target.Parent
                if target and target:FindFirstChild("HumanoidRootPart") then
                    target.HumanoidRootPart.Anchored = true
                end
            end
        end)
        -- Auto accept trade (detecta remote)
        ReplicatedStorage.Remotes.CommF_:InvokeServer("TradeAccept")
    else
        -- Unanchor todos
        for _, plr in pairs(Players:GetPlayers()) do
            if plr.Character then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                if hrp then hrp.Anchored = false end
            end
        end
    end
end)

-- Final
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 20)
end)
