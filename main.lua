--========================================================
-- FENIX HUB | V5.1
-- Interface direta: somente funções do jogo atual.
-- Layout compacto, responsivo e sem menu lateral.
--========================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Estado persistente entre execuções: encerra conexões e módulo anterior.
_G.__FENIX_STATE = _G.__FENIX_STATE or {Connections = {}}
local previousState = _G.__FENIX_STATE
if previousState.Stop then pcall(previousState.Stop) end
for _, connection in ipairs(previousState.Connections or {}) do
    pcall(function() connection:Disconnect() end)
end
previousState.Connections = {}
previousState.Stop = nil

local VERSION = "V5.1"
local PLACE_ID = 74122653145285
local MODULE_URL = "https://raw.githubusercontent.com/scriptgif/fenix-hub/main/SteelFighters.lua"

local C = {
    Background = Color3.fromRGB(12, 12, 15),
    Panel = Color3.fromRGB(20, 20, 25),
    Card = Color3.fromRGB(29, 29, 36),
    CardHover = Color3.fromRGB(38, 31, 36),
    Red = Color3.fromRGB(225, 35, 55),
    RedDark = Color3.fromRGB(112, 20, 34),
    Orange = Color3.fromRGB(255, 125, 45),
    White = Color3.fromRGB(245, 245, 248),
    Muted = Color3.fromRGB(155, 155, 165),
    Green = Color3.fromRGB(65, 205, 115),
    Off = Color3.fromRGB(68, 68, 78)
}

for _, parent in ipairs({PlayerGui, game:GetService("CoreGui")}) do
    pcall(function()
        local old = parent:FindFirstChild("FenixHub")
        if old then old:Destroy() end
    end)
end

local function New(className, props, parent)
    local obj = Instance.new(className)
    for key, value in pairs(props or {}) do obj[key] = value end
    obj.Parent = parent
    return obj
end

local function Corner(parent, radius)
    New("UICorner", {CornerRadius = UDim.new(0, radius or 8)}, parent)
end

local function Outline(parent, color, thickness, transparency)
    New("UIStroke", {
        Color = color or C.Red,
        Thickness = thickness or 1,
        Transparency = transparency or 0.25
    }, parent)
end

local function Label(parent, value, size, color, font, xAlign)
    return New("TextLabel", {
        BackgroundTransparency = 1,
        Text = value or "",
        TextSize = size or 13,
        TextColor3 = color or C.White,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = xAlign or Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center
    }, parent)
end

