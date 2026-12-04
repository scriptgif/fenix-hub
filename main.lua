--==================================================
-- FENIX HUB | V2.6
-- Interface principal + carregamento modular
--==================================================

-- [[ SERVIÇOS ]]
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- [[ CARREGAR CONFIGURAÇÃO EXTERNA ]]
local CONFIG_URL = "https://raw.githubusercontent.com/scriptgif/fenix-hub/main/FenixConfig.lua"
local DEFAULT_CONFIG = {
    Name = "FENIX HUB",
    Version = "V2.6",
    MenuVisible = true,
    Theme = {
        Background = Color3.fromRGB(15, 12, 16),
        Panel = Color3.fromRGB(25, 20, 27),
        Card = Color3.fromRGB(37, 30, 40),
        Red = Color3.fromRGB(190, 35, 55),
        Orange = Color3.fromRGB(255, 130, 35),
        White = Color3.fromRGB(255, 255, 255),
        Muted = Color3.fromRGB(165, 155, 170)
    }
}

local FenixConfig = DEFAULT_CONFIG
if type(loadstring) == "function" then
    local ok, result = pcall(function()
        local source = game:HttpGet(CONFIG_URL)
        assert(type(source) == "string" and #source > 0, "Configuração vazia.")
        local chunk, compileError = loadstring(source)
        assert(type(chunk) == "function", compileError or "Falha ao compilar configuração.")
        return chunk()
    end)
    if ok and type(result) == "table" and type(result.Theme) == "table" then
        FenixConfig = result
    else
        warn("[FENIX HUB] Configuração remota falhou; usando padrão:", result)
    end
else
    warn("[FENIX HUB] Este ambiente não disponibiliza loadstring; usando configuração padrão.")
end

local C = FenixConfig.Theme

-- [[ JOGOS SUPORTADOS ]]
local JogosSuportados = {
    {
        Name = "Steel Fighters",
        Id = {74122653145285},
        ScriptUrl = "https://raw.githubusercontent.com/scriptgif/fenix-hub/main/SteelFighters.lua"
    }
}

-- [[ LIMPAR INTERFACE ANTIGA ]]
local OldGui = PlayerGui:FindFirstChild("FenixHub")
if OldGui then OldGui:Destroy() end

-- [[ FUNÇÕES DE INTERFACE ]]
local function Create(class, properties, parent)
    local object = Instance.new(class)
    for property, value in pairs(properties or {}) do
        object[property] = value
    end
    object.Parent = parent
    return object
end

local function AddCorner(object, radius)
    Create("UICorner", {CornerRadius = UDim.new(0, radius or 8)}, object)
end

local function AddStroke(object, color, thickness)
    return Create("UIStroke", {
        Color = color or C.Red,
        Thickness = thickness or 1,
        Transparency = 0.2
    }, object)
end

-- [[ SCREEN GUI ]]
local ScreenGui = Create("ScreenGui", {
    Name = "FenixHub",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

-- [[ JANELA PRINCIPAL ]]
local MainFrame = Create("Frame", {
    Name = "MainFrame",
    Size = UDim2.fromOffset(780, 520),
    Position = UDim2.new(0.5, -390, 0.5, -260),
    BackgroundColor3 = C.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, ScreenGui)
AddCorner(MainFrame, 15)
AddStroke(MainFrame, C.Red, 1.5)

-- [[ ESCALA RESPONSIVA ]]
local UIScale = Create("UIScale", {Scale = 1}, MainFrame)
local function UpdateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    UIScale.Scale = math.clamp(math.min(viewport.X / 810, viewport.Y / 550), 0.55, 1)
end
UpdateScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale)
end

-- [[ CABEÇALHO ]]
local Header = Create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 86),
    BackgroundColor3 = Color3.fromRGB(28, 12, 18),
    BorderSizePixel = 0
}, MainFrame)
AddCorner(Header, 15)

