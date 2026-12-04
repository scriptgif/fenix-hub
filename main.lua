
--==================================================
-- FENIX HUB | V2.1
-- Interface principal + Carregador Modular
-- Jogos suportados integrados na main.lua
--==================================================

-- [[ SERVIÇOS ]]
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- [[ CONFIGURAÇÕES ]]
local FenixConfig = {
    Name = "FENIX HUB",
    Version = "V2.1",
    MenuVisible = true,

    BaseUrl = "https://raw.githubusercontent.com/scriptgif/fenix-hub/refs/heads/main/",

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

local C = FenixConfig.Theme

-- [[ LIMPAR INTERFACE ANTIGA ]]
local OldGui = PlayerGui:FindFirstChild("FenixHub")

if OldGui then
    OldGui:Destroy()
end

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
    Create("UICorner", {
        CornerRadius = UDim.new(0, radius or 8)
    }, object)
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

-- [[ CABEÇALHO ]]
local Header = Create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 86),
    BackgroundColor3 = Color3.fromRGB(28, 12, 18),
    BorderSizePixel = 0
}, MainFrame)

AddCorner(Header, 15)

local Title = Create("TextLabel", {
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

local Subtitle = Create("TextLabel", {
    Size = UDim2.fromOffset(300, 22),
    Position = UDim2.fromOffset(25, 52),
    BackgroundTransparency = 1,
    Text = "VOE MAIS ALTO • " .. FenixConfig.Version,
    TextColor3 = C.Orange,
    Font = Enum.Font.GothamSemibold,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local PhoenixIcon = Create("TextLabel", {
    Size = UDim2.fromOffset(50, 50),
    Position = UDim2.new(1, -95, 0, 12),
    BackgroundTransparency = 1,
    Text = "🔥",
    TextSize = 32
}, Header)

-- [[ BOTÃO FECHAR ]]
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
    CanvasSize = UDim2.new()
}, Content)

local PageLayout = Create("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Page)

PageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    Page.CanvasSize = UDim2.fromOffset(
        0,
        PageLayout.AbsoluteContentSize.Y + 8
    )
end)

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
CloseButton.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    FloatingButton.Visible = true
end)

FloatingButton.MouseButton1Click:Connect(function()
    MainFrame.Visible = true
    FloatingButton.Visible = false
end)

-- [[ TECLA INSERT ]]
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.Insert then
        FenixConfig.MenuVisible = not FenixConfig.MenuVisible
        MainFrame.Visible = FenixConfig.MenuVisible
        FloatingButton.Visible = not FenixConfig.MenuVisible
    end
end)

--==================================================
-- API DO HUB
--==================================================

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
        if not child:IsA("UIListLayout")
        and not child:IsA("UIPadding") then
            child:Destroy()
        end
    end
end

function Hub.SetTitle(text)
    PageTitle.Text = string.upper(tostring(text or "FENIX HUB"))
end

function Hub.CreateButton(options)
    options = options or {}

    local parent = options.Parent or Page
    local accent = options.AccentColor or C.Orange
    local tagText = options.Tag or "MOD"

    local Card = Create("Frame", {
        Size = UDim2.new(1, -6, 0, 46),
        BackgroundColor3 = C.Card,
        BorderSizePixel = 0
    }, parent)

    AddCorner(Card, 8)
    AddStroke(Card, accent, 1)

    local Tag = Create("TextLabel", {
        Size = UDim2.fromOffset(64, 24),
        Position = UDim2.fromOffset(10, 11),
        BackgroundColor3 = C.Background,
        Text = tagText,
        TextColor3 = accent,
        Font = Enum.Font.GothamBold,
        TextSize = 11
    }, Card)

    AddCorner(Tag, 6)

    local Button = Create("TextButton", {
        Size = UDim2.new(1, -86, 1, 0),
        Position = UDim2.fromOffset(82, 0),
        BackgroundTransparency = 1,
        Text = options.Text or "Botão",
        TextColor3 = C.White,
        Font = Enum.Font.GothamSemibold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left
    }, Card)

    Button.MouseButton1Click:Connect(function()
        if typeof(options.Callback) == "function" then
            options.Callback()
        end
    end)

    return Button
