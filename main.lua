
--==================================================
-- FENIX HUB | V2.0
-- Interface principal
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
    Text = "FENIX HUB",
    TextColor3 = C.White,
    Font = Enum.Font.GothamBold,
    TextSize = 29,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local Subtitle = Create("TextLabel", {
    Size = UDim2.fromOffset(300, 22),
    Position = UDim2.fromOffset(25, 52),
    BackgroundTransparency = 1,
    Text = "VOE MAIS ALTO  •  V2.0",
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

print("🔥 FENIX HUB V2.0 iniciado!")
