--==================================================
-- FENIX HUB | V2.0
-- Interface principal + Carregador Modular (PT-BR)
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
	Version = "V2.0",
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
	Create("UICorner" == "UICorner" and "UICorner", {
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

local SidebarLayout = Create("UIListLayout", {
	Padding = UDim.new(0, 6),
	SortOrder = Enum.SortOrder.LayoutOrder
}, Sidebar)

local SidebarPadding = Create("UIPadding", {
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

-- [[ API DO HUB PARA OS MÓDULOS ]]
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

-- [[ CARREGAMENTO DE JOGOSSUPORTADOS.LUA ]]
local function ResolverCaminhoJogos()
        local candidatos = {
                "JogosSuportados.lua",
                "jogossuportados.lua",
                "FenixHub/JogosSuportados.lua",
                "workspace/JogosSuportados.lua"
        }

        if typeof(isfile) == "function" then
                for _, caminho in ipairs(candidatos) do
                        local ok, existe = pcall(isfile, caminho)
                        if ok and existe then
                                return caminho
                        end
                end
        end

        return nil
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
        end

        if type(modulo) == "string" and typeof(readfile) == "function" and typeof(isfile) == "function" then
                local okExists, existe = pcall(isfile, modulo)
                if okExists and existe then
                        local okRead, codigo = pcall(readfile, modulo)
                        if okRead and type(codigo) == "string" then
                                local chunk = loadstring(codigo)
                                if type(chunk) == "function" then
                                        local okRun, resultado = pcall(chunk)
                                        if okRun and type(resultado) == "table" then
                                                return resultado
                                        end
                                end
                        end
                end
        end

        return nil
end

local function CarregarJogosSuportados()
        local caminho = ResolverCaminhoJogos()
        if not caminho then
                warn("[FENIX HUB] Arquivo JogosSuportados.lua não encontrado na pasta do executor.")
                return {}
        end

        local ok, listaOuErro = pcall(function()
                if typeof(readfile) ~= "function" then
                        error("Função readfile indisponível neste executor.")
                end
                local conteudo = readfile(caminho)
                local chunk = loadstring(conteudo)
                if type(chunk) ~= "function" then
                        error("Erro de sintaxe em " .. caminho)
                end
                return chunk()
        end)

        if ok and type(listaOuErro) == "table" then
                print("[FENIX HUB] Carregado de:", caminho, "| Jogos:", #listaOuErro)
                return listaOuErro
        end

        warn("[FENIX HUB] Não foi possível carregar " .. caminho .. ":", listaOuErro)
        return {}
end

local JogosSuportados = CarregarJogosSuportados()
local JogoAtual = nil

local PlaceIdAtual = tonumber(game.PlaceId)

for _, item in ipairs(JogosSuportados) do
        if type(item) == "table" then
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
        end
        if JogoAtual then
                break
        end
end

local function AbrirTelaJogoAtual()
        Hub.ClearPage()
        local moduloBruto = JogoAtual and (JogoAtual.Modulo or JogoAtual.Module)
        local moduloJogo = CarregarModulo(moduloBruto)
        local nomeJogo = JogoAtual and (JogoAtual.Nome or JogoAtual.Name)

        if moduloJogo and typeof(moduloJogo.Init) == "function" then
                Hub.SetTitle(nomeJogo or "JOGO SUPORTADO")
                local okInit, errInit = pcall(function()
                        moduloJogo.Init(Hub)
                end)
                if not okInit then
                        warn("[FENIX HUB] Erro ao iniciar módulo do jogo:", errInit)
                        Hub.CreateButton({
                                Text = "Erro ao carregar funções do jogo (veja o console)",
                                Tag = "ERRO",
                                AccentColor = C.Red
                        })
                end
        else
                Hub.SetTitle("JOGO NÃO SUPORTADO")
                Hub.CreateButton({
                        Text = "PlaceId atual: " .. tostring(game.PlaceId) .. " (Sem suporte)",
                        Tag = "INFO",
                        AccentColor = C.Red,
                        Callback = function()
                                if typeof(setclipboard) == "function" then
                                        setclipboard(tostring(game.PlaceId))
                                        print("[FENIX HUB] PlaceId copiado:", game.PlaceId)
                                end
                        end
                })
        end
end


-- [[ MENU E INICIALIZAÇÃO ]]
CreateSidebarButton("Jogo Atual", AbrirTelaJogoAtual)

AbrirTelaJogoAtual()

print("🔥 FENIX HUB V2.0 iniciado!")
