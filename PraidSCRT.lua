if _G.PraidStealHubLoaded then return end
_G.PraidStealHubLoaded = true

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

-- Безопасный контейнер (без вылетов на Delta)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PraidSC_StealABrainrot_V6"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Глобальные настройки
local Options = {
    EspMode = "None", -- Скелет, Квадрат, Ник
    EspBrainrots = false,
    Invisibility = false,
    Fly = false,
    FlySpeed = 50,
    WalkSpeedActive = false,
    SpeedValue = 120
}

-- Улучшенный плавный Drag
local function makeDraggable(gui)
    local dragging, dragInput, dragStart, startPos
    gui.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = gui.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    gui.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            local targetPos = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            TweenService:Create(gui, TweenInfo.new(0.15, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {Position = targetPos}):Play()
        end
    end)
end

-- Идеальный плавный неоновый перелив (Синий -> Серый -> Белый)
local function applyPraidGradient(textLabel)
    task.spawn(function()
        local counter = 0
        while textLabel and textLabel.Parent do
            RunService.RenderStepped:Wait()
            counter = counter + 0.015
            local t = math.sin(counter) * 0.5 + 0.5
            local color = Color3.fromRGB(0, 162, 255):Lerp(Color3.fromRGB(140, 150, 160), t)
            if t > 0.5 then
                color = Color3.fromRGB(140, 150, 160):Lerp(Color3.fromRGB(255, 255, 255), (t - 0.5) * 2)
            end
            textLabel.TextColor3 = color
        end
    end)
end

-- ====================================================================
-- ИНТЕРФЕЙС АВТОРИЗАЦИИ
-- ====================================================================
local AuthFrame = Instance.new("Frame")
AuthFrame.Size = UDim2.new(0, 340, 0, 260)
AuthFrame.Position = UDim2.new(0.5, -170, 0.5, -130) 
AuthFrame.BackgroundColor3 = Color3.fromRGB(8, 10, 16)
AuthFrame.BorderSizePixel = 0
AuthFrame.Parent = ScreenGui
makeDraggable(AuthFrame)

Instance.new("UICorner", AuthFrame).CornerRadius = UDim.new(0, 14)
local AuthStroke = Instance.new("UIStroke", AuthFrame)
AuthStroke.Color = Color3.fromRGB(0, 162, 255)
AuthStroke.Thickness = 2

local AuthLogo = Instance.new("TextLabel", AuthFrame)
AuthLogo.Size = UDim2.new(1, 0, 0, 40)
AuthLogo.Position = UDim2.new(0, 0, 0, 15)
AuthLogo.BackgroundTransparency = 1
AuthLogo.Text = "PRAID UI V6"
AuthLogo.Font = Enum.Font.GothamBlack
AuthLogo.TextSize = 28
applyPraidGradient(AuthLogo)

local GetKeyBtn = Instance.new("TextButton", AuthFrame)
GetKeyBtn.Size = UDim2.new(0, 280, 0, 42)
GetKeyBtn.Position = UDim2.new(0.5, -140, 0, 90)
GetKeyBtn.BackgroundColor3 = Color3.fromRGB(0, 136, 204)
GetKeyBtn.Text = "✈️ СКОПИРОВАТЬ ТЕЛЕГРАМ"
GetKeyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
GetKeyBtn.Font = Enum.Font.GothamBold
GetKeyBtn.TextSize = 13
Instance.new("UICorner", GetKeyBtn).CornerRadius = UDim.new(0, 8)

local PasswordBox = Instance.new("TextBox", AuthFrame)
PasswordBox.Size = UDim2.new(0, 280, 0, 38)
PasswordBox.Position = UDim2.new(0.5, -140, 0, 150)
PasswordBox.BackgroundColor3 = Color3.fromRGB(15, 19, 29)
PasswordBox.Text = ""
PasswordBox.PlaceholderText = "Введите секретный пароль..."
PasswordBox.TextColor3 = Color3.fromRGB(255, 255, 255)
PasswordBox.Font = Enum.Font.Gotham
PasswordBox.TextSize = 14
Instance.new("UICorner", PasswordBox).CornerRadius = UDim.new(0, 8)

local LoginBtn = Instance.new("TextButton", AuthFrame)
LoginBtn.Size = UDim2.new(0, 280, 0, 40)
LoginBtn.Position = UDim2.new(0.5, -140, 0, 205)
LoginBtn.BackgroundColor3 = Color3.fromRGB(0, 110, 255)
LoginBtn.Text = "ВОЙТИ В ХАБ"
LoginBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
LoginBtn.Font = Enum.Font.GothamBold
LoginBtn.TextSize = 14
Instance.new("UICorner", LoginBtn).CornerRadius = UDim.new(0, 8)