Create("TextLabel", {
    Name = "Title",
    Size = UDim2.fromOffset(300, 42),
    Position = UDim2.fromOffset(22, 10),
    BackgroundTransparency = 1,
    Text = FenixConfig.Name,
    TextColor3 = C.White,
    Font = Enum.Font.GothamBold,
    TextSize = 29,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

Create("TextLabel", {
    Size = UDim2.fromOffset(300, 22),
    Position = UDim2.fromOffset(25, 52),
    BackgroundTransparency = 1,
    Text = "VOE MAIS ALTO • " .. tostring(FenixConfig.Version),
    TextColor3 = C.Orange,
    Font = Enum.Font.GothamSemibold,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

Create("TextLabel", {
    Size = UDim2.fromOffset(50, 50),
    Position = UDim2.new(1, -95, 0, 12),
    BackgroundTransparency = 1,
    Text = "🔥",
    TextSize = 32
}, Header)

local CloseButton = Create("TextButton", {
    Size = UDim2.fromOffset(34, 30),
    Position = UDim2.new(1, -48, 0, 12),
    BackgroundColor3 = Color3.fromRGB(75, 22, 30),
    Text = "—",
    TextColor3 = C.White,
    TextSize = 20,
    Font = Enum.Font.GothamBold
}, Header)
AddCorner(CloseButton, 7)

-- [[ ARRASTAR JANELA ]]
local dragging, dragInput, dragStart, startPosition
Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)
Header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)


-- [[ CONTROLE VISUAL DE FUNÇÕES ATIVAR/DESATIVAR ]]
function Hub.CreateToggle(options)
    options = options or {}
    local parent = options.Parent or Page
    local accent = options.AccentColor or C.Orange
    local enabled = options.Default == true
    HubButtonOrder = HubButtonOrder + 1

    local card = Create("Frame", {
        Name = "ModuleToggle_" .. tostring(HubButtonOrder),
        Size = UDim2.new(1, -12, 0, 66),
        BackgroundColor3 = C.Card,
        BorderSizePixel = 0,
        LayoutOrder = HubButtonOrder
    }, parent)
    AddCorner(card, 10)
    local outline = AddStroke(card, accent, 1)

    local title = Create("TextLabel", {
        Name = "Title",
        Position = UDim2.fromOffset(14, 7),
        Size = UDim2.new(1, -130, 0, 24),
        BackgroundTransparency = 1,
        Text = options.Text or "Função",
        TextColor3 = C.White,
        Font = Enum.Font.GothamSemibold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, card)

    local description = Create("TextLabel", {
        Name = "Description",
        Position = UDim2.fromOffset(14, 33),
        Size = UDim2.new(1, -130, 0, 20),
        BackgroundTransparency = 1,
        Text = options.Description or "Toque para alterar o estado",
        TextColor3 = C.Muted,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, card)

    local toggle = Create("TextButton", {
        Name = "ToggleButton",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(104, 38),
        BackgroundColor3 = Color3.fromRGB(65, 48, 52),
        Text = "",
        AutoButtonColor = false
    }, card)
    AddCorner(toggle, 9)

    local status = Create("TextLabel", {
        Name = "Status",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = C.White,
        Font = Enum.Font.GothamBold,
        TextSize = 11
    }, toggle)

    local function render()
        status.Text = enabled and "●  ATIVADO" or "○  DESATIVADO"
        status.TextColor3 = enabled and Color3.fromRGB(125, 255, 155) or C.Muted
        toggle.BackgroundColor3 = enabled and Color3.fromRGB(35, 105, 62) or Color3.fromRGB(65, 48, 52)
        outline.Color = enabled and Color3.fromRGB(65, 190, 105) or accent
        description.Text = enabled and (options.EnabledDescription or "Função em execução") or (options.DisabledDescription or "Função desligada")
    end

    local function setEnabled(value)
        value = value == true
        if enabled == value then return end
        enabled = value
        render()
        if type(options.Callback) == "function" then
            local ok, err = pcall(options.Callback, enabled)
            if not ok then
                warn("[FENIX HUB] Erro ao alterar função:", err)
                enabled = not enabled
                render()
            end
        end
    end

    toggle.Activated:Connect(function()
        setEnabled(not enabled)
    end)
    render()

    return {
        Set = setEnabled,
        Get = function() return enabled end,
        Button = toggle,
        Card = card
    }
end

-- [[ MENU LATERAL ]]
local Sidebar = Create("Frame", {
    Name = "Sidebar",
    Position = UDim2.fromOffset(12, 98),
    Size = UDim2.new(0, 170, 1, -110),
    BackgroundColor3 = C.Panel,
    BorderSizePixel = 0
}, MainFrame)
AddCorner(Sidebar, 10)
Create("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Sidebar)
Create("UIPadding", {
    PaddingTop = UDim.new(0, 10),
    PaddingLeft = UDim.new(0, 10),
    PaddingRight = UDim.new(0, 10)
}, Sidebar)

-- [[ ÁREA DE CONTEÚDO ]]
local Content = Create("Frame", {
    Name = "Content",
    Position = UDim2.fromOffset(192, 98),
    Size = UDim2.new(1, -204, 1, -110),
    BackgroundColor3 = C.Panel,
    BorderSizePixel = 0
}, MainFrame)
AddCorner(Content, 10)

local PageTitle = Create("TextLabel", {
    Size = UDim2.new(1, -24, 0, 32),
    Position = UDim2.fromOffset(15, 12),
    BackgroundTransparency = 1,
    Text = "INÍCIO",
    TextColor3 = C.Orange,
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    TextXAlignment = Enum.TextXAlignment.Left
}, Content)

local Page = Create("ScrollingFrame", {
    Name = "Page",
    Position = UDim2.fromOffset(12, 52),
    Size = UDim2.new(1, -24, 1, -62),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, Content)

local PageLayout = Create("UIListLayout", {
    FillDirection = Enum.FillDirection.Vertical,
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    Padding = UDim.new(0, 12),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Page)
Create("UIPadding", {
    PaddingTop = UDim.new(0, 4),
    PaddingBottom = UDim.new(0, 8),
    PaddingLeft = UDim.new(0, 4),
    PaddingRight = UDim.new(0, 4)
}, Page)

-- [[ BOTÃO FLUTUANTE ]]
local FloatingButton = Create("TextButton", {
    Name = "FenixButton",
    Size = UDim2.fromOffset(64, 64),
    Position = UDim2.new(0, 18, 0.5, -32),
    BackgroundColor3 = Color3.fromRGB(35, 15, 20),
    Text = "🐦‍🔥",
    TextSize = 31,
    TextColor3 = C.White,
    Visible = false
}, ScreenGui)
AddCorner(FloatingButton, 32)
AddStroke(FloatingButton, C.Orange, 2)
Create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(95, 20, 28)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 12, 20))
    }),
    Rotation = 45
}, FloatingButton)
Create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 12),
    Position = UDim2.new(0, 0, 1, -13),
    BackgroundTransparency = 1,
    Text = "FENIX",
    TextColor3 = C.Orange,
    Font = Enum.Font.GothamBold,
    TextSize = 7
}, FloatingButton)