local gui = New("ScreenGui", {
    Name = "FenixHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

local main = New("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(820, 520),
    BackgroundColor3 = C.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, gui)
Corner(main, 12)
Outline(main, C.Red, 1.4, 0.12)

local scale = New("UIScale", {Scale = 1}, main)
local function Resize()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    scale.Scale = math.clamp(math.min(viewport.X / 850, viewport.Y / 560), 0.42, 1)
end
Resize()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(Resize)
end

-- Cabeçalho
local header = New("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 62),
    BackgroundColor3 = Color3.fromRGB(34, 13, 19),
    BorderSizePixel = 0
}, main)
local accent = New("Frame", {
    Position = UDim2.new(0, 0, 1, -2),
    Size = UDim2.new(1, 0, 0, 2),
    BackgroundColor3 = C.Red,
    BorderSizePixel = 0
}, header)

local brand = Label(header, "🔥  FENIX HUB", 21, C.White, Enum.Font.GothamBlack)
brand.Position = UDim2.fromOffset(17, 7)
brand.Size = UDim2.fromOffset(260, 28)
local subtitle = Label(header, "FUNÇÕES DO JOGO  •  " .. VERSION, 9, C.Orange, Enum.Font.GothamBold)
subtitle.Position = UDim2.fromOffset(20, 36)
subtitle.Size = UDim2.fromOffset(250, 16)

local status = New("Frame", {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -58, 0.5, 0),
    Size = UDim2.fromOffset(94, 25),
    BackgroundColor3 = Color3.fromRGB(35, 55, 42),
    BorderSizePixel = 0
}, header)
Corner(status, 12)
local statusText = Label(status, "●  ONLINE", 9, C.Green, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
statusText.Size = UDim2.fromScale(1, 1)

local minimize = New("TextButton", {
    Position = UDim2.new(1, -43, 0, 14),
    Size = UDim2.fromOffset(30, 30),
    BackgroundColor3 = C.RedDark,
    Text = "—",
    TextColor3 = C.White,
    TextSize = 17,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = true
}, header)
Corner(minimize, 7)

-- Navegação lateral com páginas independentes.
local sidebar = New("Frame", {
    Name = "Sidebar",
    Position = UDim2.fromOffset(12, 76),
    Size = UDim2.new(0, 150, 1, -88),
    BackgroundColor3 = C.Panel,
    BorderSizePixel = 0
}, main)
Corner(sidebar, 9)

local sideLayout = New("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, sidebar)
New("UIPadding", {
    PaddingTop = UDim.new(0, 10),
    PaddingBottom = UDim.new(0, 10),
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8)
}, sidebar)

local sectionTitle = Label(main, "JOGO ATUAL", 14, C.Orange, Enum.Font.GothamBold)
sectionTitle.Position = UDim2.fromOffset(174, 72)
sectionTitle.Size = UDim2.new(1, -188, 0, 24)

local pageHost = New("Frame", {
    Name = "PageHost",
    Position = UDim2.fromOffset(166, 103),
    Size = UDim2.new(1, -178, 1, -115),
    BackgroundTransparency = 1
}, main)

local pages, pageLayouts, navButtons = {}, {}, {}
local currentPageName = "Jogo atual"
local currentPageContainer

local function CreatePage(name)
    if pages[name] then return pages[name] end
    local page = New("ScrollingFrame", {
        Name = "Page_" .. name:gsub("%W", ""),
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = C.Panel,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = C.Red,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false
    }, pageHost)
    Corner(page, 9)
    local pagePadding = New("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10)
    }, page)
    local pageGrid = New("UIGridLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        CellPadding = UDim2.fromOffset(9, 9),
        CellSize = UDim2.new(0.5, -7, 0, 88)
    }, page)
    pages[name] = page
    pageLayouts[name] = {Grid = pageGrid, Padding = pagePadding}
    page:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        local width = page.AbsoluteSize.X
        pageGrid.CellSize = width < 510 and UDim2.new(1, -2, 0, 88) or UDim2.new(0.5, -7, 0, 88)
    end)
    return page
end

local function ShowPage(name)
    local page = CreatePage(name)
    currentPageName = name
    currentPageContainer = page
    for pageName, pageObject in pairs(pages) do
        pageObject.Visible = pageName == name
    end
    sectionTitle.Text = string.upper(name)
    for buttonName, button in pairs(navButtons) do
        local selected = buttonName == name
        button.BackgroundColor3 = selected and C.RedDark or C.Card
        button.TextColor3 = selected and C.White or C.Muted
    end
end

for _, name in ipairs({"Jogo atual", "Combate", "Movimento", "Visual", "Settings", "Redes Sociais"}) do
    CreatePage(name)
end
ShowPage("Jogo atual")

local function AddNav(name, icon, order)
    local button = New("TextButton", {
        Name = "Nav_" .. name:gsub("%W", ""),
        LayoutOrder = order,
        Size = UDim2.new(1, 0, 0, 39),
        BackgroundColor3 = C.Card,
        Text = icon .. "   " .. name,
        TextColor3 = C.Muted,
        TextSize = 10,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false
    }, sidebar)
    Corner(button, 7)
    New("UIPadding", {PaddingLeft = UDim.new(0, 9)}, button)
    navButtons[name] = button
    button.Activated:Connect(function() ShowPage(name) end)
end

AddNav("Jogo atual", "⚒", 1)
AddNav("Combate", "✦", 2)
AddNav("Movimento", "➤", 3)
AddNav("Visual", "◉", 4)
AddNav("Settings", "⚙", 5)
AddNav("Redes Sociais", "◎", 6)
ShowPage("Jogo atual")

local function SetTargetPage(name)
    currentPageContainer = CreatePage(name or currentPageName)
end

