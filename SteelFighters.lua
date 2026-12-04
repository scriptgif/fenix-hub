--==================================================
-- FENIX HUB | MÓDULO STEEL FIGHTERS
--==================================================

local SteelFighters = {
    Name = "Steel Fighters",
    PlaceId = 74122653145285
}

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local autoFarmScrap = false

local function GetCharacterParts()
    local character = LocalPlayer and LocalPlayer.Character
    if not character then return nil, nil end
    return character, character:FindFirstChild("HumanoidRootPart")
end

local function SetWalkSpeed(speed)
    local character = LocalPlayer and LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid then
        warn("[Steel Fighters] Personagem/Humanoid não encontrado.")
        return false
    end
    humanoid.WalkSpeed = speed
    return true
end

local function FindTargetPart(targetName)
    local target = workspace:FindFirstChild(targetName, true)
    if not target then return nil end
    if target:IsA("BasePart") then return target end
    if target:IsA("Model") then
        return target.PrimaryPart or target:FindFirstChildWhichIsA("BasePart", true)
    end
    return nil
end

local function TeleportToPartName(targetName)
    local _, root = GetCharacterParts()
    if not root then
        warn("[Steel Fighters] Personagem não encontrado para teleporte.")
        return
    end

    local targetPart = FindTargetPart(targetName)
    if not targetPart then
        warn("[Steel Fighters] Destino não encontrado:", targetName)
        return
    end

    root.CFrame = targetPart.CFrame + Vector3.new(0, 4, 0)
end

local function SetAutoScrap(enabled)
    autoFarmScrap = enabled
    if not enabled then return end

    task.spawn(function()
        while autoFarmScrap do
            local _, root = GetCharacterParts()
            if root then
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if not autoFarmScrap then break end
                    if obj:IsA("BasePart")
                    and string.find(string.lower(obj.Name), "scrap", 1, true) then
                        root = select(2, GetCharacterParts())
                        if not root then break end
                        root.CFrame = obj.CFrame + Vector3.new(0, 2, 0)
                        task.wait(0.25)
                    end
                end
            end
            task.wait(0.5)
        end
    end)
end

function SteelFighters.Init(Hub)
    if type(Hub) ~= "table" or type(Hub.CreateButton) ~= "function" then
        error("Hub inválido: CreateButton não encontrado.")
    end

    Hub.ClearPage()
    Hub.SetTitle("STEEL FIGHTERS")

    Hub.CreateButton({
        Text = "Velocidade Rápida (32)",
        Tag = "SPEED",
        AccentColor = Hub.Colors.Orange,
        Callback = function()
            if SetWalkSpeed(32) then
                print("[Steel Fighters] WalkSpeed definido para 32.")
            end
        end
    })

    Hub.CreateButton({
        Text = "Velocidade Normal (16)",
        Tag = "RESET",
        AccentColor = Hub.Colors.Red,
        Callback = function()
            SetWalkSpeed(16)
        end
    })

    Hub.CreateButton({
        Text = "Ir para o Junkyard",
        Tag = "TP",
        AccentColor = Hub.Colors.Orange,
        Callback = function()
            TeleportToPartName("Junkyard")
        end
    })

    Hub.CreateButton({
        Text = "Ir para a Arena / Boss",
        Tag = "ARENA",
        AccentColor = Hub.Colors.Red,
        Callback = function()
            TeleportToPartName("ArenaSpawn")
        end
    })

    Hub.CreateButton({
        Text = "Ativar / Desativar Auto Scrap",
        Tag = "SCRAP",
        AccentColor = Hub.Colors.Orange,
        Callback = function()
            SetAutoScrap(not autoFarmScrap)
            print("[Steel Fighters] Auto Scrap:", autoFarmScrap and "ATIVADO" or "DESATIVADO")
        end
    })
end

return SteelFighters
