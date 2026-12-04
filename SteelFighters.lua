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
local savedBaseCFrame = nil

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

-- Retorna a pasta exata onde os metais aparecem.
local function GetJunkyardFolder()
    local clientFolder = workspace:FindFirstChild("Client")
    if not clientFolder then return nil end
    return clientFolder:FindFirstChild("Junkyard")
end

-- Cada metal pode ser uma peça ou um Model com várias peças.
local function GetMetalTargets()
    local folder = GetJunkyardFolder()
    if not folder then return {} end

    local targets = {}
    local seen = {}

    for _, obj in ipairs(folder:GetDescendants()) do
        if obj:IsA("BasePart") then
            local model = obj:FindFirstAncestorOfClass("Model")
            local target = obj

            if model and model:IsDescendantOf(folder) then
                target = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true) or obj
            end

            if target and not seen[target] then
                seen[target] = true
                table.insert(targets, target)
            end
        end
    end

    return targets
end

local function SetAutoScrap(enabled)
    autoFarmScrap = enabled

    if not enabled then
        print("[Steel Fighters] Auto Scrap desativado.")
        return
    end

    local _, root = GetCharacterParts()
    if not root then
        autoFarmScrap = false
        warn("[Steel Fighters] Não foi possível salvar a base: personagem não encontrado.")
        return
    end

    -- A posição do jogador ao ativar o recurso é a base de retorno.
    savedBaseCFrame = root.CFrame
    print("[Steel Fighters] Base salva:", savedBaseCFrame.Position)

    task.spawn(function()
        while autoFarmScrap do
            local folder = GetJunkyardFolder()

            if not folder then
                warn("[Steel Fighters] Workspace.Client.Junkyard não foi encontrado.")
                task.wait(2)
            else
                local targets = GetMetalTargets()

                for _, metalPart in ipairs(targets) do
                    if not autoFarmScrap then break end

                    local _, currentRoot = GetCharacterParts()
                    if not currentRoot then
                        task.wait(1)
                        break
                    end

                    if metalPart and metalPart.Parent then
                        -- Aproxima o personagem do metal para acionar a coleta por toque.
                        currentRoot.CFrame = metalPart.CFrame + Vector3.new(0, 2.5, 0)
                        task.wait(0.35)
                    end
                end

                -- Volta à posição salva após visitar os metais encontrados.
                if autoFarmScrap and savedBaseCFrame then
                    local _, currentRoot = GetCharacterParts()
                    if currentRoot then
                        currentRoot.CFrame = savedBaseCFrame
                    end
                end

                -- Aguarda novos metais surgirem antes de fazer outra varredura.
                task.wait(1.5)
            end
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
        Text = "Ativar / Desativar Auto Scrap (base salva ao ativar)",
        Tag = "AUTO",
        AccentColor = Hub.Colors.Orange,
        Callback = function()
            SetAutoScrap(not autoFarmScrap)
            print("[Steel Fighters] Auto Scrap:", autoFarmScrap and "ATIVADO" or "DESATIVADO")
        end
    })
end

return SteelFighters