local function AddCard(height)
    local card = New("Frame", {
        BackgroundColor3 = C.Card,
        BorderSizePixel = 0,
        ClipsDescendants = true
    }, currentPageContainer)
    Corner(card, 8)
    Outline(card, Color3.fromRGB(72, 48, 55), 1, 0.35)
    return card
end

local function AddInfo(options)
    options = options or {}
    local card = AddCard(78)
    local stripe = New("Frame", {
        Size = UDim2.new(0, 3, 1, 0),
        BackgroundColor3 = options.AccentColor or C.Orange,
        BorderSizePixel = 0
    }, card)
    local title = Label(card, options.Title or "INFORMAÇÃO", 12, C.White, Enum.Font.GothamBold)
    title.Position = UDim2.fromOffset(12, 8)
    title.Size = UDim2.new(1, -24, 0, 20)
    local description = Label(card, options.Description or "", 10, C.Muted, Enum.Font.Gotham)
    description.Position = UDim2.fromOffset(12, 31)
    description.Size = UDim2.new(1, -24, 0, 38)
    description.TextWrapped = true
    description.TextYAlignment = Enum.TextYAlignment.Top
    return {
        Card = card,
        Set = function(_, newTitle, newDescription)
            if not card.Parent then return end
            if newTitle ~= nil then title.Text = tostring(newTitle) end
            if newDescription ~= nil then description.Text = tostring(newDescription) end
        end
    }
end

local function AddButton(options)
    options = options or {}
    local card = AddCard(78)
    local title = Label(card, options.Text or "Ação", 12, C.White, Enum.Font.GothamSemibold)
    title.Position = UDim2.fromOffset(12, 8)
    title.Size = UDim2.new(1, -24, 0, 20)
    local description = Label(card, options.Description or "", 9, C.Muted)
    description.Position = UDim2.fromOffset(12, 29)
    description.Size = UDim2.new(1, -24, 0, 17)
    description.TextTruncate = Enum.TextTruncate.AtEnd
    local button = New("TextButton", {
        Position = UDim2.new(0, 12, 1, -27),
        Size = UDim2.new(1, -24, 0, 21),
        BackgroundColor3 = C.RedDark,
        Text = options.ButtonText or "EXECUTAR",
        TextColor3 = C.White,
        TextSize = 9,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = true
    }, card)
    Corner(button, 5)
    button.Activated:Connect(function()
        local ok, err = pcall(function()
            if type(options.Callback) == "function" then options.Callback() end
        end)
        if not ok then
            warn("[FENIX] Ação falhou:", err)
            button.Text = "ERRO"
            button.BackgroundColor3 = C.Red
        else
            button.Text = options.SuccessText or "CONCLUÍDO"
            button.BackgroundColor3 = Color3.fromRGB(32, 105, 60)
        end
        task.delay(1.2, function()
            if button.Parent then
                button.Text = options.ButtonText or "EXECUTAR"
                button.BackgroundColor3 = C.RedDark
            end
        end)
    end)
    return card
end

local function AddToggle(options)
    options = options or {}
    local enabled = options.Default == true
    local card = AddCard(68)
    local title = Label(card, options.Text or "Função", 12, C.White, Enum.Font.GothamSemibold)
    title.Position = UDim2.fromOffset(12, 8)
    title.Size = UDim2.new(1, -74, 0, 22)
    local description = Label(card, "", 9, C.Muted)
    description.Position = UDim2.fromOffset(12, 34)
    description.Size = UDim2.new(1, -24, 0, 18)
    description.TextTruncate = Enum.TextTruncate.AtEnd

    local switch = New("TextButton", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -10, 0, 10),
        Size = UDim2.fromOffset(52, 25),
        BackgroundColor3 = C.Off,
        Text = "",
        AutoButtonColor = false
    }, card)
    Corner(switch, 13)
    local knob = New("Frame", {
        Position = UDim2.fromOffset(4, 4),
        Size = UDim2.fromOffset(17, 17),
        BackgroundColor3 = C.White,
        BorderSizePixel = 0
    }, switch)
    Corner(knob, 9)
    local function Render()
        switch.BackgroundColor3 = enabled and Color3.fromRGB(35, 135, 75) or C.Off
        knob.Position = enabled and UDim2.new(1, -21, 0, 4) or UDim2.fromOffset(4, 4)
        description.Text = enabled and (options.EnabledDescription or "Ativado") or (options.DisabledDescription or "Desativado")
    end
    local function Set(value)
        value = value == true
        if value == enabled then return end
        enabled = value
        Render()
        if type(options.Callback) == "function" then
            local ok, err = pcall(options.Callback, enabled)
            if not ok then
                warn("[FENIX] Toggle falhou:", err)
                enabled = not enabled
                Render()
            end
        end
    end
    switch.Activated:Connect(function() Set(not enabled) end)
    Render()
    return {Set = Set, Get = function() return enabled end, Card = card}
