--========================================================
-- FENIX HUB | STEEL FIGHTERS V3.0
-- Auto Scrap com ProximityPrompt e movimento Tween
--========================================================

local SteelFighters = {
    Name = "Steel Fighters",
    PlaceId = 74122653145285
}

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local LocalPlayer = Players.LocalPlayer

local autoScrapEnabled = false
local arenaMoveEnabled = false
local savedBaseCFrame = nil
local activeTween = nil
local movementToken = 0

local function GetCharacter()
    local character = LocalPlayer.Character
    if not character then return nil, nil, nil end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    return character, humanoid, root
end

-- Salva a posição inicial assim que o módulo é executado.
local function SaveInitialBase()
    local _, _, root = GetCharacter()
    if root then
        savedBaseCFrame = root.CFrame
        print("[Steel Fighters] Posição inicial salva:", savedBaseCFrame.Position)
        return true
    end
    return false
end

local function SetWalkSpeed(value)
    local _, humanoid = GetCharacter()
    if not humanoid then
        warn("[Steel Fighters] Humanoid não encontrado.")
        return false
    end
    humanoid.WalkSpeed = value
    return true
end

local function GetWorldPosition(prompt)
    if not prompt then return nil end
    local parent = prompt.Parent
    if not parent then return nil end
    if parent:IsA("Attachment") then
        return parent.WorldPosition
    elseif parent:IsA("BasePart") then
        return parent.Position
    elseif parent:IsA("Model") then
        local part = parent.PrimaryPart or parent:FindFirstChildWhichIsA("BasePart", true)
        return part and part.Position or nil
    end
    local attachment = parent:FindFirstAncestorWhichIsA("Attachment")
    if attachment then return attachment.WorldPosition end
    local part = parent:FindFirstAncestorWhichIsA("BasePart")
    if part then return part.Position end
    local model = parent:FindFirstAncestorOfClass("Model")
    if model then
        local modelPart = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
        return modelPart and modelPart.Position or nil
    end
    return nil
end

local function GetJunkyard()
    local client = workspace:FindFirstChild("Client")
    return client and client:FindFirstChild("Junkyard") or nil
end

local function GetMetalPrompts()
    local folder = GetJunkyard()
    if not folder then return {} end

    local results = {}
    for _, object in ipairs(folder:GetDescendants()) do
        if object:IsA("ProximityPrompt") and object.Enabled then
            local position = GetWorldPosition(object)
            if position then
                table.insert(results, {
                    Prompt = object,
                    Position = position
                })
            end
        end
    end

    table.sort(results, function(a, b)
        local _, _, root = GetCharacter()
        if not root then return false end
        return (a.Position - root.Position).Magnitude < (b.Position - root.Position).Magnitude
    end)
    return results
end

local function StopMovement()
    movementToken = movementToken + 1
    if activeTween then
        pcall(function() activeTween:Cancel() end)
        activeTween = nil
    end
end

local function TweenTo(targetCFrame, speed)
    local _, humanoid, root = GetCharacter()
    if not humanoid or not root then
        warn("[Steel Fighters] Personagem não está pronto.")
        return false
    end

    StopMovement()
    local token = movementToken
    local distance = (root.Position - targetCFrame.Position).Magnitude
    if distance <= 2 then return true end

    local duration = math.clamp(distance / (speed or 35), 0.8, 12)
    local tween = TweenService:Create(
        root,
        TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
        {CFrame = targetCFrame}
    )
    activeTween = tween
    tween:Play()

    local finished = false
    local state
    local connection
    connection = tween.Completed:Connect(function(playbackState)
        state = playbackState
        finished = true
        if connection then connection:Disconnect() end
    end)

    local timeout = os.clock() + duration + 2
    while not finished and os.clock() < timeout and token == movementToken do
        if not root.Parent or not humanoid.Parent then break end
        task.wait(0.05)
    end

    if connection then connection:Disconnect() end
    if activeTween == tween then activeTween = nil end

    if token ~= movementToken then return false end
    if state ~= Enum.PlaybackState.Completed then
        warn("[Steel Fighters] Tween interrompido ou bloqueado pelo jogo.")
        return false
    end
    return (root.Position - targetCFrame.Position).Magnitude < 8
