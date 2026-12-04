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
local arenaRequestId = 0
local arenaInfo = nil
local currentPlotNumber = nil
local scrapTweenSpeed = 35
local interactionDuration = 1
local activeLoopToken = 0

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
    local originalCollision = {}
    for _, part in ipairs((LocalPlayer.Character):GetDescendants()) do
        if part:IsA("BasePart") then
            originalCollision[part] = part.CanCollide
            part.CanCollide = false
        end
    end
    local function RestoreCollision()
        for part, value in pairs(originalCollision) do
            if part and part.Parent then part.CanCollide = value end
        end
    end
    local distance = (root.Position - targetCFrame.Position).Magnitude
    if distance <= 2 then RestoreCollision(); return true end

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

    RestoreCollision()
    if token ~= movementToken then return false end
    if state ~= Enum.PlaybackState.Completed then
        warn("[Steel Fighters] Tween interrompido ou bloqueado pelo jogo.")
        return false
    end
    return (root.Position - targetCFrame.Position).Magnitude < 8
end

-- Calcula limites físicos em coordenadas do mundo para qualquer Plot/Arena.
-- Usa os 8 cantos de cada peça, respeitando rotação e tamanho.
local function GetWorldBounds(container)
    if not container then return nil end
    local minV, maxV

    local function includePart(part)
        local half = part.Size * 0.5
        for x = -1, 1, 2 do
            for y = -1, 1, 2 do
                for z = -1, 1, 2 do
                    local corner = part.CFrame:PointToWorldSpace(Vector3.new(half.X*x, half.Y*y, half.Z*z))
                    minV = minV and Vector3.new(
                        math.min(minV.X, corner.X),
                        math.min(minV.Y, corner.Y),
                        math.min(minV.Z, corner.Z)
                    ) or corner
                    maxV = maxV and Vector3.new(
                        math.max(maxV.X, corner.X),
                        math.max(maxV.Y, corner.Y),
                        math.max(maxV.Z, corner.Z)
                    ) or corner
                end
            end
        end
    end

    if container:IsA("BasePart") then
        includePart(container)
    else
        for _, item in ipairs(container:GetDescendants()) do
            if item:IsA("BasePart") then includePart(item) end
        end
    end

    if not minV or not maxV then return nil end
    return minV, maxV
end

local function GetArenaTarget(arena)
    local minV, maxV = GetWorldBounds(arena)
    if not minV or not maxV then return nil end

    local center = (minV + maxV) * 0.5
    local destination = Vector3.new(center.X, maxV.Y + 4, center.Z)
    return CFrame.lookAt(destination, center), center
end

local function DistanceToWorldBounds(position, minV, maxV)
    local closest = Vector3.new(
        math.clamp(position.X, minV.X, maxV.X),
        math.clamp(position.Y, minV.Y, maxV.Y),
        math.clamp(position.Z, minV.Z, maxV.Z)
    )
    return (position - closest).Magnitude
end

-- Tenta identificar o dono do Plot antes de usar distância geométrica.
-- Suporta atributos e ValueObjects comuns usados para armazenar o proprietário.
local function IsLocalPlayersPlot(plot)
    local playerName = string.lower(LocalPlayer.Name)
    local displayName = string.lower(LocalPlayer.DisplayName)
    local userId = tostring(LocalPlayer.UserId)
    local ownerKeys = {
        owner = true, ownername = true, ownerid = true, owneruserid = true,
        plotowner = true, plotownerid = true, claimedby = true, playername = true,
        userid = true, claimeduser = true
    }

    local function matches(value)
        if value == nil then return false end
        local text = string.lower(tostring(value))
        return text == playerName or text == displayName or text == userId
    end

    local function inspect(instance)
        for key, value in pairs(instance:GetAttributes()) do
            if ownerKeys[string.lower(key)] and matches(value) then return true end
        end
        if instance:IsA("ValueBase") then
            local key = string.lower(instance.Name)
            if ownerKeys[key] and matches(instance.Value) then return true end
        end
        return false
    end

    if inspect(plot) then return true end
    for _, item in ipairs(plot:GetDescendants()) do
        if inspect(item) then return true end
    end
    return false
end