end

local function AddSlider(options)
    options = options or {}
    local minimum = options.Min or 0
    local maximum = options.Max or 100
    local value = math.clamp(options.Default or minimum, minimum, maximum)
    local card = AddCard(78)
    local title = Label(card, options.Text or "Ajuste", 11, C.White, Enum.Font.GothamSemibold)
    title.Position = UDim2.fromOffset(12, 7)
    title.Size = UDim2.new(1, -88, 0, 20)
    local valueLabel = Label(card, tostring(value) .. (options.Suffix or ""), 10, C.Orange, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
    valueLabel.Position = UDim2.new(1, -76, 0, 7)
    valueLabel.Size = UDim2.fromOffset(64, 20)
    local track = New("TextButton", {
        Position = UDim2.new(0, 12, 0, 47),
        Size = UDim2.new(1, -24, 0, 9),
        BackgroundColor3 = C.Off,
        Text = "",
        AutoButtonColor = false
    }, card)
    Corner(track, 5)
    local fill = New("Frame", {
        Size = UDim2.new((value - minimum) / math.max(maximum - minimum, 1), 0, 1, 0),
        BackgroundColor3 = C.Red,
        BorderSizePixel = 0
    }, track)
    Corner(fill, 5)
    local knob = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new((value - minimum) / math.max(maximum - minimum, 1), 0, 0.5, 0),
        Size = UDim2.fromOffset(15, 15),
        BackgroundColor3 = C.Orange,
        BorderSizePixel = 0
    }, track)
    Corner(knob, 8)

    local dragging = false
    local function SetValue(nextValue, fire)
        value = math.clamp(math.floor(nextValue + 0.5), minimum, maximum)
        local alpha = (value - minimum) / math.max(maximum - minimum, 1)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, 0, 0.5, 0)
        valueLabel.Text = tostring(value) .. (options.Suffix or "")
        if fire and type(options.Callback) == "function" then
            local ok, err = pcall(options.Callback, value)
            if not ok then warn("[FENIX] Slider falhou:", err) end
        end
    end
    local function FromInput(inputX)
        local width = math.max(track.AbsoluteSize.X, 1)
        local alpha = math.clamp((inputX - track.AbsolutePosition.X) / width, 0, 1)
        SetValue(minimum + (maximum - minimum) * alpha, true)
    end
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            FromInput(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            FromInput(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    return {
        Get = function() return value end,
        Set = function(_, nextValue) SetValue(nextValue, true) end,
        Card = card
    }
end

-- API usada pelos módulos de jogos.
local Hub = {
    Colors = C,
    ScreenGui = gui,
    MainFrame = main,
    Pages = pages
}
function Hub.ShowPage(name)
    ShowPage(name or "Jogo atual")
end
function Hub.SetTitle(value)
    sectionTitle.Text = string.upper(tostring(value or currentPageName))
end
function Hub.ClearPage(name)
    local page = CreatePage(name or currentPageName)
    local layout = pageLayouts[name or currentPageName]
    for _, child in ipairs(page:GetChildren()) do
        if child ~= layout.Grid and child ~= layout.Padding then child:Destroy() end
    end
end
function Hub.CreateInfo(options)
    options = options or {}
    SetTargetPage(options.Page)
    return AddInfo(options)
end
function Hub.CreateButton(options)
    options = options or {}
    SetTargetPage(options.Page)
    return AddButton(options)
end
function Hub.CreateToggle(options)
    options = options or {}
    SetTargetPage(options.Page)
    return AddToggle(options)
end
function Hub.CreateSlider(options)
    options = options or {}
    SetTargetPage(options.Page)
    return AddSlider(options)
end
function Hub.Notify(message, isError)
    status.BackgroundColor3 = isError and C.RedDark or Color3.fromRGB(35, 55, 42)
    statusText.Text = isError and "●  ALERTA" or "●  OK"
    statusText.TextColor3 = isError and C.White or C.Green
    warn("[FENIX HUB] " .. tostring(message))
end

--========================================================
-- FUNÇÕES UNIVERSAIS REAIS
--========================================================
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")
local universalConnections = _G.__FENIX_STATE.Connections
local function Track(connection)
    table.insert(universalConnections, connection)
    return connection
end

local function CharacterParts()
    local character = LocalPlayer.Character
    if not character then return nil end
    return character, character:FindFirstChildOfClass("Humanoid"), character:FindFirstChild("HumanoidRootPart")
end

-- MOVIMENTO: sliders aplicam valores e reaplicam após respawn.
local walkSpeed, jumpPower, noclipEnabled = 16, 50, false
local originalCollision = {}
local function ApplyMovement()
    local character, humanoid = CharacterParts()
    if not character or not humanoid then return end
    humanoid.WalkSpeed = walkSpeed
    humanoid.UseJumpPower = true
    humanoid.JumpPower = jumpPower
end
Track(LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    ApplyMovement()
end))
Track(RunService.Stepped:Connect(function()
    if not noclipEnabled then return end
    local character = LocalPlayer.Character
    if not character then return end
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            if originalCollision[part] == nil then originalCollision[part] = part.CanCollide end
            part.CanCollide = false
        end
    end
end))
local function SetNoclip(state)
    noclipEnabled = state
    if not state then
        for part, oldValue in pairs(originalCollision) do
            if part and part.Parent then part.CanCollide = oldValue end
        end
        table.clear(originalCollision)
    end
end

Hub.CreateSlider({Page="Movimento",Text="WalkSpeed",Min=8,Max=100,Default=16,Suffix=" studs/s",Callback=function(v)
    walkSpeed=v; ApplyMovement()
end})
Hub.CreateSlider({Page="Movimento",Text="JumpPower",Min=20,Max=150,Default=50,Suffix="",Callback=function(v)
    jumpPower=v; ApplyMovement()
end})
Hub.CreateToggle({Page="Movimento",Text="NoClip",Description="Desativa colisões do personagem local.",Callback=SetNoclip})
Hub.CreateButton({Page="Movimento",Text="Restaurar movimento",Description="Volta WalkSpeed 16 e JumpPower 50.",ButtonText="RESTAURAR",Callback=function()
    walkSpeed,jumpPower=16,50; ApplyMovement()
end})

-- COMBATE: assistência de câmera local com filtros configuráveis.
local aimEnabled, teamCheck, wallCheck, ignoreDead = false, true, false, true
local aimPart, fovRadius, smoothness = "Head", 120, 0.18
local camera = workspace.CurrentCamera
local fov = New("Frame",{Name="FenixFOV",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),
    Size=UDim2.fromOffset(fovRadius*2,fovRadius*2),BackgroundTransparency=1,Visible=false,ZIndex=20},gui)
