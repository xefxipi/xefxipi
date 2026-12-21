-- LocalScript (StarterPlayerScripts). Interface verticale 9:16 "La Douane" :
-- bandeau EN DIRECT, carte LAISSEZ-PASSER, tampon animé, compteurs, barre de
-- likes, bandeau chat, top donateurs, toasts, boutons ACCEPTER / REFUSER.
-- Tout est construit par code et dimensionné en proportions (Scale) pour
-- rester lisible en 1080x1920 comme dans la fenêtre Studio.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local NOM_VILLE = "DAKAR" -- même nom que dans Setup.server.lua

local UI = ReplicatedStorage:WaitForChild("LiveUI")
local Decide = ReplicatedStorage:WaitForChild("Decide")

local joueur = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "DouaneUI"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.Parent = joueur:WaitForChild("PlayerGui")

local ROUGE = Color3.fromRGB(200, 30, 40)
local VERT = Color3.fromRGB(30, 170, 70)
local JAUNE = Color3.fromRGB(255, 200, 30)
local FOND = Color3.fromRGB(18, 18, 28)
local BLANC = Color3.fromRGB(255, 255, 255)

local function cadre(parent, position, taille, couleur, transparence)
	local f = Instance.new("Frame")
	f.Position = position
	f.Size = taille
	f.BackgroundColor3 = couleur
	f.BackgroundTransparency = transparence or 0
	f.BorderSizePixel = 0
	f.Parent = parent
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0.04, 0)
	coin.Parent = f
	return f
end

local function texte(parent, position, taille, contenu, couleur, police, alignement)
	local t = Instance.new("TextLabel")
	t.Position = position
	t.Size = taille
	t.BackgroundTransparency = 1
	t.TextColor3 = couleur or BLANC
	t.Font = police or Enum.Font.GothamBold
	t.TextScaled = true
	t.Text = contenu
	t.TextXAlignment = alignement or Enum.TextXAlignment.Center
	t.Parent = parent
	return t
end

----------------------------------------------------------------------
-- Bandeau supérieur : EN DIRECT + compteurs + barre de likes
----------------------------------------------------------------------
local bandeauHaut = cadre(gui, UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.055), ROUGE)
texte(bandeauHaut, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), "🔴 EN DIRECT · LA DOUANE DE " .. NOM_VILLE, BLANC, Enum.Font.GothamBlack)

local compteurs = cadre(gui, UDim2.fromScale(0.02, 0.062), UDim2.fromScale(0.96, 0.045), FOND, 0.25)
local labelHabitants = texte(compteurs, UDim2.fromScale(0.02, 0), UDim2.fromScale(0.46, 1), "0 HABITANTS", VERT, Enum.Font.GothamBlack, Enum.TextXAlignment.Left)
local labelRefuses = texte(compteurs, UDim2.fromScale(0.52, 0), UDim2.fromScale(0.46, 1), "0 REFUSÉS", ROUGE, Enum.Font.GothamBlack, Enum.TextXAlignment.Right)

local barreLikesFond = cadre(gui, UDim2.fromScale(0.02, 0.114), UDim2.fromScale(0.96, 0.032), FOND, 0.25)
local barreLikes = cadre(barreLikesFond, UDim2.fromScale(0, 0), UDim2.fromScale(0, 1), Color3.fromRGB(255, 80, 140))
local labelLikes = texte(barreLikesFond, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), "❤️ 0 / 335 000", BLANC, Enum.Font.GothamBlack)
labelLikes.ZIndex = 2

local labelFile = texte(gui, UDim2.fromScale(0.02, 0.15), UDim2.fromScale(0.96, 0.03), "", JAUNE, Enum.Font.GothamBold)

----------------------------------------------------------------------
-- Carte LAISSEZ-PASSER (cachée tant qu'aucun visiteur ne se présente)
----------------------------------------------------------------------
local carte = cadre(gui, UDim2.fromScale(0.06, 0.56), UDim2.fromScale(0.88, 0.21), Color3.fromRGB(250, 246, 232))
carte.Visible = false
local titreCarte = cadre(carte, UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.2), Color3.fromRGB(20, 90, 180))
texte(titreCarte, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), "🛂 LAISSEZ-PASSER", BLANC, Enum.Font.GothamBlack)