-- Compara a posição do jogador com os limites da própria Arena de cada Plot.
-- Se encontrar o dono, essa identificação tem prioridade sobre a distância.
local function FindNearestPlotArena()
    local client = workspace:FindFirstChild("Client")
    local plots = client and client:FindFirstChild("Plots")
    if not plots then
        warn("[Steel Fighters] Workspace.Client.Plots não foi encontrado.")
        return nil
    end

    local _, _, root = GetCharacter()
    if not root then return nil end

    local best
    local ownedPlot
    for plotNumber = 1, 12 do
        local candidatePlot = plots:FindFirstChild(tostring(plotNumber))
        if candidatePlot and IsLocalPlayersPlot(candidatePlot) then
            ownedPlot = candidatePlot
            break
        end
    end

    if ownedPlot then
        local plotNumber = tonumber(ownedPlot.Name)
        local arena = ownedPlot:FindFirstChild("Arena")
        local targetCFrame, center, minV, maxV
        if arena then
            targetCFrame, center = GetArenaTarget(arena)
            minV, maxV = GetWorldBounds(arena)
        end
        if targetCFrame and minV and maxV then
            return {
                Plot = plotNumber,
                CFrame = targetCFrame,
                Center = center,
                Distance = DistanceToWorldBounds(root.Position, minV, maxV),
                Match = "proprietário identificado"
            }
        end
    end

    for plotNumber = 1, 12 do
        local plot = plots:FindFirstChild(tostring(plotNumber))
        local arena = plot and plot:FindFirstChild("Arena")
        if plot and arena then
            -- A distância deve ser calculada pela própria Arena, não pelo
            -- bounding box do Plot inteiro (que pode incluir áreas vizinhas).
            local minV, maxV = GetWorldBounds(arena)
            local targetCFrame, center = GetArenaTarget(arena)
            if minV and maxV and targetCFrame then
                local distance = DistanceToWorldBounds(root.Position, minV, maxV)
                if not best or distance < best.Distance then
                    best = {
                        Plot = plotNumber,
                        CFrame = targetCFrame,
                        Center = center,
                        Distance = distance,
                        Match = "arena geometricamente mais próxima"
                    }
                end
            end
        end
    end
    return best
end

local function MoveToNearestPlotArena()
    local target = FindNearestPlotArena()
    if not target then
        if arenaInfo then arenaInfo:Set("PLOT ATUAL", "Não foi possível localizar uma Arena válida.") end
        warn("[Steel Fighters] Nenhuma Arena válida encontrada nos 12 plots.")
        return false
    end

    currentPlotNumber = target.Plot
    if arenaInfo then
        arenaInfo:Set("PLOT ATUAL: " .. tostring(target.Plot), string.format(
            "%s • %.1f studs • destino: Arena do Plot %d.",
            target.Match or "Plot próximo", target.Distance, target.Plot
        ))
    end
    print("[Steel Fighters] Plot mais próximo:", target.Plot, "Distância:", target.Distance)
    local reached = TweenTo(target.CFrame, 35)

    if arenaInfo then
        if reached then
            arenaInfo:Set("PLOT ATUAL: " .. tostring(target.Plot), "Chegou à Arena do Plot " .. tostring(target.Plot) .. ".")
        else
            arenaInfo:Set("PLOT ATUAL: " .. tostring(target.Plot), "Movimento interrompido ou bloqueado.")
        end
    end
    return reached
end

local function SetArenaMovement(enabled, Hub)
    arenaRequestId = arenaRequestId + 1
    local requestId = arenaRequestId
    arenaMoveEnabled = enabled == true

    if not arenaMoveEnabled then
        StopMovement()
        if arenaInfo then
            local label = currentPlotNumber and ("Último plot selecionado: " .. currentPlotNumber) or "Nenhum plot selecionado."
            arenaInfo:Set("PLOT ATUAL", label .. " Tween parado; posição mantida.")
        end
        if Hub then Hub.Notify("Tween interrompido. Você permaneceu onde estava.") end
        return
    end

    task.spawn(function()
        local reached = MoveToNearestPlotArena()
        if requestId ~= arenaRequestId then return end
        if not reached and arenaMoveEnabled and Hub then
            Hub.Notify("Não foi possível alcançar a arena mais próxima.", true)
        end
        arenaMoveEnabled = false
    end)
end