end

-- Encontra uma peça física dentro de uma Arena (Part, Model ou Folder).
local function GetArenaPart(arena)
    if not arena then return nil end
    if arena:IsA("BasePart") then return arena end
    if arena:IsA("Model") and arena.PrimaryPart then
        return arena.PrimaryPart
    end
    return arena:FindFirstChildWhichIsA("BasePart", true)
end

-- Procura Workspace.Client.Plots.1.Arena até Plots.12.Arena
-- e escolhe a arena mais próxima do jogador.
local function MoveToNearestPlotArena()
    local client = workspace:FindFirstChild("Client")
    local plots = client and client:FindFirstChild("Plots")
    if not plots then
        warn("[Steel Fighters] Workspace.Client.Plots não foi encontrado.")
        return false
    end

    local _, _, root = GetCharacter()
    if not root then return false end

    local nearestPart, nearestDistance, nearestPlot
    for plotNumber = 1, 12 do
        local plot = plots:FindFirstChild(tostring(plotNumber))
        local arena = plot and plot:FindFirstChild("Arena")
        local arenaPart = GetArenaPart(arena)

        if arenaPart then
            local distance = (arenaPart.Position - root.Position).Magnitude
            if not nearestDistance or distance < nearestDistance then
                nearestPart = arenaPart
                nearestDistance = distance
                nearestPlot = plotNumber
            end
        end
    end

    if not nearestPart then
        warn("[Steel Fighters] Nenhuma Arena válida encontrada nos 12 plots.")
        return false
    end

    print("[Steel Fighters] Indo para Arena do Plot " .. tostring(nearestPlot))
    return TweenTo(nearestPart.CFrame + Vector3.new(0, 4, 0))
end

local function SetArenaMovement(enabled, Hub)
    arenaMoveEnabled = enabled == true
    if not arenaMoveEnabled then
        StopMovement()
        if Hub then Hub.Notify("Movimento para a arena interrompido.") end
        return
    end

    task.spawn(function()
        if not arenaMoveEnabled then return end
        local reached = MoveToNearestPlotArena()
        if not reached and arenaMoveEnabled and Hub then
            Hub.Notify("Não foi possível alcançar a arena mais próxima.", true)
        end
        arenaMoveEnabled = false
    end)
end

local function ReturnToBase()
    if not savedBaseCFrame then return false end
    return TweenTo(savedBaseCFrame)
end

local function HoldPrompt(prompt)
    if not prompt or not prompt.Parent or not prompt.Enabled then return false end

    local _, _, root = GetCharacter()
    local promptPosition = GetWorldPosition(prompt)
    if not root or not promptPosition then return false end

    local maxDistance = math.max(prompt.MaxActivationDistance, 4)
    local offset = root.Position - promptPosition
    if offset.Magnitude < 0.1 then offset = Vector3.new(0, 0, 1) end
    offset = offset.Unit

    local standDistance = math.clamp(maxDistance - 1, 2, 6)
    local standPosition = promptPosition + offset * standDistance
    local destination = CFrame.lookAt(
        standPosition,
        Vector3.new(promptPosition.X, standPosition.Y, promptPosition.Z)
    )

    local moved = TweenTo(destination)
    if not moved then return false end
    task.wait(0.25)

    if not autoScrapEnabled or not prompt.Parent or not prompt.Enabled then
        return false
    end

    -- Configura 1 segundo no prompt local para a interação solicitada.
    pcall(function()
        prompt.HoldDuration = 1
    end)

    local started, startError = pcall(function()
        prompt:InputHoldBegin()
    end)
    if not started then
        warn("[Steel Fighters] Não consegui iniciar o ProximityPrompt:", startError)
        return false
    end

    local elapsed = 0
    while elapsed < 1 do
        if not autoScrapEnabled or not prompt.Parent or not prompt.Enabled then
            break
        end
        task.wait(0.05)
        elapsed = elapsed + 0.05
    end

    pcall(function()
        prompt:InputHoldEnd()
    end)

    return elapsed >= 1
end