-- [[ CONTROLE DO MENU ]]
CloseButton.Activated:Connect(function()
    MainFrame.Visible = false
    FloatingButton.Visible = true
end)
-- O botão flutuante também pode ser arrastado no PC e no celular.
local floatDragging = false
local floatMoved = false
local floatStart, floatPosition
local floatInput
FloatingButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        floatDragging = true
        floatMoved = false
        floatStart = input.Position
        floatPosition = FloatingButton.Position
        floatInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if not floatDragging then return end
    if input == floatInput or input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - floatStart
        if math.abs(delta.X) > 5 or math.abs(delta.Y) > 5 then
            floatMoved = true
        end
        if floatMoved then
            FloatingButton.Position = UDim2.new(
                floatPosition.X.Scale, floatPosition.X.Offset + delta.X,
                floatPosition.Y.Scale, floatPosition.Y.Offset + delta.Y
            )
        end
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if floatDragging and (input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch) then
        floatDragging = false
        if not floatMoved then
            MainFrame.Visible = true
            FloatingButton.Visible = false
        end
    end
end)
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.Insert then
        FenixConfig.MenuVisible = not FenixConfig.MenuVisible
        MainFrame.Visible = FenixConfig.MenuVisible
        FloatingButton.Visible = not FenixConfig.MenuVisible
    end