Corner(fov,999); Outline(fov,C.Orange,1,0.25)
local function IsVisible(targetPart, character)
    if not wallCheck then return true end
    local origin = workspace.CurrentCamera.CFrame.Position
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LocalPlayer.Character}
    local result = workspace:Raycast(origin,targetPart.Position-origin,params)
    return result and result.Instance and result.Instance:IsDescendantOf(character) or false
end
local function GetAimTarget()
    camera = workspace.CurrentCamera
    if not camera then return nil end
    local center = camera.ViewportSize/2
    local best, bestDistance
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local character = player.Character
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            local part = character:FindFirstChild(aimPart) or character:FindFirstChild("HumanoidRootPart")
            if part and (not ignoreDead or (humanoid and humanoid.Health>0))
                and (not teamCheck or LocalPlayer.Team == nil or player.Team ~= LocalPlayer.Team)
                and IsVisible(part,character) then
                local point,onScreen = camera:WorldToViewportPoint(part.Position)
                local distance=(Vector2.new(point.X,point.Y)-center).Magnitude
                if onScreen and distance<=fovRadius and (not bestDistance or distance<bestDistance) then
                    best,bestDistance=part,distance
                end
            end
        end
    end
    return best
end
Track(RunService.RenderStepped:Connect(function()
    camera=workspace.CurrentCamera
    if camera then
        fov.Position=UDim2.fromOffset(camera.ViewportSize.X/2,camera.ViewportSize.Y/2)
    end
    if aimEnabled and camera then
        local target=GetAimTarget()
        if target then
            camera.CFrame=camera.CFrame:Lerp(CFrame.lookAt(camera.CFrame.Position,target.Position),smoothness)
        end
    end
end))
Hub.CreateToggle({Page="Combate",Text="Aimbot suave (câmera)",Description="Ajuste local da câmera ao alvo dentro do FOV.",Callback=function(v)
    aimEnabled=v; fov.Visible=v
end})
Hub.CreateToggle({Page="Combate",Text="Mostrar círculo FOV",Description="Exibe o raio de seleção na tela.",Callback=function(v)
    fov.Visible=v or aimEnabled
end})
Hub.CreateSlider({Page="Combate",Text="Raio FOV",Min=40,Max=400,Default=120,Suffix=" px",Callback=function(v)
    fovRadius=v; fov.Size=UDim2.fromOffset(v*2,v*2)
end})
Hub.CreateSlider({Page="Combate",Text="Suavidade",Min=1,Max=50,Default=18,Suffix="%",Callback=function(v)
    smoothness=v/100
end})
Hub.CreateToggle({Page="Combate",Text="Team Check",Default=true,Callback=function(v) teamCheck=v end})
Hub.CreateToggle({Page="Combate",Text="Wall Check",Callback=function(v) wallCheck=v end})
Hub.CreateToggle({Page="Combate",Text="Ignorar mortos",Default=true,Callback=function(v) ignoreDead=v end})
Hub.CreateButton({Page="Combate",Text="Alternar parte de mira",Description="Alterna entre Head e HumanoidRootPart.",ButtonText="ALTERNAR",Callback=function()
    aimPart=aimPart=="Head" and "HumanoidRootPart" or "Head"
    Hub.Notify("Parte de mira: "..aimPart)
end})