local function SetAutoScrap(enabled)
    autoScrapEnabled = enabled == true
    if not autoScrapEnabled then
        StopMovement()
        print("[Steel Fighters] Auto Scrap desligado.")
        return
    end

    local _, _, root = GetCharacter()
    if not root then
        autoScrapEnabled = false
        error("Não foi possível salvar a base: personagem não encontrado.")
    end

    savedBaseCFrame = root.CFrame
    print("[Steel Fighters] Base salva:", savedBaseCFrame.Position)

    task.spawn(function()
        while autoScrapEnabled do
            local junkyard = GetJunkyard()
            if not junkyard then
                warn("[Steel Fighters] Pasta Workspace.Client.Junkyard não encontrada.")
                task.wait(2)
            else
                local targets = GetMetalPrompts()
                if #targets == 0 then
                    task.wait(1.25)
                else
                    local target = targets[1]
                    local collected = HoldPrompt(target.Prompt)

                    if autoScrapEnabled then
                        ReturnToBase()
                    end

                    if collected then
                        print("[Steel Fighters] Tempo de interação de 1 segundo concluído.")
                    end
                    task.wait(0.5)
                end
            end
        end
    end)
end

function SteelFighters.Init(Hub)
    assert(type(Hub) == "table", "Hub inválido.")
    assert(type(Hub.CreateButton) == "function", "Hub.CreateButton não encontrado.")
    assert(type(Hub.CreateToggle) == "function", "Hub.CreateToggle não encontrado.")
    assert(type(Hub.ClearPage) == "function", "Hub.ClearPage não encontrado.")

    SaveInitialBase()
    LocalPlayer.CharacterAdded:Connect(function()
        task.wait(0.5)
        if not savedBaseCFrame then SaveInitialBase() end
    end)

    Hub.ShowPage("Jogo atual")
    Hub.ClearPage("Jogo atual")
    Hub.SetTitle("JOGO ATUAL")

    Hub.CreateButton({
        Page = "Jogo atual",
        Text = "Ir para o Junkyard",
        Description = "Movimento suave até o ponto Junkyard.",
        ButtonText = "IR",
        Callback = function()
            if not MoveToNamedPart("Junkyard") then
                Hub.Notify("Não foi possível alcançar Junkyard.", true)
            end
        end
    })

    Hub.CreateToggle({
        Page = "Jogo atual",
        Text = "Mover para a arena mais próxima",
        Description = "Compara o CFrame do jogador com as 12 arenas e usa Tween.",
        DisabledDescription = "Desligado • nenhum movimento para a arena.",
        EnabledDescription = "Ativo • indo até a arena mais próxima.",
        AccentColor = Hub.Colors.Orange,
        Callback = function(enabled)
            SetArenaMovement(enabled, Hub)
        end
    })

    Hub.CreateToggle({
        Page = "Jogo atual",
        Text = "Auto Scrap",
        Description = "Coleta ferro com ProximityPrompt.",
        DisabledDescription = "Desligado • a base será salva ao ativar.",
        EnabledDescription = "Ativo • ferro → segurar E por 1s → base.",
        AccentColor = Hub.Colors.Orange,
        Callback = function(enabled)
            SetAutoScrap(enabled)
        end
    })

    Hub.CreateButton({
        Page = "Jogo atual",
        Text = "Salvar base novamente",
        Description = "Atualiza o ponto para onde o Auto Scrap retorna.",
        ButtonText = "SALVAR",
        Callback = function()
            local _, _, root = GetCharacter()
            if not root then error("Personagem não encontrado.") end
            savedBaseCFrame = root.CFrame
            Hub.Notify("Nova base salva.")
        end
    })

    Hub.CreateButton({
        Page = "Jogo atual",
        Text = "Velocidade normal",
        Description = "Restaura WalkSpeed para 16.",
        ButtonText = "RESETAR",
        Callback = function()
            if not SetWalkSpeed(16) then error("Humanoid não encontrado.") end
        end
    })

    Hub.CreateButton({
        Page = "Jogo atual",
        Text = "Velocidade rápida",
        Description = "Define WalkSpeed para 32.",
        ButtonText = "ATIVAR",
        Callback = function()
            if not SetWalkSpeed(32) then error("Humanoid não encontrado.") end
        end
    })
end

return SteelFighters