-- Avatar : Roblox ne peut pas afficher une image externe par URL, donc carré
-- coloré avec l'initiale du pseudo (repli prévu par le brief).
local avatar = cadre(carte, UDim2.fromScale(0.04, 0.27), UDim2.fromScale(0.2, 0.42), Color3.fromRGB(150, 150, 160))
local initiale = texte(avatar, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), "?", BLANC, Enum.Font.GothamBlack)

local labelPseudo = texte(carte, UDim2.fromScale(0.28, 0.25), UDim2.fromScale(0.68, 0.2), "@pseudo", FOND, Enum.Font.GothamBlack, Enum.TextXAlignment.Left)
local labelRaison = texte(carte, UDim2.fromScale(0.28, 0.46), UDim2.fromScale(0.68, 0.3), "Raison de la visite : …", FOND, Enum.Font.Gotham, Enum.TextXAlignment.Left)
labelRaison.TextWrapped = true
labelRaison.TextYAlignment = Enum.TextYAlignment.Top
local labelMetier = texte(carte, UDim2.fromScale(0.04, 0.78), UDim2.fromScale(0.92, 0.18), "Métier demandé : …", Color3.fromRGB(90, 90, 110), Enum.Font.GothamBold, Enum.TextXAlignment.Left)

-- Tampon ACCEPTÉ / REFUSÉ, animé par TweenService
local tampon = texte(carte, UDim2.fromScale(0.2, 0.3), UDim2.fromScale(0.6, 0.4), "", VERT, Enum.Font.GothamBlack)
tampon.Rotation = -14
tampon.Visible = false
local contourTampon = Instance.new("UIStroke")
contourTampon.Thickness = 4
contourTampon.Parent = tampon

local function montrerTampon(accepte)
	tampon.Text = accepte and "ACCEPTÉ" or "REFUSÉ"
	tampon.TextColor3 = accepte and VERT or ROUGE
	contourTampon.Color = accepte and VERT or ROUGE
	tampon.Size = UDim2.fromScale(0.95, 0.65)
	tampon.Position = UDim2.fromScale(0.025, 0.18)
	tampon.Visible = true
	local tween = TweenService:Create(tampon, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.fromScale(0.6, 0.4),
		Position = UDim2.fromScale(0.2, 0.3),
	})
	tween:Play()
	task.delay(2.2, function()
		tampon.Visible = false
		carte.Visible = false
	end)
end

----------------------------------------------------------------------
-- Top donateurs, bandeau chat, toasts, boutons de décision
----------------------------------------------------------------------
local classement = cadre(gui, UDim2.fromScale(0.55, 0.19), UDim2.fromScale(0.43, 0.14), FOND, 0.3)
texte(classement, UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.25), "🏆 Top donateurs", JAUNE, Enum.Font.GothamBlack)
local lignesClassement = {}
for i = 1, 3 do
	lignesClassement[i] = texte(
		classement,
		UDim2.fromScale(0.05, 0.25 + (i - 1) * 0.25),
		UDim2.fromScale(0.9, 0.25),
		"—",
		BLANC,
		Enum.Font.GothamBold,
		Enum.TextXAlignment.Left
	)
end

local bandeauBas = cadre(gui, UDim2.fromScale(0, 0.945), UDim2.fromScale(1, 0.055), JAUNE)
texte(bandeauBas, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), "💬 ÉCRIS TA RAISON DANS LE CHAT", FOND, Enum.Font.GothamBlack)

local zoneToasts = Instance.new("Frame")
zoneToasts.Position = UDim2.fromScale(0.04, 0.36)
zoneToasts.Size = UDim2.fromScale(0.92, 0.18)
zoneToasts.BackgroundTransparency = 1
zoneToasts.Parent = gui
local dispositionToasts = Instance.new("UIListLayout")
dispositionToasts.VerticalAlignment = Enum.VerticalAlignment.Bottom
dispositionToasts.Padding = UDim.new(0.04, 0)
dispositionToasts.Parent = zoneToasts