-- VISUAL: Highlight e BillboardGui locais com limpeza automática.
local espEnabled, showNames, showDistance, showHealth = false, true, true, true
local espObjects={}
local function ClearESP()
    for player,entry in pairs(espObjects) do
        for _,object in pairs(entry) do
            if typeof(object)=="Instance" then pcall(function() object:Destroy() end) end
        end
        espObjects[player]=nil
    end
end
local function BuildESP(player)
    if player==LocalPlayer or not player.Character or espObjects[player] then return end
    local character=player.Character
    local highlight=New("Highlight",{Adornee=character,FillColor=C.Orange,OutlineColor=C.Red,FillTransparency=0.78,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop},character)
    local root=character:FindFirstChild("HumanoidRootPart")
    local billboard, textLabel
    if root then
        billboard=New("BillboardGui",{Adornee=root,Size=UDim2.fromOffset(170,42),StudsOffset=Vector3.new(0,3,0),AlwaysOnTop=true},gui)
        textLabel=New("TextLabel",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,TextColor3=C.White,TextStrokeTransparency=0.25,
            TextSize=11,Font=Enum.Font.GothamBold,TextWrapped=true},billboard)
    end
    local tracer=New("Frame",{Name="FenixTracer",AnchorPoint=Vector2.new(0,0.5),BackgroundColor3=C.Orange,
        BorderSizePixel=0,Visible=false,ZIndex=18},gui)
    espObjects[player]={Highlight=highlight,Billboard=billboard,Text=textLabel,Tracer=tracer,Character=character}