GetKeyBtn.MouseButton1Click:Connect(function()
    setclipboard("https://t.me/praidscript")
end)

-- ====================================================================
-- ОСНОВНОЙ ПЛАВНЫЙ МНОГОФУНКЦИОНАЛЬНЫЙ ХАБ
-- ====================================================================
local MainFrame = Instance.new("Frame")
local ToggleButton = Instance.new("Frame")

local function BuildMainHub()
    -- Плавающая кнопка переключения
    ToggleButton.Size = UDim2.new(0, 65, 0, 65)
    ToggleButton.Position = UDim2.new(0.02, 0, 0.3, 0)
    ToggleButton.BackgroundColor3 = Color3.fromRGB(8, 10, 15)
    ToggleButton.Parent = ScreenGui
    makeDraggable(ToggleButton)
    Instance.new("UICorner", ToggleButton).CornerRadius = UDim.new(1, 0)
    local tStroke = Instance.new("UIStroke", ToggleButton)
    tStroke.Color = Color3.fromRGB(0, 162, 255)
    tStroke.Thickness = 2

    local tText = Instance.new("TextLabel", ToggleButton)
    tText.Size = UDim2.new(1, 0, 1, 0)
    tText.BackgroundTransparency = 1
    tText.Text = "PRAID"
    tText.Font = Enum.Font.GothamBlack
    tText.TextSize = 12
    applyPraidGradient(tText)

    local tClick = Instance.new("TextButton", ToggleButton)
    tClick.Size = UDim2.new(1, 0, 1, 0)
    tClick.BackgroundTransparency = 1
    tClick.Text = ""

    -- Главная панель хаба
    MainFrame.Size = UDim2.new(0, 480, 0, 340)
    MainFrame.Position = UDim2.new(0.5, -240, 0.5, -170)
    MainFrame.BackgroundColor3 = Color3.fromRGB(7, 9, 14)
    MainFrame.Visible = false
    MainFrame.ClipsDescendants = true
    MainFrame.Parent = ScreenGui
    makeDraggable(MainFrame)
    Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)
    local mStroke = Instance.new("UIStroke", MainFrame)
    mStroke.Color = Color3.fromRGB(0, 162, 255)
    mStroke.Thickness = 1.5

    -- Анимация открытия/закрытия
    tClick.MouseButton1Click:Connect(function()
        if MainFrame.Visible then
            local tween = TweenService:Create(MainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Size = UDim2.new(0, 480, 0, 0)})
            tween:Play()
            tween.Completed:Connect(function() MainFrame.Visible = false end)
        else
            MainFrame.Size = UDim2.new(0, 480, 0, 0)
            MainFrame.Visible = true
            TweenService:Create(MainFrame, TweenInfo.new(0.25, Enum.EasingStyle.OutQuad, Enum.EasingDirection.Out), {Size = UDim2.new(0, 480, 0, 340)}):Play()
        end
    end)

    -- Шапка
    local Header = Instance.new("Frame", MainFrame)
    Header.Size = UDim2.new(1, 0, 0, 42)
    Header.BackgroundColor3 = Color3.fromRGB(11, 14, 22)
    Header.BorderSizePixel = 0
    Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 12)

    local HeaderLogo = Instance.new("TextLabel", Header)
    HeaderLogo.Size = UDim2.new(0, 250, 1, 0)
    HeaderLogo.Position = UDim2.new(0, 12, 0, 0)
    HeaderLogo.BackgroundTransparency = 1
    HeaderLogo.Text = "PRAID: Steal a Brainrot"
    HeaderLogo.Font = Enum.Font.GothamBlack
    HeaderLogo.TextSize = 14
    HeaderLogo.TextXAlignment = Enum.TextXAlignment.Left
    applyPraidGradient(HeaderLogo)

    -- Сайдбар категорий
    local Sidebar = Instance.new("Frame", MainFrame)
    Sidebar.Size = UDim2.new(0, 125, 1, -47)
    Sidebar.Position = UDim2.new(0, 0, 0, 47)
    Sidebar.BackgroundColor3 = Color3.fromRGB(9, 11, 18)
    Sidebar.BorderSizePixel = 0

    local Container = Instance.new("Frame", MainFrame)
    Container.Size = UDim2.new(1, -140, 1, -57)
    Container.Position = UDim2.new(0, 135, 0, 52)
    Container.BackgroundTransparency = 1

    local tabs = {}

    local function createTab(name)
        local page = Instance.new("ScrollingFrame", Container)
        page.Size = UDim2.new(1, 0, 1, 0)
        page.BackgroundTransparency = 1
        page.Visible = false
        page.CanvasSize = UDim2.new(0, 0, 0, 600)
        page.ScrollBarThickness = 2
        Instance.new("UIListLayout", page).Padding = UDim.new(0, 6)

        local tBtn = Instance.new("TextButton", Sidebar)
        tBtn.Size = UDim2.new(1, -10, 0, 34)
        tBtn.Position = UDim2.new(0, 5, 0, #tabs * 38 + 10)
        tBtn.BackgroundColor3 = Color3.fromRGB(16, 20, 32)
        tBtn.Text = name
        tBtn.TextColor3 = Color3.fromRGB(140, 150, 160)
        tBtn.Font = Enum.Font.GothamBold
        tBtn.TextSize = 11
        Instance.new("UICorner", tBtn).CornerRadius = UDim.new(0, 6)

        tBtn.MouseButton1Click:Connect(function()
            for _, t in pairs(tabs) do
                t.page.Visible = false
                TweenService:Create(t.btn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(16, 20, 32), TextColor3 = Color3.fromRGB(140, 150, 160)}):Play()
            end
            page.Visible = true
            TweenService:Create(tBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(0, 110, 255), TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
        end)

        table.insert(tabs, {page = page, btn = tBtn})
        if #tabs == 1 then
            page.Visible = true
            tBtn.BackgroundColor3 = Color3.fromRGB(0, 110, 255)
            tBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
        return page
    end

    local function addToggle(page, name, default, callback)
        local active = default
        local btn = Instance.new("TextButton", page)
        btn.Size = UDim2.new(1, -5, 0, 36)
        btn.BackgroundColor3 = active and Color3.fromRGB(22, 38, 28) or Color3.fromRGB(15, 18, 26)
        btn.Text = "  " .. name .. (active and ": ON" or ": OFF")
        btn.TextColor3 = active and Color3.fromRGB(70, 240, 70) or Color3.fromRGB(240, 70, 70)
        btn.Font = Enum.Font.GothamMedium
        btn.TextSize = 12
        btn.TextXAlignment = Enum.TextXAlignment.Left
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

        btn.MouseButton1Click:Connect(function()
            active = not active
            btn.Text = "  " .. name .. (active and ": ON" or ": OFF")
            TweenService:Create(btn, TweenInfo.new(0.15), {
                BackgroundColor3 = active and Color3.fromRGB(22, 38, 28) or Color3.fromRGB(15, 18, 26),
                TextColor3 = active and Color3.fromRGB(70, 240, 70) or Color3.fromRGB(240, 70, 70)
            }):Play()
            task.spawn(callback, active)
        end)
    end

    local function addDropdown(page, labelText, items, callback)
        local ddFrame = Instance.new("Frame", page)
        ddFrame.Size = UDim2.new(1, -5, 0, 38)
        ddFrame.BackgroundColor3 = Color3.fromRGB(16, 20, 30)
        Instance.new("UICorner", ddFrame).CornerRadius = UDim.new(0, 6)
        
        local lbl = Instance.new("TextLabel", ddFrame)
        lbl.Size = UDim2.new(0, 140, 1, 0)
        lbl.Position = UDim2.new(0, 10, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = labelText
        lbl.TextColor3 = Color3.fromRGB(200, 200, 200)
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 11
        lbl.TextXAlignment = Enum.TextXAlignment.Left

        local btn = Instance.new("TextButton", ddFrame)
        btn.Size = UDim2.new(1, -160, 1, -8)
        btn.Position = UDim2.new(0, 150, 0, 4)
        btn.BackgroundColor3 = Color3.fromRGB(28, 35, 50)
        btn.Text = items[1] or "Выбрать..."
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 11
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

        btn.MouseButton1Click:Connect(function()
            local current = table.find(items, btn.Text) or 0
            local nextIndex = (current % #items) + 1
            local selected = items[nextIndex] or "None"
            btn.Text = selected
            callback(selected)
        end)
    end

    -- Создаем указанные категории
    local StealTab = createTab("Украсть")
    local EspTab = createTab("ESP")
    local TpTab = createTab("Телепорт")
    local HackTab = createTab("Хак")

    -- ====================================================================
    -- ЛОГИКА ФУНКЦИЙ: КАТЕГОРИЯ «УКРАСТЬ»
    -- ====================================================================
    local targetBrainrotName = ""
    
    -- Функция сканирования топовых брейнотов (> 100k)
    local function getTopBrainrots()
        local top = {}
        pcall(function()
            local folder = workspace:FindFirstChild("Brainrots") or workspace:FindFirstChild("Map") or workspace
            for _, obj in pairs(folder:GetDescendants()) do
                if obj:IsA("Model") and obj:FindFirstChild("HumanoidRootPart") then
                    -- Проверка доходности (у каждого плейса свое свойство, проверяем распространенные)
                    local value = obj:FindFirstChild("Value") or obj:FindFirstChild("Income") or obj:FindFirstChild("Stat")
                    if value and value.Value >= 100000 then
                        table.insert(top, obj.Name .. " ($" .. tostring(math.floor(value.Value/1000)) .. "k/s)")
                    elseif string.match(obj.Name:lower(), "gigachad") or string.match(obj.Name:lower(), "sigma") then
                        table.insert(top, obj.Name) -- Страховочный вариант по имени модели
                    end
                end
            end
        end)
        if #top == 0 then top = {"Sigma Brainrot", "Skibidi King", "Gigachad"} end
        return top
    end

    addDropdown(StealTab, "Выбрать брайнота:", getTopBrainrots(), function(selected)
        targetBrainrotName = string.split(selected, " (")[1]
    end)

    -- Невидимость
    addToggle(StealTab, "Невидимость для кражи", false, function(state)
        Options.Invisibility = state
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("LowerTorso") or char:FindFirstChild("Torso") then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") or part:IsA("Decal") then
                    part.Transparency = state and 1 or 0
                end
            end
        end
    end)

    -- ====================================================================
    -- ЛОГИКА ФУНКЦИЙ: КАТЕГОРИЯ «ESP»
    -- ====================================================================
    addDropdown(EspTab, "Режим ESP игроков:", {"None", "Skeleton", "Box", "Name"}, function(mode)
        Options.EspMode = mode
    end)

    addToggle(EspTab, "Подсветка Брейнотов (>100k)", false, function(state)
        Options.EspBrainrots = state
    end)

    -- Потоковый рендеринг ESP без лагов
    RunService.RenderStepped:Connect(function()
        -- ESP Игроков
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local root = p.Character.HumanoidRootPart
                
                -- Режим Box (Квадрат)
                local box = root:FindFirstChild("PraidBox")
                if Options.EspMode == "Box" then
                    if not box then
                        local highlight = Instance.new("Highlight")
                        highlight.Name = "PraidBox"
                        highlight.FillColor = Color3.fromRGB(0, 162, 255)
                        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                        highlight.FillTransparency = 0.6
                        highlight.Parent = root
                    end
                else
                    if root:FindFirstChild("PraidBox") then root.PraidBox:Destroy() end
                end

                -- Режим Name (Ник)
                local bb = root:FindFirstChild("PraidName")
                if Options.EspMode == "Name" or Options.EspMode == "Skeleton" then
                    if not bb then
                        local billboard = Instance.new("BillboardGui", root)
                        billboard.Name = "PraidName"
                        billboard.Size = UDim2.new(0, 100, 0, 30)
                        billboard.AlwaysOnTop = true
                        billboard.StudsOffset = Vector3.new(0, 3, 0)
                        
                        local tl = Instance.new("TextLabel", billboard)
                        tl.Size = UDim2.new(1, 0, 1, 0)
                        tl.BackgroundTransparency = 1
                        tl.Text = p.DisplayName
                        tl.TextColor3 = Color3.fromRGB(255, 255, 255)
                        tl.Font = Enum.Font.GothamBold
                        tl.TextSize = 10
                    end
                else
                    if root:FindFirstChild("PraidName") then root.PraidName:Destroy() end
                end
            end
        end

        -- ESP Топовых Брейнотов
        if Options.EspBrainrots then
            pcall(function()
                local folder = workspace:FindFirstChild("Brainrots") or workspace
                for _, obj in pairs(folder:GetDescendants()) do
                    if obj:IsA("Model") and obj:FindFirstChild("HumanoidRootPart") and not obj.HumanoidRootPart:FindFirstChild("BrotEsp") then
                        local val = obj:FindFirstChild("Value") or obj:FindFirstChild("Income")
                        if (val and val.Value >= 100000) or string.match(obj.Name:lower(), "sigma") then
                            local hl = Instance.new("Highlight", obj.HumanoidRootPart)
                            hl.Name = "BrotEsp"
                            hl.FillColor = Color3.fromRGB(0, 255, 150)
                            hl.FillTransparency = 0.5
                        end
                    end
                end
            end)
        end
    end)

    -- ====================================================================
    -- ЛОГИКА ФУНКЦИЙ: КАТЕГОРИЯ «ТЕЛЕПОРТ»
    -- ====================================================================
    
    -- Получение списка игроков для ТП
    local function getPlayerNames()
        local list = {}
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then table.insert(list, p.Name) end
        end
        if #list == 0 then list = {"Нет игроков"} end
        return list
    end

    addDropdown(TpTab, "ТП к Базе игрока:", getPlayerNames(), function(target)
        pcall(function()
            local base = workspace.Bases:FindFirstChild(target) or workspace.Tycoons:FindFirstChild(target)
            if base and LocalPlayer.Character then
                LocalPlayer.Character.HumanoidRootPart.CFrame = base:GetPivot()
            end
        end)
    end)

    addDropdown(TpTab, "ТП к Брейноту (>100k):", getTopBrainrots(), function(target)
        local cleanName = string.split(target, " (")[1]
        pcall(function()
            for _, obj in pairs(workspace:GetDescendants()) do
                if obj:IsA("Model") and obj.Name == cleanName and obj:FindFirstChild("HumanoidRootPart") then
                    LocalPlayer.Character.HumanoidRootPart.CFrame = obj.HumanoidRootPart.CFrame + Vector3.new(0, 2, 0)
                    break
                end
            end
        end)
    end)

    addDropdown(TpTab, "ТП к игроку:", getPlayerNames(), function(target)
        pcall(function()
            local p = Players:FindFirstChild(target)
            if p and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                LocalPlayer.Character.HumanoidRootPart.CFrame = p.Character.HumanoidRootPart.CFrame
            end
        end)
    end)

    -- ====================================================================
    -- ЛОГИКА ФУНКЦИЙ: КАТЕГОРИЯ «ХАК»
    -- ====================================================================
    
    -- Чёрный экран игроку
    addDropdown(HackTab, "Включить BlackScreen:", getPlayerNames(), function(target)
        local p = Players:FindFirstChild(target)
        if p and p:FindFirstChild("PlayerGui") then
            pcall(function()
                local scr = Instance.new("ScreenGui", p.PlayerGui)
                local fr = Instance.new("Frame", scr)
                fr.Size = UDim2.new(1, 0, 1, 0)
                fr.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                fr.Active = true
            end)
        end
    end)

    -- Защищенный Флай (Bypass Anti-Cheat AirCheck)
    addToggle(HackTab, "Безопасный Полет (Fly)", false, function(state)
        Options.Fly = state
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then return end

        if state then
            local bv = Instance.new("BodyVelocity", root)
            bv.Name = "PraidFlyVelocity"
            bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            bv.Velocity = Vector3.new(0, 0.1, 0) -- Крошечный вектор для имитации нахождения на земле

            task.spawn(function()
                while Options.Fly and root and bv.Parent do
                    RunService.Heartbeat:Wait()
                    local camCF = workspace.CurrentCamera.CFrame
                    local dir = Vector3.new(0, 0, 0)
                    
                    if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + camCF.LookVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - camCF.LookVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - camCF.RightVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + camCF.RightVector end
                    
                    bv.Velocity = dir * Options.FlySpeed + Vector3.new(0, 0.05, 0)
                end
                bv:Destroy()
            end)
        else
            if root:FindFirstChild("PraidFlyVelocity") then root.PraidFlyVelocity:Destroy() end
        end
    end)

    -- Сверхбыстрый бег
    addToggle(HackTab, "Турбо Скорость Бега", false, function(state)
        Options.WalkSpeedActive = state
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.WalkSpeed = state and Options.SpeedValue or 16
        end
    end)

    -- Авто-коррекция скорости при респавне
    LocalPlayer.CharacterAdded:Connect(function(char)
        if Options.WalkSpeedActive then
            local hum = char:WaitForChild("Humanoid", 5)
            if hum then hum.WalkSpeed = Options.SpeedValue end
        end
    end)

    -- Анти-Лаг (Максимальная оптимизация памяти)
    addButton(HackTab, "Анти-Лаг (Очистка памяти)", function()
        pcall(function()
            settings().Physics.PhysicsEnvironmentalThrottle = Enum.EnviromentalPhysicsThrottle.Default
            for _, obj in pairs(workspace:GetDescendants()) do
                if obj:IsA("Texture") or obj:IsA("Decal") or obj:IsA("Clouds") then
                    obj:Destroy()
                elseif obj:IsA("BasePart") then
                    obj.CastShadow = false
                end
            end
        end)
    end)
end

-- Проверка пароля хаба
LoginBtn.MouseButton1Click:Connect(function()
    if PasswordBox.Text == "praidcheats66637888kks" then
        AuthFrame:Destroy()
        BuildMainHub()
    else
        PasswordBox.Text = ""
        PasswordBox.PlaceholderText = "НЕВЕРНЫЙ ПАРОЛЬ!"
    end
end)