end)

-- [[ API DO HUB ]]
local Hub = {
    Config = FenixConfig,
    Colors = C,
    Page = Page,
    PageTitle = PageTitle,
    ScreenGui = ScreenGui,
    MainFrame = MainFrame
}

function Hub.ClearPage()
    for _, child in ipairs(Page:GetChildren()) do
        if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
            child:Destroy()
        end
    end
end

function Hub.SetTitle(value)
    PageTitle.Text = string.upper(tostring(value or "FENIX HUB"))
end

local HubButtonOrder = 0

function Hub.CreateButton(options)
    options = options or {}
    local parent = options.Parent or Page
    local accent = options.AccentColor or C.Orange
    HubButtonOrder = HubButtonOrder + 1

    local card = Create("Frame", {
        Name = "ModuleButton_" .. tostring(HubButtonOrder),
        Size = UDim2.new(1, -12, 0, 58),
        BackgroundColor3 = C.Card,
        BorderSizePixel = 0,
        LayoutOrder = HubButtonOrder
    }, parent)
    AddCorner(card, 10)
    AddStroke(card, accent, 1)

    local tag = Create("TextLabel", {
        Size = UDim2.fromOffset(72, 26),
        Position = UDim2.new(0, 12, 0.5, -13),
        BackgroundColor3 = C.Background,
        Text = options.Tag or "MOD",
        TextColor3 = accent,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextWrapped = true
    }, card)
    AddCorner(tag, 7)

    local button = Create("TextButton", {
        Size = UDim2.new(1, -104, 1, -8),
        Position = UDim2.fromOffset(96, 4),
        BackgroundColor3 = Color3.fromRGB(45, 34, 47),
        BackgroundTransparency = 0.15,
        Text = options.Text or "Botão",
        TextColor3 = C.White,
        Font = Enum.Font.GothamSemibold,
        TextSize = 14,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        AutoButtonColor = true
    }, card)
    AddCorner(button, 8)

    button.Activated:Connect(function()
        button.TextColor3 = accent
        if typeof(options.Callback) == "function" then
            local ok, err = pcall(options.Callback)
            if not ok then
                button.TextColor3 = C.Red
                warn("[FENIX HUB] Erro no botão:", err)
            else
                button.TextColor3 = C.Orange
            end
        end
        task.delay(0.35, function()
            if button and button.Parent then
                button.TextColor3 = C.White
            end
        end)
    end)

    return button
end

-- [[ MENU LATERAL ]]
local function CreateSidebarButton(text, onClick)
    local btn = Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = C.Card,
        Text = text,
        TextColor3 = C.White,
        Font = Enum.Font.GothamSemibold,
        TextSize = 13
    }, Sidebar)
    AddCorner(btn, 7)
    AddStroke(btn, C.Red, 1)
    btn.Activated:Connect(onClick)
    return btn
end

-- [[ IDENTIFICAÇÃO DO JOGO ]]
local JogoAtual
local PlaceIdAtual = tonumber(game.PlaceId)
for _, item in ipairs(JogosSuportados) do
    local ids = item.Id or item.PlaceId
    if type(ids) ~= "table" then ids = {ids} end
    for _, id in ipairs(ids) do
        if tonumber(id) == PlaceIdAtual then
            JogoAtual = item
            break
        end
    end
    if JogoAtual then break end
end