end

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

    btn.MouseButton1Click:Connect(onClick)

    return btn
end

--==================================================
-- CARREGADOR DE MÓDULOS
--==================================================

local function ExecutarCodigoLua(codigo, origem)
    if type(codigo) ~= "string" or #codigo == 0 then
        warn("[FENIX HUB] Código vazio:", origem)
        return nil
    end

    local compilado, erro = loadstring(codigo)

    if type(compilado) ~= "function" then
        warn("[FENIX HUB] Erro de compilação:", erro)
        return nil
    end

    local ok, resultado = pcall(compilado)

    if not ok then
        warn("[FENIX HUB] Erro ao executar:", resultado)
        return nil
    end

    return resultado
end

local function CarregarModulo(modulo)
    if type(modulo) == "table" then
        return modulo
    end

    if type(modulo) == "function" then
        local ok, resultado = pcall(modulo)

        if ok and type(resultado) == "table" then
            return resultado
        end

        return nil
    end

    if type(modulo) ~= "string" then
        return nil
    end

    local url

    if string.match(modulo, "^https?://") then
        url = modulo
    else
        url = FenixConfig.BaseUrl .. string.gsub(modulo, "^/+", "")
    end

    local ok, codigo = pcall(function()
        return game:HttpGet(url)
    end)

    if not ok then
        warn("[FENIX HUB] Falha no download:", codigo)
        return nil
    end

    return ExecutarCodigoLua(codigo, url)
end

--==================================================
-- JOGOS SUPORTADOS
--==================================================

local JogosSuportados = {

    {
        Name = "Steel Fighters",

        Id = {
            -- INSIRA AQUI O PLACEID DO STEEL FIGHTERS
        },

        Module = "SteelFighters.lua"
    },

    -- NOVOS JOGOS:
    -- {
    --     Name = "Nome do jogo",
    --     Id = {123456789},
    --     Module = "NomeDoModulo.lua"
    -- },

}

--==================================================
-- IDENTIFICAÇÃO DO JOGO
--==================================================

local JogoAtual = nil
local PlaceIdAtual = tonumber(game.PlaceId)

for _, item in ipairs(JogosSuportados) do

    local idJogo = item.Id or item.PlaceId

    if type(idJogo) == "table" then

        for _, subId in ipairs(idJogo) do

            if tonumber(subId) == PlaceIdAtual then
                JogoAtual = item
                break
            end

        end

    elseif tonumber(idJogo) == PlaceIdAtual then

        JogoAtual = item

    end

    if JogoAtual then
        break
    end

end

--==================================================
-- ABRIR MÓDULO DO JOGO
--==================================================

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
            Text = "Copiar PlaceId",
            Tag = "COPIAR",
            Callback = function()

                if typeof(setclipboard) == "function" then
                    setclipboard(tostring(game.PlaceId))
                end

            end
        })

        return
    end

    Hub.SetTitle(JogoAtual.Name or "JOGO SUPORTADO")

    local moduloJogo = CarregarModulo(
        JogoAtual.Module or JogoAtual.Modulo
    )

    if moduloJogo and typeof(moduloJogo.Init) == "function" then

        local ok, erro = pcall(function()
            moduloJogo.Init(Hub)
        end)

        if not ok then

            warn("[FENIX HUB] Erro ao iniciar módulo:", erro)

            Hub.CreateButton({
                Text = "Erro ao iniciar módulo. Consulte o console.",
                Tag = "ERRO",
                AccentColor = C.Red
            })

        end

    else

        Hub.CreateButton({
            Text = "Não foi possível carregar o módulo.",
            Tag = "ERRO",
            AccentColor = C.Red
        })

    end

end

--==================================================
-- INICIALIZAÇÃO
--==================================================

CreateSidebarButton("Jogo Atual", AbrirTelaJogoAtual)

AbrirTelaJogoAtual()

print("🔥 FENIX HUB V2.1 iniciado!")