local function ReturnToBase()
    if not savedBaseCFrame then return false end
    return TweenTo(savedBaseCFrame, scrapTweenSpeed)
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

    local moved = TweenTo(destination, scrapTweenSpeed)
    if not moved then return false end
    task.wait(0.25)

    if not autoScrapEnabled or not prompt.Parent or not prompt.Enabled then
        return false
    end

    -- Mantém a duração de interação configurada pelo usuário.
    pcall(function()
        prompt.HoldDuration = interactionDuration
    end)

    local started, startError = pcall(function()
        prompt:InputHoldBegin()
    end)
    if not started then
        warn("[Steel Fighters] Não consegui iniciar o ProximityPrompt:", startError)
        return false
    end

    local elapsed = 0
    while elapsed < interactionDuration do
        if not autoScrapEnabled or not prompt.Parent or not prompt.Enabled then
            break
        end
        task.wait(0.05)
        elapsed = elapsed + 0.05
    end

    pcall(function()
        prompt:InputHoldEnd()
    end)

    return elapsed >= interactionDuration
end

local function SetAutoScrap(enabled)
    autoScrapEnabled = enabled == true
    activeLoopToken = activeLoopToken + 1
    local loopToken = activeLoopToken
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
        while autoScrapEnabled and loopToken == activeLoopToken do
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

function SteelFighters.Stop()
    autoScrapEnabled = false
    arenaMoveEnabled = false
    activeLoopToken = activeLoopToken + 1
    arenaRequestId = arenaRequestId + 1
    StopMovement()
end

function SteelFighters.Init(Hub)
    assert(type(Hub) == "table", "Hub inválido.")
    _G.__FENIX_STATE = _G.__FENIX_STATE or {Connections = {}}
    _G.__FENIX_STATE.Stop = SteelFighters.Stop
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
            local folder = GetJunkyard()
            local part = folder and folder:FindFirstChildWhichIsA("BasePart", true)
            if not part then
                Hub.Notify("Nenhuma peça física encontrada no Junkyard.", true)
                return
            end
            if not TweenTo(part.CFrame + Vector3.new(0, 4, 0), 35) then
                Hub.Notify("Não foi possível alcançar Junkyard.", true)
            end
        end
    })

    if type(Hub.CreateInfo) == "function" then
        arenaInfo = Hub.CreateInfo({
            Page = "Jogo atual",
            Title = "PLOT ATUAL",
            Description = "Aguardando seleção da arena mais próxima.",
            AccentColor = Hub.Colors.Orange
        })
    end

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

    Hub.CreateSlider({
        Page = "Jogo atual",
        Text = "Velocidade do Auto Scrap",
        Min = 10,
        Max = 100,
        Default = scrapTweenSpeed,
        Suffix = " studs/s",
        Callback = function(value)
            scrapTweenSpeed = value
            Hub.Notify("Velocidade de coleta ajustada: " .. tostring(value))
        end
    })

    Hub.CreateSlider({
        Page = "Jogo atual",
        Text = "Tempo de interação",
        Min = 0.5,
        Max = 5,
        Default = interactionDuration,
        Suffix = " s",
        Callback = function(value)
            interactionDuration = value
            Hub.Notify("Interação ajustada: " .. tostring(value) .. "s")
        end
    })

    Hub.CreateButton({
        Page = "Jogo atual",
        Text = "Parar movimento",
        Description = "Cancela imediatamente o Tween ativo.",
        ButtonText = "PARAR",
        Callback = function()
            autoScrapEnabled = false
            activeLoopToken = activeLoopToken + 1
            arenaMoveEnabled = false
            arenaRequestId = arenaRequestId + 1
            StopMovement()
            Hub.Notify("Movimento interrompido.")
        end
    })

    Hub.CreateButton({
        Page = "Jogo atual",
        Text = "Retornar à base",
        Description = "Cancela o movimento atual e retorna à base salva.",
        ButtonText = "VOLTAR",
        Callback = function()
            autoScrapEnabled = false
            activeLoopToken = activeLoopToken + 1
            StopMovement()
            if not ReturnToBase() then error("Base não salva ou retorno interrompido.") end
        end
    })

    Hub.CreateToggle({
        Page = "Jogo atual",
        Text = "Auto Scrap",
        Description = "Coleta ferro com ProximityPrompt.",
        DisabledDescription = "Desligado • a base será salva ao ativar.",
        EnabledDescription = "Ativo • coleta → interação → retorno à base.",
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
