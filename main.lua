--========================================================
-- FENIX HUB | V3.3
-- Interface reconstruida: navegação, cartões, toggles e sliders
--========================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local VERSION = "V3.3"
local COLORS = {
    Background = Color3.fromRGB(10, 10, 13),
    Panel = Color3.fromRGB(18, 18, 23),
    Card = Color3.fromRGB(27, 27, 34),
    CardHover = Color3.fromRGB(38, 29, 34),
    Red = Color3.fromRGB(225, 35, 55),
    RedDark = Color3.fromRGB(105, 20, 32),
    Orange = Color3.fromRGB(255, 125, 45),
    White = Color3.fromRGB(245, 243, 245),
    Muted = Color3.fromRGB(155, 153, 163),
    Green = Color3.fromRGB(70, 205, 115),
    Off = Color3.fromRGB(65, 65, 75)
}

-- Remove somente a versão anterior do Fenix Hub.
for _, container in ipairs({PlayerGui, game:GetService("CoreGui")}) do
    pcall(function()
        local old = container:FindFirstChild("FenixHub")
        if old then old:Destroy() end
    end)
end

local function New(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function Corner(parent, radius)
    return New("UICorner", {CornerRadius = UDim.new(0, radius or 10)}, parent)
end

local function Stroke(parent, color, thickness, transparency)
    return New("UIStroke", {
        Color = color or COLORS.Red,
        Thickness = thickness or 1,
        Transparency = transparency or 0.15
    }, parent)
end

local function Text(parent, value, size, color, font, alignment)
    return New("TextLabel", {
        BackgroundTransparency = 1,
        Text = value or "",
        TextSize = size or 14,
        TextColor3 = color or COLORS.White,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = alignment or Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center
    }, parent)
end

--========================================================
-- GUI RAIZ
--========================================================
local ScreenGui = New("ScreenGui", {
    Name = "FenixHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    Enabled = true
}, PlayerGui)

local Main = New("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(850, 570),
    BackgroundColor3 = COLORS.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 1
}, ScreenGui)
Corner(Main, 14)
Stroke(Main, COLORS.Red, 1.5, 0.05)

local Scale = New("UIScale", {Scale = 1}, Main)
local function UpdateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local view = camera.ViewportSize
    Scale.Scale = math.clamp(math.min(view.X / 890, view.Y / 610), 0.48, 1)
end
UpdateScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale)
end

--========================================================
-- CABEÇALHO
--========================================================
local Header = New("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 82),
    BackgroundColor3 = Color3.fromRGB(35, 12, 18),
    BorderSizePixel = 0,
    ZIndex = 2
}, Main)
Corner(Header, 14)

local HeaderAccent = New("Frame", {
    Position = UDim2.new(0, 0, 1, -3),
    Size = UDim2.new(1, 0, 0, 3),
    BackgroundColor3 = COLORS.Red,
    BorderSizePixel = 0,
    ZIndex = 3
}, Header)

Text(Header, "🔥", 38, COLORS.Orange, Enum.Font.GothamBlack).Size = UDim2.fromOffset(60, 60)
local Title = Text(Header, "FENIX HUB", 27, COLORS.White, Enum.Font.GothamBlack)
Title.Position = UDim2.fromOffset(70, 8)
Title.Size = UDim2.fromOffset(270, 38)
local Subtitle = Text(Header, "DOMINE O JOGO  •  " .. VERSION, 10, COLORS.Orange, Enum.Font.GothamBold)
Subtitle.Position = UDim2.fromOffset(73, 46)
Subtitle.Size = UDim2.fromOffset(260, 18)

local StatusPill = New("Frame", {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -105, 0.5, 0),
    Size = UDim2.fromOffset(115, 30),
    BackgroundColor3 = Color3.fromRGB(42, 25, 30),
    BorderSizePixel = 0,
    ZIndex = 4
}, Header)
Corner(StatusPill, 15)
Text(StatusPill, "●  ONLINE", 10, COLORS.Green, Enum.Font.GothamBold, Enum.TextXAlignment.Center).Size = UDim2.fromScale(1, 1)

local Minimize = New("TextButton", {
    Name = "Minimize",
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -14, 0, 24),
    Size = UDim2.fromOffset(34, 32),
    BackgroundColor3 = COLORS.RedDark,
    Text = "—",
    TextColor3 = COLORS.White,
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = true,
    ZIndex = 5
}, Header)
Corner(Minimize, 7)

