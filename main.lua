--==================================================
-- FENIX HUB | V2.3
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
    Version = "V2.3",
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
    Create("UIStroke", {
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
    Size = UDim2.fromOffset(760, 500),
    Position = UDim2.new(0.5, -380, 0.5, -250),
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
    UIScale.Scale = math.clamp(math.min(viewport.X / 790, viewport.Y / 530), 0.55, 1)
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

-- [[ MENU LATERAL ]]
local Sidebar = Create("Frame", {
    Name = "Sidebar",
    Position = UDim2.fromOffset(12, 98),
    Size = UDim2.new(0, 158, 1, -110),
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
    Position = UDim2.fromOffset(180, 98),
    Size = UDim2.new(1, -192, 1, -110),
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
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Page)

-- [[ BOTÃO FLUTUANTE ]]
local FloatingButton = Create("TextButton", {
    Name = "FenixButton",
    Size = UDim2.fromOffset(54, 54),
    Position = UDim2.new(0, 16, 0.5, -27),
    BackgroundColor3 = C.Background,
    Text = "🔥",
    TextSize = 27,
    TextColor3 = C.White,
    Visible = false
}, ScreenGui)
AddCorner(FloatingButton, 27)
AddStroke(FloatingButton, C.Red, 2)

-- [[ CONTROLE DO MENU ]]
CloseButton.Activated:Connect(function()
    MainFrame.Visible = false
    FloatingButton.Visible = true
end)
FloatingButton.Activated:Connect(function()
    MainFrame.Visible = true
    FloatingButton.Visible = false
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

function Hub.CreateButton(options)
    options = options or {}
    local parent = options.Parent or Page
    local accent = options.AccentColor or C.Orange
    local card = Create("Frame", {
        Size = UDim2.new(1, -6, 0, 46),
        BackgroundColor3 = C.Card,
        BorderSizePixel = 0
    }, parent)
    AddCorner(card, 8)
    AddStroke(card, accent, 1)

    local tag = Create("TextLabel", {
        Size = UDim2.fromOffset(64, 24),
        Position = UDim2.fromOffset(10, 11),
        BackgroundColor3 = C.Background,
        Text = options.Tag or "MOD",
        TextColor3 = accent,
        Font = Enum.Font.GothamBold,
        TextSize = 11
    }, card)
    AddCorner(tag, 6)

    local button = Create("TextButton", {
        Size = UDim2.new(1, -86, 1, 0),
        Position = UDim2.fromOffset(82, 0),
        BackgroundTransparency = 1,
        Text = options.Text or "Botão",
        TextColor3 = C.White,
        Font = Enum.Font.GothamSemibold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left
    }, card)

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

-- [[ INICIALIZAÇÃO ]]
CreateSidebarButton("Jogo Atual", AbrirTelaJogoAtual)
AbrirTelaJogoAtual()
print("🔥 FENIX HUB " .. tostring(FenixConfig.Version) .. " iniciado!")
