--==================================================
-- FENIX HUB | MÓDULO STEEL FIGHTERS V2.6
--==================================================

local SteelFighters = {
    Name = "Steel Fighters",
    PlaceId = 74122653145285
}

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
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

local activeMoveConnection = nil
local moveToken = 0

local function TweenCharacterTo(targetCFrame, duration)
    local character, root = GetCharacterParts()
    if not character or not root then
        warn("[Steel Fighters] Personagem não encontrado para movimento.")
        return false
    end

    moveToken = moveToken + 1
    local thisMove = moveToken
    if activeMoveConnection then
        activeMoveConnection:Disconnect()
        activeMoveConnection = nil
    end

    local startCFrame = character:GetPivot()
    local distance = (startCFrame.Position - targetCFrame.Position).Magnitude
    if distance < 2 then
        character:PivotTo(targetCFrame)
        return true
    end

    local travelTime = duration or math.clamp(distance / 45, 1, 8)
    local elapsed = 0
    local completed = false

    -- Interpola o Pivot do personagem ao longo do tempo.
    -- Diferente de alterar CFrame uma única vez, atualiza o modelo durante o trajeto.
    local connection
    connection = game:GetService("RunService").Heartbeat:Connect(function(dt)
        if thisMove ~= moveToken then
            connection:Disconnect()
            return
        end
        if not character.Parent or not root.Parent then
            connection:Disconnect()
            return
        end

        elapsed = math.min(elapsed + dt, travelTime)
        local alpha = math.clamp(elapsed / travelTime, 0, 1)
        local eased = alpha * alpha * (3 - 2 * alpha)
        character:PivotTo(startCFrame:Lerp(targetCFrame, eased))

        if alpha >= 1 then
            character:PivotTo(targetCFrame)
            completed = true
            connection:Disconnect()
        end
    end)
    activeMoveConnection = connection

    while thisMove == moveToken and not completed and character.Parent do
        task.wait()
    end

    if activeMoveConnection == connection then
        activeMoveConnection = nil
    end
    return completed and thisMove == moveToken
end

local function TeleportToPartName(targetName)
    local targetPart = FindTargetPart(targetName)
    if not targetPart then
        warn("[Steel Fighters] Destino não encontrado:", targetName)
        return
    end

    TweenCharacterTo(targetPart.CFrame + Vector3.new(0, 4, 0))
end

-- Retorna a pasta exata onde os metais aparecem.
local function GetJunkyardFolder()
    local clientFolder = workspace:FindFirstChild("Client")
    if not clientFolder then return nil end
    return clientFolder:FindFirstChild("Junkyard")
end

-- Localiza cada interação ProximityPrompt (tecla E) dentro do Junkyard.
-- Só considera objetos que realmente tenham um prompt de coleta.
local function GetMetalTargets()
    local folder = GetJunkyardFolder()
    if not folder then return {} end

    local targets = {}
    local seen = {}

    for _, prompt in ipairs(folder:GetDescendants()) do
        if prompt:IsA("ProximityPrompt") and prompt.Enabled then
            local parent = prompt.Parent
            local part = nil

            if parent and parent:IsA("BasePart") then
                part = parent
            elseif parent and parent:IsA("Model") then
                part = parent.PrimaryPart or parent:FindFirstChildWhichIsA("BasePart", true)
            elseif parent then
                part = parent:FindFirstAncestorWhichIsA("BasePart")
            end

            if not part and parent then
                local model = parent:FindFirstAncestorOfClass("Model")
                if model then
                    part = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
                end
            end

            if part and not seen[prompt] then
                seen[prompt] = true
                table.insert(targets, {
                    Part = part,
                    Prompt = prompt
                })
            end
        end
    end

    return targets
end

local function ReturnToSavedBase()
    if not savedBaseCFrame then return end
    TweenCharacterTo(savedBaseCFrame)
end

