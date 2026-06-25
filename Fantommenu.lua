if game:GetService("CoreGui"):FindFirstChild("TsumCleanGui") then
    game:GetService("CoreGui").TsumCleanGui:Destroy()
end

local Gui = Instance.new("ScreenGui", game:GetService("CoreGui"))
Gui.Name = "TsumCleanGui"
Gui.ResetOnSpawn = false

-- Главная панель (Фантомный неоновый стиль)
local Frame = Instance.new("Frame", Gui)
Frame.Size = UDim2.new(0, 230, 0, 305)
Frame.Position = UDim2.new(0.6, 0, 0.2, 0)
Frame.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
Frame.BackgroundTransparency = 0.25
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true
Frame.ClipsDescendants = true

local Corner = Instance.new("UICorner", Frame)
Corner.CornerRadius = UDim.new(0, 12)

local Stroke = Instance.new("UIStroke", Frame)
Stroke.Color = Color3.fromRGB(70, 60, 105)
Stroke.Thickness = 1.5
Stroke.Transparency = 0.4

local Title = Instance.new("TextLabel", Frame)
Title.Size = UDim2.new(1, -40, 0, 35)
Title.Position = UDim2.new(0, 0, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "   PHANTOM ESP"
Title.TextColor3 = Color3.fromRGB(190, 180, 230)
Title.Font = Enum.Font.Code
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left

local ESP_Cache = {}
local Config = { Master = false, Legendary = false, Epic = false, Rare = false, Common = false, Outlines = false }

-- Проверка английских и русских названий редкостей
local function getRarityFromHierarchy(obj)
    local current = obj
    local nameAccumulator = ""
    for i = 1, 3 do
        if not current then break end
        nameAccumulator = nameAccumulator .. " " .. string.lower(current.Name)
        current = current.Parent
    end
    
    if string.find(nameAccumulator, "legend") or string.find(nameAccumulator, "легенд") then return "Legendary", Color3.fromRGB(255, 180, 0), "[LEGENDARY]" end
    if string.find(nameAccumulator, "epic") or string.find(nameAccumulator, "эпик") then return "Epic", Color3.fromRGB(160, 50, 255), "[EPIC]" end
    if string.find(nameAccumulator, "rare") or string.find(nameAccumulator, "редк") then return "Rare", Color3.fromRGB(0, 160, 255), "[RARE]" end
    if string.find(nameAccumulator, "common") or string.find(nameAccumulator, "обыч") then return "Common", Color3.fromRGB(180, 190, 200), "[COMMON]" end
    return nil
end

local function applyESP(obj)
    if ESP_Cache[obj] then return end
    local rarity, color, prefix = getRarityFromHierarchy(obj)
    if not rarity then return end
    
    local targetPart = obj:IsA("BasePart") and obj or (obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart"))
    if not targetPart then return end

    -- BillboardGui настроен на бесконечную дистанцию и масштабирование
    local bGui = Instance.new("BillboardGui", targetPart)
    bGui.AlwaysOnTop = true
    bGui.Size = UDim2.new(0, 100, 0, 30) -- Фиксированный размер контейнера
    bGui.SizeOffset = Vector2.new(0, 0)
    bGui.StudsOffset = Vector3.new(0, 3, 0)
    bGui.MaxDistance = math.huge -- Отключаем ограничение по дистанции полностью
    bGui.DistanceScaleMode = Enum.DistanceScaleMode.ViewerInWorld -- Делает текст видимым на ЛЮБОМ расстоянии
    
    local txt = Instance.new("TextLabel", bGui)
    txt.Size = UDim2.new(1, 0, 1, 0)
    txt.BackgroundTransparency = 1
    txt.Text = prefix .. "\n" .. obj.Name 
    txt.TextColor3 = color
    txt.TextStrokeTransparency = 0.4
    txt.TextStrokeColor3 = Color3.fromRGB(5, 5, 10)
    txt.Font = Enum.Font.Code
    txt.TextSize = 13
    txt.TextScaled = false -- Защита от размытия текста на дистанции
    
    -- Силуэт-подсветка
    local hl = Instance.new("Highlight", obj)
    hl.FillColor = color
    hl.OutlineColor = color
    hl.FillTransparency = 0.75
    hl.OutlineTransparency = 0.2
    
    ESP_Cache[obj] = {Gui = bGui, Hl = hl, Rarity = rarity}
    bGui.Enabled = (Config.Master and Config[rarity])
    hl.Enabled = (Config.Master and Config[rarity] and Config.Outlines)
end

local function refreshAll()
    for obj, v in pairs(ESP_Cache) do 
        if v.Gui then v.Gui:Destroy() end
        if v.Hl then v.Hl:Destroy() end 
    end
    ESP_Cache = {}
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj.Name ~= "Part" and obj.Name ~= "MeshPart" then 
            applyESP(obj) 
        end
    end
end

local ButtonContainer = Instance.new("Frame", Frame)
ButtonContainer.Size = UDim2.new(1, 0, 1, -35)
ButtonContainer.Position = UDim2.new(0, 0, 0, 35)
ButtonContainer.BackgroundTransparency = 1
ButtonContainer.ClipsDescendants = true

local buttonY = 8
local function createToggle(name, configKey, activeGlowColor)
    local btn = Instance.new("TextButton", ButtonContainer)
    btn.Size = UDim2.new(0, 210, 0, 30)
    btn.Position = UDim2.new(0, 10, 0, buttonY)
    btn.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    btn.BackgroundTransparency = 0.3
    btn.Text = name .. " [OFF]"
    btn.TextColor3 = Color3.fromRGB(220, 220, 240)
    btn.Font = Enum.Font.Code
    btn.TextSize = 12
    
    local btnCorner = Instance.new("UICorner", btn)
    btnCorner.CornerRadius = UDim.new(0, 8)

    local bStroke = Instance.new("UIStroke", btn)
    bStroke.Color = Color3.fromRGB(60, 55, 85)
    bStroke.Thickness = 1.2

    btn.MouseButton1Click:Connect(function()
        Config[configKey] = not Config[configKey]
        if Config[configKey] then
            btn.BackgroundColor3 = activeGlowColor
            btn.BackgroundTransparency = 0.5
            btn.Text = name .. " [ON]"
            bStroke.Color = activeGlowColor
        else
            btn.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
            btn.BackgroundTransparency = 0.3
            btn.Text = name .. " [OFF]"
            bStroke.Color = Color3.fromRGB(60, 55, 85)
        end
        
        for _, v in pairs(ESP_Cache) do
            if v.Gui then v.Gui.Enabled = (Config.Master and Config[v.Rarity]) end
            if v.Hl then v.Hl.Enabled = (Config.Master and Config[v.Rarity] and Config.Outlines) end
        end
    end)
    buttonY = buttonY + 34
end

createToggle("MASTER MATRIX", "Master", Color3.fromRGB(0, 220, 140))
createToggle("LEGENDARY ITEMS", "Legendary", Color3.fromRGB(255, 180, 0))
createToggle("EPIC ITEMS", "Epic", Color3.fromRGB(160, 50, 255))
createToggle("RARE ITEMS", "Rare", Color3.fromRGB(0, 160, 255))
createToggle("COMMON ITEMS", "Common", Color3.fromRGB(180, 190, 200))
createToggle("SHOW OUTLINES", "Outlines", Color3.fromRGB(255, 70, 120))

local RefBtn = Instance.new("TextButton", ButtonContainer)
RefBtn.Size = UDim2.new(0, 210, 0, 30)
RefBtn.Position = UDim2.new(0, 10, 0, buttonY)
RefBtn.BackgroundColor3 = Color3.fromRGB(65, 45, 105) 
RefBtn.BackgroundTransparency = 0.4
RefBtn.Text = "REFRESH SCAN"
RefBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
RefBtn.Font = Enum.Font.Code
RefBtn.TextSize = 12

local RefCorner = Instance.new("UICorner", RefBtn)
RefCorner.CornerRadius = UDim.new(0, 8)

local RefStroke = Instance.new("UIStroke", RefBtn)
RefStroke.Color = Color3.fromRGB(110, 80, 190)
RefStroke.Thickness = 1.2

RefBtn.MouseButton1Click:Connect(function()
    refreshAll()
end)

-- Кнопка Скрыть/Открыть меню [ ^ ] / [ v ]
local MinBtn = Instance.new("TextButton", Frame)
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -35, 0, 2)
MinBtn.BackgroundTransparency = 1
MinBtn.Text = "^"
MinBtn.TextColor3 = Color3.fromRGB(160, 150, 200)
MinBtn.Font = Enum.Font.Code
MinBtn.TextSize = 16

local collapsed = false
MinBtn.MouseButton1Click:Connect(function()
    collapsed = not collapsed
    if collapsed then
        ButtonContainer.Visible = false 
        Frame:TweenSize(UDim2.new(0, 230, 0, 35), "Out", "Quad", 0.2, true)
        MinBtn.Text = "v"
    else
        Frame:TweenSize(UDim2.new(0, 230, 0, 305), "Out", "Quad", 0.2, true)
        task.wait(0.2)
        ButtonContainer.Visible = true 
        MinBtn.Text = "^"
    end
end)

workspace.DescendantAdded:Connect(function(obj)
    if obj:IsA("Model") and obj.Name ~= "Part" and obj.Name ~= "MeshPart" then
        task.wait(0.5)
        applyESP(obj)
    end
end)

task.spawn(refreshAll)