-- [[ CARREGAR MÓDULO DO JOGO ]]
local moduloCarregado = false
local function CarregarModuloJogo()
    if moduloCarregado then
        Hub.SetTitle(JogoAtual.Name .. " • CARREGADO")
        return
    end

    Hub.ClearPage()
    Hub.SetTitle("BAIXANDO " .. string.upper(JogoAtual.Name))

    if type(loadstring) ~= "function" then
        Hub.SetTitle("LOADSTRING INDISPONÍVEL")
        Hub.CreateButton({
            Text = "Seu ambiente precisa disponibilizar loadstring para carregar módulos.",
            Tag = "ERRO",
            AccentColor = C.Red
        })
        return
    end

    local ok, moduleOrError = pcall(function()
        local source = game:HttpGet(JogoAtual.ScriptUrl)
        assert(type(source) == "string" and #source > 0, "O GitHub retornou um arquivo vazio.")
        local chunk, compileError = loadstring(source)
        assert(type(chunk) == "function", compileError or "Erro ao compilar o módulo.")
        return chunk()
    end)

    if not ok then
        Hub.SetTitle("FALHA NO DOWNLOAD/LOADSTRING")
        Hub.CreateButton({
            Text = "Erro: " .. tostring(moduleOrError),
            Tag = "ERRO",
            AccentColor = C.Red
        })
        warn("[FENIX HUB] Falha ao baixar/compilar módulo:", moduleOrError)
        return
    end

    if type(moduleOrError) ~= "table" or type(moduleOrError.Init) ~= "function" then
        Hub.SetTitle("MÓDULO INVÁLIDO")
        Hub.CreateButton({
            Text = "O arquivo foi executado, mas não retornou uma tabela com Init(Hub).",
            Tag = "ERRO",
            AccentColor = C.Red
        })
        warn("[FENIX HUB] O módulo precisa terminar com return NomeDoModulo.")
        return
    end

    local initOk, initError = pcall(function()
        moduleOrError.Init(Hub)
    end)
    if not initOk then
        Hub.SetTitle("ERRO NA INICIALIZAÇÃO")
        Hub.CreateButton({
            Text = "O módulo apresentou um erro durante Init().",
            Tag = "ERRO",
            AccentColor = C.Red
        })
        warn("[FENIX HUB] Erro em Init():", initError)
        return
    end

    moduloCarregado = true
    Hub.SetTitle(JogoAtual.Name)
end

-- [[ TELA DO JOGO ATUAL ]]
local function AbrirTelaJogoAtual()
    Hub.ClearPage()
    if not JogoAtual then
        Hub.SetTitle("JOGO NÃO SUPORTADO")
        Hub.CreateButton({
            Text = "PlaceId: " .. tostring(game.PlaceId),
            Tag = "INFO",
            AccentColor = C.Red
        })
        Hub.CreateButton({
            Text = "Copiar PlaceId pelo console",
            Tag = "INFO",
            AccentColor = C.Orange,
            Callback = function()
                print("FENIX HUB PlaceId:", tostring(game.PlaceId))
            end
        })
        return
    end

    Hub.SetTitle(JogoAtual.Name)
    Hub.CreateButton({
        Text = JogoAtual.Name .. " está na lista de jogos.",
        Tag = "SUPORTADO",
        AccentColor = C.Orange
    })
    Hub.CreateButton({
        Text = "Carregar funções de " .. JogoAtual.Name,
        Tag = "INICIAR",
        AccentColor = C.Red,
        Callback = CarregarModuloJogo
    })
end

-- [[ ABA PLAYER: SLIDERS DE VELOCIDADE E PULO ]]
local PlayerSettings = {
    Speed = 16,
    Jump = 50
}

local function GetHumanoid()
    local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    return character:FindFirstChildOfClass("Humanoid")
end

local function ApplyPlayerSettings()
    local humanoid = GetHumanoid()
    if not humanoid then return end
    humanoid.WalkSpeed = PlayerSettings.Speed
    pcall(function()
        humanoid.UseJumpPower = true
        humanoid.JumpPower = PlayerSettings.Jump
    end)
end

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    ApplyPlayerSettings()
end)