--========================================================
-- ÁREA LATERAL E PÁGINAS
--========================================================
local Sidebar = New("Frame", {
    Name = "Sidebar",
    Visible = false,
    Position = UDim2.fromOffset(12, 96),
    Size = UDim2.new(0, 178, 1, -108),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
    ZIndex = 2
}, Main)

local NavLayout = New("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Sidebar)
New("UIPadding", {
    PaddingTop = UDim.new(0, 12),
    PaddingLeft = UDim.new(0, 9),
    PaddingRight = UDim.new(0, 9),
    PaddingBottom = UDim.new(0, 10)
}, Sidebar)

local Content = New("Frame", {
    Name = "Content",
    Position = UDim2.fromOffset(12, 96),
    Size = UDim2.new(1, -24, 1, -108),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 2
}, Main)
Corner(Content, 10)

local PageHeading = Text(Content, "INÍCIO", 20, COLORS.Orange, Enum.Font.GothamBold)
PageHeading.Position = UDim2.fromOffset(18, 10)
PageHeading.Size = UDim2.new(1, -36, 0, 32)

local PageHolder = New("Frame", {
    Position = UDim2.fromOffset(12, 50),
    Size = UDim2.new(1, -24, 1, -62),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    ZIndex = 3
}, Content)

local Pages = {}
local CurrentPageName = "Início"
local function CreatePage(name)
    if Pages[name] then return Pages[name] end
    local page = New("ScrollingFrame", {
        Name = "Page_" .. name:gsub("%W", ""),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = COLORS.Red,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
        ZIndex = 3
    }, PageHolder)
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        Padding = UDim.new(0, 10),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page)
    New("UIPadding", {
        PaddingTop = UDim.new(0, 5),
        PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 5),
        PaddingRight = UDim.new(0, 5)
    }, page)
    Pages[name] = page
    return page
end

local function ShowPage(name)
    local page = CreatePage(name)
    for pageName, pageObject in pairs(Pages) do
        pageObject.Visible = pageName == name
    end
    CurrentPageName = name
    PageHeading.Text = string.upper(name)
end

--========================================================
-- COMPONENTES VISUAIS
--========================================================
local function AddCard(parent, height, accent)
    local card = New("Frame", {
        Size = UDim2.new(1, -10, 0, height or 72),
        BackgroundColor3 = COLORS.Card,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 4
    }, parent)
    Corner(card, 9)
    Stroke(card, accent or Color3.fromRGB(75, 45, 52), 1, 0.35)
    return card
end

local function AddInfo(parent, heading, body, accent)
    local card = AddCard(parent, 86, accent or COLORS.Red)
    local stripe = New("Frame", {
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, 4, 1, 0),
        BackgroundColor3 = accent or COLORS.Red,
        BorderSizePixel = 0,
        ZIndex = 5
    }, card)
    local h = Text(card, heading, 15, COLORS.White, Enum.Font.GothamBold)
    h.Position = UDim2.fromOffset(16, 10)
    h.Size = UDim2.new(1, -30, 0, 24)
    local b = Text(card, body, 11, COLORS.Muted, Enum.Font.Gotham)
    b.Position = UDim2.fromOffset(16, 36)
    b.Size = UDim2.new(1, -30, 0, 40)
    b.TextWrapped = true
    b.TextYAlignment = Enum.TextYAlignment.Top
    return card, h, b
end

local function AddAction(parent, options)
    options = options or {}
    local card = AddCard(parent, options.Height or 66, options.AccentColor or COLORS.Red)
    local title = Text(card, options.Text or "Ação", 14, COLORS.White, Enum.Font.GothamSemibold)
    title.Position = UDim2.fromOffset(14, 7)
    title.Size = UDim2.new(1, -150, 0, 24)
    local desc = Text(card, options.Description or "Pressione para executar esta ação.", 10, COLORS.Muted)
    desc.Position = UDim2.fromOffset(14, 32)
    desc.Size = UDim2.new(1, -150, 0, 20)
    desc.TextTruncate = Enum.TextTruncate.AtEnd

    local button = New("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(116, 38),
        BackgroundColor3 = COLORS.RedDark,
        Text = options.ButtonText or "EXECUTAR",
        TextColor3 = COLORS.White,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = true,
        ZIndex = 6
    }, card)
    Corner(button, 8)
    button.Activated:Connect(function()
        button.Text = "AGUARDE..."
        local ok, err = pcall(function()
            if type(options.Callback) == "function" then options.Callback() end
        end)
        if not ok then
            warn("[FENIX HUB] Ação falhou:", err)
            button.Text = "ERRO"
            button.BackgroundColor3 = COLORS.Red
        else
            button.Text = options.SuccessText or "CONCLUÍDO"
            button.BackgroundColor3 = Color3.fromRGB(35, 100, 58)
        end
        task.delay(1.1, function()
            if button and button.Parent then
                button.Text = options.ButtonText or "EXECUTAR"
                button.BackgroundColor3 = COLORS.RedDark
            end
        end)
    end)
    return card
