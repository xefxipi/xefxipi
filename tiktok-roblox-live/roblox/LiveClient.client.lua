-- LocalScript (StarterPlayerScripts) : affiche cartes, tampons, compteurs. Adapte à ton UI.
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local UI = RS:WaitForChild("LiveUI")
local Decide = RS:WaitForChild("Decide")

UIS.InputBegan:Connect(function(i, gpe)
	if gpe then return end
	if i.KeyCode == Enum.KeyCode.Y then Decide:FireServer(true) end
	if i.KeyCode == Enum.KeyCode.N then Decide:FireServer(false) end
end)

UI.OnClientEvent:Connect(function(kind, data)
	if kind == "visitor" then
		print("Nouveau visiteur:", data.user, data.text, data.job)
		-- TODO : remplir ta carte "LAISSEZ-PASSER" + faire marcher un PNJ jusqu'à la barrière
		-- Astuce : cloner un modèle R6 et lui mettre un BillboardGui avec le pseudo
	elseif kind == "stamp" then
		print(data.accepted and "ACCEPTÉ" or "REFUSÉ")  -- TODO : tampon animé (TweenService)
	elseif kind == "stats" then
		-- TODO : mettre à jour "habitants", "refusés", barre d'objectif likes
	elseif kind == "gift" then
		print("Cadeau", data.gift, "de", data.user)     -- TODO : spawner le modèle (ex. capybara)
	elseif kind == "leaderboard" then
		-- TODO : "Top donateurs"
	elseif kind == "toast" then
		print(data)
	end
end)