end
Track(RunService.RenderStepped:Connect(function()
    if not espEnabled then return end
    local camera=workspace.CurrentCamera
    if not camera then return end
    local _,_,myRoot=CharacterParts()
    for player,entry in pairs(espObjects) do
        local character=player.Character
        local root=character and character:FindFirstChild("HumanoidRootPart")
        local hum=character and character:FindFirstChildOfClass("Humanoid")
        if not character or not root or not entry.Tracer.Parent then
            for _,obj in pairs(entry) do if typeof(obj)=="Instance" then pcall(function() obj:Destroy() end) end end
            espObjects[player]=nil
        else
            if entry.Highlight then entry.Highlight.Adornee=character end
            if entry.Billboard then entry.Billboard.Adornee=root end
            local point,onScreen=camera:WorldToViewportPoint(root.Position)
            local center=Vector2.new(camera.ViewportSize.X/2,camera.ViewportSize.Y)
            local finish=Vector2.new(point.X,point.Y)
            local delta=finish-center
            entry.Tracer.Visible=onScreen
            entry.Tracer.Position=UDim2.fromOffset(center.X,center.Y)
            entry.Tracer.Size=UDim2.fromOffset(delta.Magnitude,2)
            entry.Tracer.Rotation=math.deg(math.atan2(delta.Y,delta.X))
            if entry.Text then
                local fields={}
                if showNames then table.insert(fields,player.DisplayName) end
                if showDistance and myRoot then table.insert(fields,math.floor((myRoot.Position-root.Position).Magnitude).." studs") end
                if showHealth and hum then table.insert(fields,"HP "..math.floor(hum.Health)) end
                entry.Text.Text=table.concat(fields," | ")
            end
        end
    end
end))
local function RefreshESP()
    ClearESP()
    if espEnabled then
        for _,player in ipairs(Players:GetPlayers()) do BuildESP(player) end
    end
end
Hub.CreateToggle({Page="Visual",Text="Player ESP (Highlight + dados)",Callback=function(v)
    espEnabled=v; RefreshESP()
end})
Hub.CreateToggle({Page="Visual",Text="Mostrar nomes",Default=true,Callback=function(v) showNames=v end})
Hub.CreateToggle({Page="Visual",Text="Mostrar distância",Default=true,Callback=function(v) showDistance=v end})
Hub.CreateToggle({Page="Visual",Text="Mostrar vida",Default=true,Callback=function(v) showHealth=v end})
Track(Players.PlayerAdded:Connect(function(p) if espEnabled then task.wait(1); BuildESP(p) end end))
Track(Players.PlayerRemoving:Connect(function(p)
    local entry=espObjects[p]
    if entry then for _,o in pairs(entry) do if typeof(o)=="Instance" then pcall(function() o:Destroy() end) end end end
    espObjects[p]=nil
end))

-- SETTINGS & SOCIAL.
local antiAfkConnection
Hub.CreateToggle({Page="Settings",Text="Anti-AFK",Description="Bloqueia o evento local de inatividade.",Callback=function(v)
    if antiAfkConnection then antiAfkConnection:Disconnect(); antiAfkConnection=nil end
    if v then
        antiAfkConnection=Track(LocalPlayer.Idled:Connect(function()
            pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end)
        end))
    end
end})
Hub.CreateToggle({Page="Settings",Text="FPS Boost",Description="Desativa efeitos visuais locais não essenciais.",Callback=function(v)
    for _,obj in ipairs(game:GetDescendants()) do
        if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") then
            if obj:GetAttribute("FenixOldEnabled")==nil then obj:SetAttribute("FenixOldEnabled",obj.Enabled) end
            obj.Enabled=not v and obj:GetAttribute("FenixOldEnabled") or false
        elseif obj:IsA("BasePart") and v then
            obj.CastShadow=false
        end
    end
    Lighting.GlobalShadows=not v
    Hub.Notify(v and "Otimizações visuais locais ativadas." or "Efeitos locais restaurados quando possível.")
end})
Hub.CreateButton({Page="Settings",Text="Recarregar Fenix Hub",Description="Executa novamente o arquivo principal.",ButtonText="RECARREGAR",Callback=function()
    gui:Destroy()
    local source=game:HttpGet("https://raw.githubusercontent.com/scriptgif/fenix-hub/main/main.lua")
    local fn,err=loadstring(source); assert(fn,err); task.spawn(fn)
end})
local discordInvite="https://discord.gg/Vm9DxuDmJm"
Hub.CreateButton({Page="Redes Sociais",Text="Copiar Discord",Description=discordInvite,ButtonText="COPIAR LINK",Callback=function()
    local setter=rawget(getgenv and getgenv() or _G,"setclipboard") or rawget(_G,"setclipboard")
    assert(type(setter)=="function","Este executor não oferece setclipboard.")
    setter(discordInvite)
    Hub.Notify("Link do Discord copiado.")
end})
Hub.CreateInfo({Page="Redes Sociais",Title="FENIX COMMUNITY",Description="Entre na comunidade: "..discordInvite,AccentColor=C.Orange})