end

local function AddToggle(parent, options)
    options = options or {}
    local enabled = options.Default == true
    local card = AddCard(parent, 68, enabled and COLORS.Green or COLORS.Red)
    local cardStroke = card:FindFirstChildOfClass("UIStroke")
    local title = Text(card, options.Text or "Função", 14, COLORS.White, Enum.Font.GothamSemibold)
    title.Position = UDim2.fromOffset(14, 7)
    title.Size = UDim2.new(1, -150, 0, 24)
    local desc = Text(card, "", 10, COLORS.Muted)
    desc.Position = UDim2.fromOffset(14, 34)
    desc.Size = UDim2.new(1, -150, 0, 20)

    local button = New("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(116, 38),
        BackgroundColor3 = COLORS.Off,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 6
    }, card)
    Corner(button, 9)
    local dot = New("Frame", {
        Size = UDim2.fromOffset(24, 24),
        Position = UDim2.fromOffset(7, 7),
        BackgroundColor3 = COLORS.White,
        BorderSizePixel = 0,
        ZIndex = 7
    }, button)
    Corner(dot, 12)
    local stateText = Text(button, "", 10, COLORS.White, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
    stateText.Size = UDim2.fromScale(1, 1)
    stateText.ZIndex = 7

    local function Render()
        if enabled then
            button.BackgroundColor3 = Color3.fromRGB(28, 112, 62)
            dot.Position = UDim2.new(1, -31, 0, 7)
            stateText.Text = "ON"
            stateText.TextXAlignment = Enum.TextXAlignment.Left
            stateText.Position = UDim2.fromOffset(12, 0)
            desc.Text = options.EnabledDescription or "Função ativada"
            if cardStroke then cardStroke.Color = COLORS.Green end
        else
            button.BackgroundColor3 = COLORS.Off
            dot.Position = UDim2.fromOffset(7, 7)
            stateText.Text = "OFF"
            stateText.TextXAlignment = Enum.TextXAlignment.Right
            stateText.Position = UDim2.fromOffset(-12, 0)
            desc.Text = options.DisabledDescription or "Função desativada"
            if cardStroke then cardStroke.Color = COLORS.Red end
        end
    end

    local function Set(value)
        value = value == true
        if enabled == value then return end
        enabled = value
        Render()
        if type(options.Callback) == "function" then
            local ok, err = pcall(options.Callback, enabled)
            if not ok then
                warn("[FENIX HUB] Toggle falhou:", err)
                enabled = not enabled
                Render()
            end
        end
    end

    button.Activated:Connect(function() Set(not enabled) end)
    Render()
    return {Set = Set, Get = function() return enabled end, Card = card}
end

local function AddSlider(parent, options)
    options = options or {}
    local minimum = options.Min or 0
    local maximum = options.Max or 100
    local value = math.clamp(options.Default or minimum, minimum, maximum)
    local card = AddCard(parent, 88, COLORS.Red)
    local title = Text(card, options.Text or "Ajuste", 13, COLORS.White, Enum.Font.GothamSemibold)
    title.Position = UDim2.fromOffset(14, 7)
    title.Size = UDim2.new(1, -100, 0, 22)
    local valueLabel = Text(card, tostring(value) .. (options.Suffix or ""), 13, COLORS.Orange, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
    valueLabel.Position = UDim2.new(1, -84, 0, 7)
    valueLabel.Size = UDim2.fromOffset(68, 22)

    local track = New("TextButton", {
        Position = UDim2.new(0, 15, 0, 52),
        Size = UDim2.new(1, -30, 0, 10),
        BackgroundColor3 = COLORS.Off,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 6
    }, card)
    Corner(track, 5)
    local fill = New("Frame", {
        Size = UDim2.new((value - minimum) / math.max(maximum - minimum, 1), 0, 1, 0),
        BackgroundColor3 = COLORS.Red,
        BorderSizePixel = 0,
        ZIndex = 7
    }, track)
    Corner(fill, 5)
    local knob = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new((value - minimum) / math.max(maximum - minimum, 1), 0, 0.5, 0),
        Size = UDim2.fromOffset(18, 18),
        BackgroundColor3 = COLORS.Orange,
        BorderSizePixel = 0,
        ZIndex = 8
    }, track)
    Corner(knob, 9)

    local dragging = false
    local function SetFromX(x)
        local width = math.max(track.AbsoluteSize.X, 1)
        local alpha = math.clamp((x - track.AbsolutePosition.X) / width, 0, 1)
        value = math.floor(minimum + (maximum - minimum) * alpha + 0.5)
        local normalized = (value - minimum) / math.max(maximum - minimum, 1)
        fill.Size = UDim2.new(normalized, 0, 1, 0)
        knob.Position = UDim2.new(normalized, 0, 0.5, 0)
        valueLabel.Text = tostring(value) .. (options.Suffix or "")
        if type(options.Callback) == "function" then
            local ok, err = pcall(options.Callback, value)
            if not ok then warn("[FENIX HUB] Slider falhou:", err) end
        end
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            SetFromX(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            SetFromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    return {Get = function() return value end, Set = function(v) SetFromX(track.AbsolutePosition.X + track.AbsoluteSize.X * ((v - minimum) / math.max(maximum - minimum, 1))) end, Card = card}
end

--========================================================
-- API PARA MÓDULOS
--========================================================
local Hub = {
    Colors = COLORS,
    ScreenGui = ScreenGui,
    MainFrame = Main,
    Pages = Pages
}

function Hub.ShowPage(name)
    ShowPage(name)
end

function Hub.ClearPage(name)
    local page = Pages[name or CurrentPageName]
    if not page then return end
    for _, child in ipairs(page:GetChildren()) do
        if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
            child:Destroy()
        end
    end
end

function Hub.SetTitle(value)
    PageHeading.Text = string.upper(tostring(value or "FENIX HUB"))
end

function Hub.CreateInfo(options)
    options = options or {}
    local page = Pages[options.Page or CurrentPageName] or CreatePage(options.Page or CurrentPageName)
    local card, heading, body = AddInfo(
        page,
        options.Title or "INFORMAÇÃO",
        options.Description or "",
        options.AccentColor or COLORS.Orange
    )
    return {
        Card = card,
        Set = function(_, newTitle, newDescription)
            if not card or not card.Parent then return end
            if newTitle ~= nil then heading.Text = tostring(newTitle) end
            if newDescription ~= nil then body.Text = tostring(newDescription) end
        end
    }
end

function Hub.CreateButton(options)
    options = options or {}
    local page = Pages[options.Page or CurrentPageName] or CreatePage(options.Page or CurrentPageName)
    return AddAction(page, options)
end

function Hub.CreateToggle(options)
    options = options or {}
    local page = Pages[options.Page or CurrentPageName] or CreatePage(options.Page or CurrentPageName)
    return AddToggle(page, options)
end

function Hub.CreateSlider(options)
    options = options or {}
    local page = Pages[options.Page or CurrentPageName] or CreatePage(options.Page or CurrentPageName)
    return AddSlider(page, options)
end

function Hub.Notify(message, isError)
    StatusPill.BackgroundColor3 = isError and COLORS.RedDark or Color3.fromRGB(42, 25, 30)
    local label = StatusPill:FindFirstChildWhichIsA("TextLabel")
    if label then
        label.Text = isError and "●  ATENÇÃO" or "●  OK"
        label.TextColor3 = isError and COLORS.White or COLORS.Green
    end
    warn("[FENIX HUB] " .. tostring(message))
end

--========================================================
-- NAVEGAÇÃO
--========================================================
local navButtons = {}
local function AddNav(name, icon)
    local button = New("TextButton", {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = COLORS.Card,
        Text = icon .. "   " .. name,
        TextColor3 = COLORS.Muted,
        TextSize = 12,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        ZIndex = 4
    }, Sidebar)
    Corner(button, 8)
    New("UIPadding", {PaddingLeft = UDim.new(0, 12)}, button)
    navButtons[name] = button
    button.Activated:Connect(function()
        ShowPage(name)
        for navName, nav in pairs(navButtons) do
            local active = navName == name
            nav.BackgroundColor3 = active and COLORS.RedDark or COLORS.Card
            nav.TextColor3 = active and COLORS.White or COLORS.Muted
        end
    end)
    return button
end

AddNav("Início", "⌂")
AddNav("Biblioteca", "▦")
AddNav("Jogo atual", "⚒")
AddNav("Player", "♟")
AddNav("Settings", "⚙")
AddNav("Redes Sociais", "◎")

--========================================================
-- BOTÃO FLUTUANTE FENIX | DESIGN V3.2
-- Botão compacto, gradiente, brilho e posição arrastável.
--========================================================
local FloatingGlow = New("Frame", {
    Name = "FenixFloatingGlow",
    Position = UDim2.new(0, 14, 0.5, -38),
    Size = UDim2.fromOffset(76, 76),
    BackgroundColor3 = COLORS.Red,
    BackgroundTransparency = 0.58,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 19
}, ScreenGui)
Corner(FloatingGlow, 24)

local Floating = New("TextButton", {
    Name = "FenixFloating",
    Position = UDim2.new(0, 18, 0.5, -34),
    Size = UDim2.fromOffset(68, 68),
    BackgroundColor3 = COLORS.Red,
    BorderSizePixel = 0,
    Text = "",
    AutoButtonColor = false,
    Visible = false,
    ZIndex = 20
}, ScreenGui)
Corner(Floating, 21)
local floatingGradient = New("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 112, 35)),
        ColorSequenceKeypoint.new(0.52, Color3.fromRGB(235, 48, 35)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(115, 18, 35))
    }),
    Rotation = 135
}, Floating)
Stroke(Floating, Color3.fromRGB(255, 170, 90), 1.6, 0.08)