local function CollectWithE(target)
    local prompt = target and target.Prompt
    local part = target and target.Part

    if not prompt or not prompt.Parent or not prompt.Enabled then
        return false
    end

    local character, root = GetCharacterParts()
    if not character or not root or not part or not part.Parent then
        return false
    end

    -- Aproxima o personagem respeitando a distância máxima do prompt.
    local promptPosition = part.Position
    local direction = (root.Position - promptPosition)
    if direction.Magnitude < 0.1 then
        direction = Vector3.new(0, 0, 1)
    else
        direction = direction.Unit
    end
    local safeDistance = math.max(3, math.min(prompt.MaxActivationDistance - 1, 7))
    local interactionPosition = promptPosition + direction * safeDistance + Vector3.new(0, 1.5, 0)
    local lookAt = Vector3.new(promptPosition.X, interactionPosition.Y, promptPosition.Z)
    local targetCFrame = CFrame.lookAt(interactionPosition, lookAt)

    local reached = TweenCharacterTo(targetCFrame)
    if not reached then return false end
    task.wait(0.35)

    if not autoFarmScrap or not prompt.Parent or not prompt.Enabled then
        return false
    end

    -- Deixa o ProximityPrompt controlar a interação real pela tecla E.
    local began = pcall(function()
        prompt:InputHoldBegin()
    end)
    if not began then
        warn("[Steel Fighters] InputHoldBegin falhou neste ProximityPrompt.")
        return false
    end

    local holdTime = math.max(3, prompt.HoldDuration)
    local elapsed = 0
    while elapsed < holdTime do
        if not autoFarmScrap or not prompt.Parent or not prompt.Enabled then
            break
        end
        task.wait(0.05)
        elapsed = elapsed + 0.05
    end

    pcall(function()
        prompt:InputHoldEnd()
    end)

    return elapsed >= holdTime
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

    -- Salva a posição atual como base antes de iniciar o ciclo.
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

                if #targets == 0 then
                    task.wait(1.5)
                else
                    for _, target in ipairs(targets) do
                        if not autoFarmScrap then break end

                        local collected = CollectWithE(target)

                        -- Depois de cada tentativa de coleta, retorna à base.
                        if autoFarmScrap then
                            ReturnToSavedBase()
                        end

                        if collected then
                            print("[Steel Fighters] Interação de coleta concluída.")
                        end

                        task.wait(0.35)
                    end
                end
            end

            -- Repete a busca para encontrar os próximos metais que surgirem.
            if autoFarmScrap then
                task.wait(1)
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
        Text = "Definir velocidade rápida (32)",
        Tag = "AÇÃO",
        AccentColor = Hub.Colors.Orange,
        Callback = function()
            if SetWalkSpeed(32) then
                print("[Steel Fighters] Velocidade rápida ativada.")
            end
        end
    })

    Hub.CreateButton({
        Text = "Restaurar velocidade normal (16)",
        Tag = "RESET",
        AccentColor = Hub.Colors.Red,
        Callback = function()
            SetWalkSpeed(16)
        end
    })

    Hub.CreateButton({
        Text = "Mover até o Junkyard",
        Tag = "MOVIMENTO",
        AccentColor = Hub.Colors.Orange,
        Callback = function()
            TeleportToPartName("Junkyard")
        end
    })

    Hub.CreateButton({
        Text = "Mover até a Arena / Boss",
        Tag = "MOVIMENTO",
        AccentColor = Hub.Colors.Red,
        Callback = function()
            TeleportToPartName("ArenaSpawn")
        end
    })

    if type(Hub.CreateToggle) == "function" then
        Hub.CreateToggle({
            Text = "Auto Scrap",
            Description = "Coleta ferro usando ProximityPrompt",
            EnabledDescription = "Indo até o ferro, segurando E e voltando à base",
            DisabledDescription = "Desligado • toque para iniciar",
            Tag = "AUTO",
            AccentColor = Hub.Colors.Orange,
            Callback = function(enabled)
                SetAutoScrap(enabled)
                print("[Steel Fighters] Auto Scrap:", enabled and "ATIVADO" or "DESATIVADO")
            end
        })
    else
        Hub.CreateButton({
            Text = "Ativar / Desativar Auto Scrap",
            Tag = "AUTO",
            AccentColor = Hub.Colors.Orange,
            Callback = function()
                SetAutoScrap(not autoFarmScrap)
            end
        })
    end
end

return SteelFighters