-- Funções universais carregadas antes do módulo específico.
for _, category in ipairs({"Combate", "Movimento", "Visual", "Settings", "Redes Sociais"}) do
    currentPageContainer = CreatePage(category)
    AddInfo({
        Title = "EM DESENVOLVIMENTO",
        Description = "As funções desta categoria serão organizadas aqui quando forem implementadas.",
        AccentColor = C.Orange
    })
end
ShowPage("Jogo atual")

-- Botão flutuante para reabrir o painel.
local floating = New("TextButton", {
    Name = "FenixFloating",
    Position = UDim2.new(0, 18, 0.5, -29),
    Size = UDim2.fromOffset(58, 58),
    BackgroundColor3 = C.Red,
    Text = "FH",
    TextColor3 = C.White,
    TextSize = 20,
    Font = Enum.Font.GothamBlack,
    Visible = false,
    AutoButtonColor = true
}, gui)
Corner(floating, 18)
New("UIGradient", {
    Color = ColorSequence.new(C.Orange, C.RedDark),
    Rotation = 135
}, floating)
Outline(floating, C.Orange, 1.5, 0.1)

local draggingWindow, dragStart, startPosition = false, nil, nil
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingWindow = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if draggingWindow and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingWindow = false
    end
end)
minimize.Activated:Connect(function()
    main.Visible = false
    floating.Visible = true
end)
floating.Activated:Connect(function()
    main.Visible = true
    floating.Visible = false
end)
UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.Insert then
        main.Visible = not main.Visible
        floating.Visible = not main.Visible
    end
end)

-- Carrega apenas as funções do módulo da experiência suportada.
local function LoadGameModule()
    if game.PlaceId ~= PLACE_ID then
        Hub.CreateInfo({
            Title = "JOGO NÃO SUPORTADO",
            Description = "Este projeto ainda não possui funções cadastradas para esta experiência.",
            AccentColor = C.Orange
        })
        return
    end
    if type(loadstring) ~= "function" then
        Hub.CreateInfo({
            Title = "AMBIENTE INCOMPATÍVEL",
            Description = "Este executor não disponibiliza loadstring.",
            AccentColor = C.Red
        })
        return
    end

    local ok, result = pcall(function()
        local source = game:HttpGet(MODULE_URL)
        assert(type(source) == "string" and #source > 0, "Módulo remoto vazio.")
        local chunk, compileError = loadstring(source)
        assert(type(chunk) == "function", compileError or "Falha ao compilar módulo.")
        return chunk()
    end)
    if not ok then
        Hub.CreateInfo({
            Title = "ERRO AO CARREGAR",
            Description = tostring(result),
            AccentColor = C.Red
        })
        warn("[FENIX HUB] Download/compilação:", result)
        return
    end
    if type(result) ~= "table" or type(result.Init) ~= "function" then
        Hub.CreateInfo({
            Title = "MÓDULO INVÁLIDO",
            Description = "O arquivo precisa retornar uma tabela com Init(Hub).",
            AccentColor = C.Red
        })
        return
    end

    local initialized, initError = pcall(function() result.Init(Hub) end)
    if not initialized then
        Hub.ClearPage()
        Hub.CreateInfo({
            Title = "ERRO NA INICIALIZAÇÃO",
            Description = tostring(initError),
            AccentColor = C.Red
        })
        warn("[FENIX HUB] Init:", initError)
    end
end

task.spawn(LoadGameModule)
print("[FENIX HUB] V5.1 iniciado.")