local floatingIcon = Text(Floating, "F", 32, COLORS.White, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
floatingIcon.Size = UDim2.new(1, 0, 0, 39)
floatingIcon.Position = UDim2.fromOffset(0, 5)
floatingIcon.ZIndex = 22
local floatingCaption = Text(Floating, "FENIX", 8, COLORS.White, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
floatingCaption.Size = UDim2.new(1, 0, 0, 13)
floatingCaption.Position = UDim2.new(0, 0, 1, -17)
floatingCaption.ZIndex = 22

local floatingScale = New("UIScale", {Scale = 1}, Floating)
local floatingDragging, floatingDragStart, floatingStartPosition = false, nil, nil
local floatingMoved = false
Floating.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        floatingDragging = true
        floatingMoved = false
        floatingDragStart = input.Position
        floatingStartPosition = Floating.Position
    end
end)

local draggingWindow, dragStart, windowStart = false, nil, nil
Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingWindow = true
        dragStart = input.Position
        windowStart = Main.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if floatingDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - floatingDragStart
        if delta.Magnitude > 5 then floatingMoved = true end
        Floating.Position = UDim2.new(
            floatingStartPosition.X.Scale, floatingStartPosition.X.Offset + delta.X,
            floatingStartPosition.Y.Scale, floatingStartPosition.Y.Offset + delta.Y
        )
        FloatingGlow.Position = Floating.Position - UDim2.fromOffset(4, 4)
    end
    if draggingWindow and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(windowStart.X.Scale, windowStart.X.Offset + delta.X, windowStart.Y.Scale, windowStart.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        floatingDragging = false
        draggingWindow = false
    end
end)

Minimize.Activated:Connect(function()
    Main.Visible = false
    Floating.Visible = true
    FloatingGlow.Visible = true
end)
Floating.Activated:Connect(function()
    if floatingMoved then return end
    Main.Visible = true
    Floating.Visible = false
    FloatingGlow.Visible = false
end)
UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.Insert then
        Main.Visible = not Main.Visible
        Floating.Visible = not Main.Visible
        FloatingGlow.Visible = not Main.Visible
    end
end)