local function CreateSlider(title, minimum, maximum, initial, suffix, callback)
    local card = Create("Frame", {
        Size = UDim2.new(1, -6, 0, 82),
        BackgroundColor3 = C.Card,
        BorderSizePixel = 0
    }, Page)
    AddCorner(card, 10)
    AddStroke(card, Color3.fromRGB(105, 48, 55), 1)

    local label = Create("TextLabel", {
        Position = UDim2.fromOffset(14, 8),
        Size = UDim2.new(1, -100, 0, 22),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = C.White,
        Font = Enum.Font.GothamSemibold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left
    }, card)
    local valueLabel = Create("TextLabel", {
        Position = UDim2.new(1, -86, 0, 8),
        Size = UDim2.fromOffset(72, 22),
        BackgroundTransparency = 1,
        Text = tostring(initial) .. suffix,
        TextColor3 = C.Orange,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Right
    }, card)

    local track = Create("Frame", {
        Position = UDim2.new(0, 14, 0, 48),
        Size = UDim2.new(1, -28, 0, 8),
        BackgroundColor3 = Color3.fromRGB(65, 53, 65),
        BorderSizePixel = 0
    }, card)
    AddCorner(track, 5)
    local fill = Create("Frame", {
        Size = UDim2.new((initial - minimum) / (maximum - minimum), 0, 1, 0),
        BackgroundColor3 = C.Red,
        BorderSizePixel = 0
    }, track)
    AddCorner(fill, 5)
    local knob = Create("Frame", {
        Size = UDim2.fromOffset(18, 18),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new((initial - minimum) / (maximum - minimum), 0, 0.5, 0),
        BackgroundColor3 = C.Orange,
        BorderSizePixel = 0,
        ZIndex = 3
    }, track)
    AddCorner(knob, 9)
    AddStroke(knob, C.White, 1)

    local sliding = false
    local function SetFromX(x)
        local width = math.max(track.AbsoluteSize.X, 1)
        local alpha = math.clamp((x - track.AbsolutePosition.X) / width, 0, 1)
        local value = math.floor(minimum + (maximum - minimum) * alpha + 0.5)
        local normalized = (value - minimum) / (maximum - minimum)
        fill.Size = UDim2.new(normalized, 0, 1, 0)
        knob.Position = UDim2.new(normalized, 0, 0.5, 0)
        valueLabel.Text = tostring(value) .. suffix
        callback(value)
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
            SetFromX(input.Position.X)
        end
    end)
    knob.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            SetFromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            sliding = false
        end
    end)
end

local function AbrirAbaPlayer()
    Hub.ClearPage()
    Hub.SetTitle("PLAYER • MOVIMENTO")
    Hub.CreateButton({
        Text = "Ajuste os controles arrastando as barras abaixo.",
        Tag = "PLAYER",
        AccentColor = C.Orange
    })
    CreateSlider("Velocidade (WalkSpeed)", 16, 100, PlayerSettings.Speed, " u", function(value)
        PlayerSettings.Speed = value
        ApplyPlayerSettings()
    end)
    CreateSlider("Pulo (JumpPower)", 50, 150, PlayerSettings.Jump, " u", function(value)
        PlayerSettings.Jump = value
        ApplyPlayerSettings()
    end)
    Hub.CreateButton({
        Text = "Restaurar velocidade e pulo padrão",
        Tag = "RESET",
        AccentColor = C.Red,
        Callback = function()
            PlayerSettings.Speed = 16
            PlayerSettings.Jump = 50
            ApplyPlayerSettings()
            AbrirAbaPlayer()
        end
    })
end

-- [[ INICIALIZAÇÃO E NAVEGAÇÃO ]]
local function AbrirInicio()
    Hub.ClearPage()
    Hub.SetTitle("INÍCIO")
    Hub.CreateButton({
        Text = "Bem-vindo ao Fenix Hub. Selecione uma aba ao lado.",
        Tag = "FENIX",
        AccentColor = C.Orange
    })
    Hub.CreateButton({
        Text = "Abra Player para ajustar velocidade e pulo.",
        Tag = "DICA",
        AccentColor = C.Red
    })
end

CreateSidebarButton("⌂  Início", AbrirInicio)
CreateSidebarButton("◈  Jogo Atual", AbrirTelaJogoAtual)
CreateSidebarButton("♟  Player", AbrirAbaPlayer)
AbrirInicio()
print("🔥 FENIX HUB " .. tostring(FenixConfig.Version) .. " iniciado!")
