--==================================================
-- FENIX HUB | MÓDULO STEEL FIGHTERS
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

local function TweenCharacterTo(targetCFrame, duration)
    local _, root = GetCharacterParts()
    if not root then
        warn("[Steel Fighters] Personagem não encontrado para movimento.")
        return false
    end

    local distance = (root.Position - targetCFrame.Position).Magnitude
    local travelTime = duration or math.clamp(distance / 65, 0.7, 4)
    local tween = TweenService:Create(
        root,
        TweenInfo.new(travelTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
        {CFrame = targetCFrame}
    )

    tween:Play()
    local state = tween.Completed:Wait()
    return state == Enum.PlaybackState.Completed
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

    local _, root = GetCharacterParts()
    if not root or not part or not part.Parent then
        return false
    end

    -- Desloca suavemente até perto do metal antes de interagir.
    local reached = TweenCharacterTo(part.CFrame + Vector3.new(0, 2.5, 0))
    if not reached then return false end
    task.wait(0.25)

    if not prompt.Parent or not prompt.Enabled then
        return false
    end

    pcall(function()
        prompt.HoldDuration = 3
    end)

    local began = pcall(function()
        prompt:InputHoldBegin()
    end)

    if not began then
        warn("[Steel Fighters] Não foi possível iniciar o ProximityPrompt.")
        return false
    end

    -- A interação permanece pressionada por 3 segundos (tecla E do prompt).
    local elapsed = 0
    while elapsed < 3 do
        if not autoFarmScrap or not prompt.Parent or not prompt.Enabled then
            break
        end
        task.wait(0.1)
        elapsed = elapsed + 0.1
    end

    pcall(function()
        prompt:InputHoldEnd()
    end)

    return elapsed >= 3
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
        Text = "Mover até o Junkyard (suave)",
        Tag = "TWEEN",
        AccentColor = Hub.Colors.Orange,
        Callback = function()
            TeleportToPartName("Junkyard")
        end
    })

    Hub.CreateButton({
        Text = "Mover até a Arena / Boss (suave)",
        Tag = "TWEEN",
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