--========================================================
-- CONTEÚDO PADRÃO
--========================================================
local home = CreatePage("Início")
AddInfo(home, "BEM-VINDO AO FENIX HUB", "Sua central de jogos. Escolha o jogo atual e explore os recursos disponíveis em uma interface moderna.", COLORS.Orange)
AddInfo(home, "AVISO IMPORTANTE", "Scripts podem causar punições dentro de jogos. Use por sua conta e risco. Teste somente em experiências nas quais você tem autorização.", COLORS.Red)
AddAction(home, {
    Text = "Explorar biblioteca",
    Description = "Veja os jogos disponíveis e abra os recursos da experiência atual.",
    ButtonText = "ABRIR",
    Callback = function() ShowPage("Biblioteca") end
})

local combat = CreatePage("Combate")
AddInfo(combat, "COMBATE", "Esta seção está preparada para receber funções compatíveis com sua experiência. Nenhum controle fictício será exibido como funcional.", COLORS.Red)

local movement = CreatePage("Movimento")
AddInfo(movement, "MOVIMENTO", "Os ajustes de velocidade e pulo estão na aba Player. Movimentos entre pontos ficam na página Jogo atual.", COLORS.Orange)

local visual = CreatePage("Visual")
AddInfo(visual, "VISUAL", "A seção visual está organizada, mas ainda não possui opções implementadas. Não exibiremos botões que não fazem nada.", COLORS.Red)

