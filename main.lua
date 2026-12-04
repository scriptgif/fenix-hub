--========================================================
-- FENIX HUB | V4.1
-- Interface direta: somente funções do jogo atual.
-- Layout compacto, responsivo e sem menu lateral.
--========================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local VERSION = "V4.1"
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

-- Categorias restauradas; funções específicas serão adicionadas quando estiverem prontas.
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
    Text = "F",
    TextColor3 = C.White,
    TextSize = 29,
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
print("[FENIX HUB] V4.0 iniciado.")
