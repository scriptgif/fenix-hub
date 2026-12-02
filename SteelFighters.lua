local SteelFighters = {
	Name = "Steel Fighters",
	PlaceId = 74122653145285,
}

local function GetHumanoidRootPart()
	local player = game:GetService("Players").LocalPlayer
	local character = player and player.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

local function SetWalkSpeed(speed)
	local player = game:GetService("Players").LocalPlayer
	local character = player and player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = speed
	end
end

local function TeleportToPartName(targetName)
	local hrp = GetHumanoidRootPart()
	if not hrp then
		warn("Personagem não encontrado para teleporte.")
		return
	end

	local target = workspace:FindFirstChild(targetName, true)
	if target then
		if target:IsA("BasePart") then
			hrp.CFrame = target.CFrame + Vector3.new(0, 4, 0)
			return
		elseif target:IsA("Model") and target.PrimaryPart then
			hrp.CFrame = target.PrimaryPart.CFrame + Vector3.new(0, 4, 0)
			return
		end
	end

	warn("Destino não encontrado no workspace:", targetName)
end

function SteelFighters.Init(Hub)
	local Page = Hub.Page
	local C = Hub.Colors
	local CreateButton = Hub.CreateButton

	local autoFarmScrap = false

	Hub.CreateButton({
		Parent = Page,
		Text = "Velocidade Rápida (32)",
		Tag = "SPEED",
		AccentColor = C.Orange,
		Callback = function()
			SetWalkSpeed(32)
			print("[Steel Fighters] WalkSpeed definido para 32")
		end,
	})

	Hub.CreateButton({
		Parent = Page,
		Text = "Velocidade Normal (16)",
		Tag = "RESET",
		AccentColor = C.Red,
		Callback = function()
			SetWalkSpeed(16)
			print("[Steel Fighters] WalkSpeed resetado para 16")
		end,
	})

	Hub.CreateButton({
		Parent = Page,
		Text = "Ir para o Junkyard",
		Tag = "TP",
		AccentColor = C.Orange,
		Callback = function()
			-- Troque "Junkyard" pelo nome exato da parte/pasta do Junkyard no workspace
			TeleportToPartName("Junkyard")
		end,
	})

	Hub.CreateButton({
		Parent = Page,
		Text = "Ir para a Arena / Boss",
		Tag = "ARENA",
		AccentColor = C.Red,
		Callback = function()
			-- Troque "ArenaSpawn" pelo nome exato do spawn da Arena/Boss no workspace
			TeleportToPartName("ArenaSpawn")
		end,
	})

	Hub.CreateButton({
		Parent = Page,
		Text = "Auto Coletar Scrap (Toggle)",
		Tag = "SCRAP",
		AccentColor = C.Orange,
		Callback = function()
			autoFarmScrap = not autoFarmScrap
			print("[Steel Fighters] Auto Scrap:", autoFarmScrap and "ATIVADO" or "DESATIVADO")

			if autoFarmScrap then
				task.spawn(function()
					while autoFarmScrap do
						local hrp = GetHumanoidRootPart()
						if hrp then
							-- Exemplo: puxa/aproxima de partes com "Scrap" no nome dentro do workspace
							for _, obj in ipairs(workspace:GetDescendants()) do
								if not autoFarmScrap then break end
								if obj:IsA("BasePart") and string.find(string.lower(obj.Name), "scrap") then
									hrp.CFrame = obj.CFrame + Vector3.new(0, 2, 0)
									task.wait(0.25)
								end
							end
						end
						task.wait(0.5)
					end
				end)
			end
		end,
	})
end

return SteelFighters