local playerPage = CreatePage("Player")
local playerSettings = {Speed = 16, Jump = 50}
local function ApplyPlayer()
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    humanoid.WalkSpeed = playerSettings.Speed
    pcall(function()
        humanoid.UseJumpPower = true
        humanoid.JumpPower = playerSettings.Jump
    end)
end

AddSlider(playerPage, {
    Text = "Velocidade do jogador",
    Min = 16, Max = 100, Default = 16, Suffix = "",
    Callback = function(value) playerSettings.Speed = value; ApplyPlayer() end
})
AddSlider(playerPage, {
    Text = "Força do pulo",
    Min = 50, Max = 150, Default = 50, Suffix = "",
    Callback = function(value) playerSettings.Jump = value; ApplyPlayer() end
})
AddAction(playerPage, {
    Text = "Restaurar valores padrão",
    Description = "Velocidade 16 e pulo 50.",
    ButtonText = "RESTAURAR",
    Callback = function()
        playerSettings.Speed = 16
        playerSettings.Jump = 50
        ApplyPlayer()
        Hub.Notify("Valores padrão aplicados.")
    end
})
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.7)
    ApplyPlayer()
end)

local settings = CreatePage("Settings")
AddInfo(settings, "CONFIGURAÇÕES", "Use o botão flutuante para reabrir o painel. A tecla Insert também alterna a visibilidade.", COLORS.Orange)
AddToggle(settings, {
    Text = "Sempre mostrar painel",
    Default = true,
    EnabledDescription = "O painel permanece aberto até você minimizar.",
    DisabledDescription = "Você pode reabrir pelo botão flutuante.",
    Callback = function(enabled)
        if enabled then
            Main.Visible = true
            Floating.Visible = false
        end
    end
})

local social = CreatePage("Redes Sociais")
AddInfo(social, "COMUNIDADE FENIX", "Entre no Discord para acompanhar novidades e atualizações do projeto.", COLORS.Orange)
AddAction(social, {
    Text = "Discord oficial",
    Description = "discord.gg/Vm9DxuDmJm",
    ButtonText = "COPIAR LINK",
    Callback = function()
        local invite = "https://discord.gg/Vm9DxuDmJm"
        if type(setclipboard) == "function" then
            setclipboard(invite)
        else
            print("[FENIX HUB] Convite Discord:", invite)
        end
    end
})

local libraryPage = CreatePage("Biblioteca")
AddInfo(libraryPage, "BIBLIOTECA FENIX", "Uma plataforma em expansão. Cada jogo terá seu próprio módulo, recursos e atualizações independentes.", COLORS.Orange)

local currentGamePage = CreatePage("Jogo atual")
local currentGameCard = AddCard(libraryPage, 108, COLORS.Orange)
local currentGameTitle = Text(currentGameCard, "IDENTIFICANDO EXPERIÊNCIA...", 15, COLORS.White, Enum.Font.GothamBold)
currentGameTitle.Position = UDim2.fromOffset(16, 12)
currentGameTitle.Size = UDim2.new(1, -32, 0, 25)
local currentGameDescription = Text(currentGameCard, "Verificando se existe um módulo Fenix compatível.", 11, COLORS.Muted)
currentGameDescription.Position = UDim2.fromOffset(16, 42)
currentGameDescription.Size = UDim2.new(1, -32, 0, 42)
currentGameDescription.TextWrapped = true

local SUPPORTED_PLACE_ID = 74122653145285
local MODULE_URL = "https://raw.githubusercontent.com/scriptgif/fenix-hub/main/SteelFighters.lua"
local moduleLoaded = false
local isSupportedGame = game.PlaceId == SUPPORTED_PLACE_ID