local function toast(message)
	local t = texte(zoneToasts, UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.3), "✨ " .. message, BLANC, Enum.Font.GothamBold, Enum.TextXAlignment.Left)
	t.BackgroundColor3 = FOND
	t.BackgroundTransparency = 0.35
	task.delay(4, function()
		t:Destroy()
	end)
end

local function boutonDecision(position, contenu, couleur, accepte)
	local b = Instance.new("TextButton")
	b.Position = position
	b.Size = UDim2.fromScale(0.42, 0.07)
	b.BackgroundColor3 = couleur
	b.TextColor3 = BLANC
	b.Font = Enum.Font.GothamBlack
	b.TextScaled = true
	b.Text = contenu
	b.Parent = gui
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0.12, 0)
	coin.Parent = b
	b.MouseButton1Click:Connect(function()
		Decide:FireServer(accepte)
	end)
	return b
end
boutonDecision(UDim2.fromScale(0.05, 0.855), "✅ ACCEPTER (Y)", VERT, true)
boutonDecision(UDim2.fromScale(0.53, 0.855), "⛔ REFUSER (N)", ROUGE, false)

UserInputService.InputBegan:Connect(function(entree, traiteParJeu)
	if traiteParJeu then return end
	if entree.KeyCode == Enum.KeyCode.Y then
		Decide:FireServer(true)
	elseif entree.KeyCode == Enum.KeyCode.N then
		Decide:FireServer(false)
	end
end)

----------------------------------------------------------------------
-- Réception des messages serveur
----------------------------------------------------------------------
local function formaterNombre(n)
	local s = tostring(math.floor(n))
	local resultat = s:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^%s+", "")
	return resultat
end

UI.OnClientEvent:Connect(function(kind, data)
	if kind == "visitor" and type(data) == "table" then
		labelPseudo.Text = "@" .. tostring(data.user or "?")
		labelRaison.Text = "Raison de la visite : « " .. tostring(data.text or "") .. " »"
		labelMetier.Text = "Métier demandé : " .. tostring(data.job or "Touriste")
		initiale.Text = string.upper(string.sub(tostring(data.user or "?"), 1, 1))
		tampon.Visible = false
		carte.Visible = true
	elseif kind == "stamp" and type(data) == "table" then
		montrerTampon(data.accepted == true)
	elseif kind == "stats" and type(data) == "table" then
		labelHabitants.Text = formaterNombre(data.habitants or 0) .. " HABITANTS"
		labelRefuses.Text = formaterNombre(data.refuses or 0) .. " REFUSÉS"
		local likes = data.likes or 0
		local objectif = data.objectif or 1
		labelLikes.Text = "❤️ " .. formaterNombre(likes) .. " / " .. formaterNombre(objectif)
		local proportion = math.clamp(likes / objectif, 0, 1)
		TweenService:Create(barreLikes, TweenInfo.new(0.6), { Size = UDim2.fromScale(proportion, 1) }):Play()
	elseif kind == "queue" then
		local n = tonumber(data) or 0
		labelFile.Text = n > 0 and ("⏳ " .. n .. " visiteur(s) en file d'attente") or ""
	elseif kind == "gift" and type(data) == "table" then
		toast("🎁 " .. tostring(data.user or "?") .. " a envoyé " .. tostring(data.gift or "un cadeau") .. " x" .. tostring(data.n or 1))
	elseif kind == "leaderboard" and type(data) == "table" then
		for i = 1, 3 do
			local entree = data[i]
			if type(entree) == "table" then
				lignesClassement[i].Text = i .. ". @" .. tostring(entree[1]) .. " — " .. formaterNombre(entree[2] or 0) .. " 💎"
			else
				lignesClassement[i].Text = "—"
			end
		end
	elseif kind == "toast" then
		toast(tostring(data))
	end
end)