if isSupportedGame then
    currentGameTitle.Text = "STEEL FIGHTERS  •  JOGO COMPATÍVEL"
    currentGameDescription.Text = "Este jogo possui um módulo Fenix disponível. Abra Jogo atual para acessar os recursos."
else
    currentGameTitle.Text = "JOGO ATUAL  •  SEM MÓDULO"
    currentGameDescription.Text = "A experiência foi identificada, mas ainda não possui recursos cadastrados na biblioteca."
end

task.spawn(function()
    local marketplace = game:GetService("MarketplaceService")
    local ok, info = pcall(function()
        return marketplace:GetProductInfo(game.PlaceId)
    end)
    if ok and info and type(info.Name) == "string" then
        if isSupportedGame then
            currentGameTitle.Text = info.Name .. "  •  DISPONÍVEL"
        else
            currentGameTitle.Text = info.Name .. "  •  EM EXPANSÃO"
        end
    end
end)

AddAction(libraryPage, {
    Text = "Abrir jogo atual",
    Description = "Carrega somente o módulo compatível com esta experiência.",
    ButtonText = "ABRIR",
    Callback = function()
        ShowPage("Jogo atual")
        if _G.FenixLoadCurrentGame then _G.FenixLoadCurrentGame() end
    end
})
AddInfo(libraryPage, "MAIS JOGOS EM BREVE", "Estamos preparando a estrutura para adicionar novas experiências sem misturar os módulos.", COLORS.Red)

AddInfo(currentGamePage, "JOGO ATUAL", "Os recursos do jogo selecionado serão exibidos nesta página.", COLORS.Orange)

--========================================================
-- CARREGADOR MODULAR DA BIBLIOTECA
--========================================================
local function LoadCurrentGame()
    ShowPage("Jogo atual")
    if not isSupportedGame then
        Hub.Notify("Ainda não existe um módulo Fenix para esta experiência.", true)
        return
    end
    if moduleLoaded then
        Hub.Notify("Módulo do jogo atual já está carregado.")
        return
    end
    if type(loadstring) ~= "function" then
        Hub.Notify("loadstring não está disponível neste ambiente.", true)
        return
    end

    Hub.ClearPage("Jogo atual")
    AddInfo(currentGamePage, "CARREGANDO RECURSOS", "Verificando os recursos disponíveis para este jogo...", COLORS.Orange)

    local ok, moduleOrError = pcall(function()
        local source = game:HttpGet(MODULE_URL)
        assert(type(source) == "string" and #source > 0, "Arquivo remoto vazio.")
        local chunk, compileError = loadstring(source)
        assert(type(chunk) == "function", compileError or "Erro de compilação.")
        return chunk()
    end)

    if not ok then
        Hub.ClearPage("Jogo atual")
        AddInfo(currentGamePage, "FALHA AO CARREGAR", tostring(moduleOrError), COLORS.Red)
        Hub.Notify("Falha ao carregar módulo.", true)
        warn("[FENIX HUB] Download/compilação:", moduleOrError)
        return
    end

    if type(moduleOrError) ~= "table" or type(moduleOrError.Init) ~= "function" then
        Hub.ClearPage("Jogo atual")
        AddInfo(currentGamePage, "MÓDULO INVÁLIDO", "O arquivo não retornou uma tabela com Init(Hub).", COLORS.Red)
        return
    end

    local initOk, initError = pcall(function()
        moduleOrError.Init(Hub)
    end)
    if not initOk then
        Hub.ClearPage("Jogo atual")
        AddInfo(currentGamePage, "ERRO NA INICIALIZAÇÃO", tostring(initError), COLORS.Red)
        warn("[FENIX HUB] Init:", initError)
        return
    end

    moduleLoaded = true
    Hub.Notify("Jogo atual carregado.")
end

_G.FenixLoadCurrentGame = LoadCurrentGame

-- Painel direto: sem abas laterais ou páginas vazias.
-- No jogo compatível, carrega apenas as funções disponíveis.
if isSupportedGame then
    LoadCurrentGame()
else
    ShowPage("Jogo atual")
    Hub.ClearPage("Jogo atual")
    AddInfo(currentGamePage, "SEM FUNÇÕES PARA ESTE JOGO", "Ainda não existe um módulo compatível com esta experiência.", COLORS.Orange)
end

print("[FENIX HUB] V3.3 iniciado.")
