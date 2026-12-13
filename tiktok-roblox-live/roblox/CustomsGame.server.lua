-- Script (ServerScriptService). Logique "Douane" : file d'attente, accepter/refuser,
-- compteurs, personnage visiteur, barrière, effets de cadeaux, modération.
-- Les objets LiveEvents / LiveUI / Decide et le décor sont créés par Setup.server.lua.
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local Events = ServerStorage:WaitForChild("LiveEvents")
local UI = ReplicatedStorage:WaitForChild("LiveUI")
local Decide = ReplicatedStorage:WaitForChild("Decide")

local MAX_QUEUE = 200
local OBJECTIF_LIKES = 335000
local queue = {}
local stats = { habitants = 0, refuses = 0, likes = 0, objectif = OBJECTIF_LIKES }
local current = nil
local currentNPC = nil
local alreadySeen = {} -- 1 visiteur par pseudo

local JOBS = {
	"Touriste mystère", "Gardien du frigo", "Gourmand officiel", "Chef cuistot",
	"Chasseur de likes", "Livreur de sourires", "Explorateur du dimanche", "Champion de danse",
}

local function pushUI(kind, data)
	UI:FireAllClients(kind, data)
end

----------------------------------------------------------------------
-- Modération : jamais de lien ni d'insulte à l'écran.
-- Le texte passe par le filtre Roblox (obligatoire) ; en cas d'échec,
-- repli sur un nettoyage local (liens retirés, longueur limitée).
----------------------------------------------------------------------
local function nettoyer(texte)
	if type(texte) ~= "string" then return "" end
	texte = texte:gsub("https?://%S+", ""):gsub("www%.%S+", "")
	texte = texte:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
	if #texte > 120 then texte = texte:sub(1, 120) .. "…" end
	return texte
end

local function filtrer(texte)
	texte = nettoyer(texte)
	if texte == "" then return "" end
	local ok, resultat = pcall(function()
		local filtre = TextService:FilterStringAsync(texte, game.CreatorId)
		return filtre:GetNonChatStringForBroadcastAsync()
	end)
	if ok and type(resultat) == "string" and resultat ~= "" then
		return resultat
	end
	return texte
end

----------------------------------------------------------------------
-- Décor (créé par Setup) : barrière et points de passage
----------------------------------------------------------------------
local douane = workspace:WaitForChild("Douane", 30)
local barriere = douane and douane:WaitForChild("Barriere", 10)
local pivotBarriere = barriere and barriere.PrimaryPart
local cframeBarriereFermee = pivotBarriere and pivotBarriere.CFrame

local function bougerBarriere(ouverte)
	if not pivotBarriere then return end
	local cible = cframeBarriereFermee
	if ouverte then
		cible = cframeBarriereFermee * CFrame.Angles(0, 0, math.rad(-78))
	end
	local tween = TweenService:Create(pivotBarriere, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = cible })
	tween:Play()
end

local function point(nom, defaut)
	local p = douane and douane:FindFirstChild(nom)
	return p and p.Position or defaut
end

----------------------------------------------------------------------
-- Personnage visiteur : modèle bloc construit par code (aucun asset requis),
-- pseudo en BillboardGui, marche jusqu'à la barrière puis sort ou repart.
----------------------------------------------------------------------
local COULEURS_PNJ = {
	Color3.fromRGB(255, 170, 60), Color3.fromRGB(80, 180, 255), Color3.fromRGB(120, 220, 120),
	Color3.fromRGB(255, 110, 160), Color3.fromRGB(190, 140, 255), Color3.fromRGB(255, 230, 90),
}

local function creerPNJ(pseudo)
	local modele = Instance.new("Model")
	modele.Name = "Visiteur_" .. pseudo
	local couleur = COULEURS_PNJ[math.random(#COULEURS_PNJ)]

	local function membre(nom, taille, decalage, coul)
		local p = Instance.new("Part")
		p.Name = nom
		p.Size = taille
		p.Color = coul
		p.Anchored = false
		p.CanCollide = false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.CFrame = CFrame.new(decalage)
		p.Parent = modele
		return p
	end

	local racine = membre("HumanoidRootPart", Vector3.new(2, 2, 1), Vector3.new(0, 3, 0), couleur)
	racine.Transparency = 1
	local torse = membre("Torso", Vector3.new(2, 2, 1), Vector3.new(0, 3, 0), couleur)
	local tete = membre("Head", Vector3.new(1.2, 1.2, 1.2), Vector3.new(0, 4.6, 0), Color3.fromRGB(255, 205, 150))
	membre("Left Arm", Vector3.new(1, 2, 1), Vector3.new(-1.5, 3, 0), couleur)
	membre("Right Arm", Vector3.new(1, 2, 1), Vector3.new(1.5, 3, 0), couleur)
	membre("Left Leg", Vector3.new(1, 2, 1), Vector3.new(-0.5, 1, 0), Color3.fromRGB(60, 80, 140))
	membre("Right Leg", Vector3.new(1, 2, 1), Vector3.new(0.5, 1, 0), Color3.fromRGB(60, 80, 140))

	for _, membrePart in ipairs(modele:GetChildren()) do
		if membrePart:IsA("BasePart") and membrePart ~= racine then
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = racine
			weld.Part1 = membrePart
			weld.Parent = membrePart
		end
	end

	-- Visage simple sur la tête
	local visage = Instance.new("Decal")
	visage.Texture = "rbxasset://textures/face.png"
	visage.Face = Enum.NormalId.Front
	visage.Parent = tete

	local humanoide = Instance.new("Humanoid")
	humanoide.WalkSpeed = 10
	humanoide.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoide.Parent = modele
	modele.PrimaryPart = racine

	-- Pseudo au-dessus de la tête
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromScale(6, 1.4)
	billboard.StudsOffset = Vector3.new(0, 2.2, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = tete
	local etiquette = Instance.new("TextLabel")
	etiquette.Size = UDim2.fromScale(1, 1)
	etiquette.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
	etiquette.BackgroundTransparency = 0.25
	etiquette.TextColor3 = Color3.fromRGB(255, 255, 255)
	etiquette.Font = Enum.Font.GothamBold
	etiquette.TextScaled = true
	etiquette.Text = "@" .. pseudo
	etiquette.Parent = billboard
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0.3, 0)
	coin.Parent = etiquette

	local arrivee = point("PointArrivee", Vector3.new(0, 3, 30))
	modele:PivotTo(CFrame.new(arrivee) * CFrame.Angles(0, math.pi, 0))
	modele.Parent = workspace
	return modele, humanoide
end

local function marcherVers(humanoide, destination, delaiMax)
	humanoide:MoveTo(destination)
	local debut = os.clock()
	while os.clock() - debut < (delaiMax or 8) do
		local racine = humanoide.RootPart
		if not racine then return end
		if (racine.Position - destination).Magnitude < 2.5 then return end
		task.wait(0.2)
	end
end

----------------------------------------------------------------------
-- Effets de cadeaux : un modèle visible + texte, puis disparition.
----------------------------------------------------------------------
local function effetCadeau(ev)
	local base = point("PointBarriere", Vector3.new(0, 3, 4.5)) + Vector3.new(4, 0, 2)
	local modele = Instance.new("Model")
	modele.Name = "Cadeau"

	local function morceau(taille, decalage, couleur, forme)
		local p = Instance.new("Part")
		p.Size = taille
		p.Position = base + decalage
		p.Color = couleur
		p.Shape = forme or Enum.PartType.Block
		p.Anchored = true
		p.CanCollide = false
		p.Parent = modele
		return p
	end

	local nomCadeau = tostring(ev.gift or "Cadeau")
	if nomCadeau:lower():find("capybara") then
		-- Capybara bloc : corps, tête, museau, oreilles, pattes
		morceau(Vector3.new(3.2, 1.8, 1.8), Vector3.new(0, 1.4, 0), Color3.fromRGB(150, 105, 65))
		morceau(Vector3.new(1.4, 1.2, 1.3), Vector3.new(2.1, 1.9, 0), Color3.fromRGB(165, 118, 75))
		morceau(Vector3.new(0.8, 0.7, 0.9), Vector3.new(2.9, 1.6, 0), Color3.fromRGB(120, 82, 50))
		morceau(Vector3.new(0.4, 0.4, 0.2), Vector3.new(1.7, 2.7, 0.45), Color3.fromRGB(120, 82, 50))
		morceau(Vector3.new(0.4, 0.4, 0.2), Vector3.new(1.7, 2.7, -0.45), Color3.fromRGB(120, 82, 50))
		for _, dx in ipairs({ -1.2, 1.2 }) do
			for _, dz in ipairs({ -0.6, 0.6 }) do
				morceau(Vector3.new(0.55, 1, 0.55), Vector3.new(dx, 0.5, dz), Color3.fromRGB(120, 82, 50))
			end
		end
	else
		-- Effet par défaut : étoile dorée tournante entourée de confettis
		local etoile = morceau(Vector3.new(2, 2, 0.5), Vector3.new(0, 3, 0), Color3.fromRGB(255, 205, 40))
		etoile.Material = Enum.Material.Neon
		etoile.CFrame = etoile.CFrame * CFrame.Angles(0, 0, math.rad(45))
		for _ = 1, 24 do
			local confetti = morceau(
				Vector3.new(0.35, 0.35, 0.1),
				Vector3.new(math.random(-30, 30) / 10, math.random(10, 55) / 10, math.random(-30, 30) / 10),
				COULEURS_PNJ[math.random(#COULEURS_PNJ)]
			)
			confetti.Material = Enum.Material.Neon
			confetti.CFrame = confetti.CFrame * CFrame.Angles(math.random(), math.random(), math.random())
		end
	end

	-- Texte « Nom du cadeau xN » au-dessus de l'effet
	local ancre = morceau(Vector3.new(0.5, 0.5, 0.5), Vector3.new(0, 5.2, 0), Color3.new(1, 1, 1))
	ancre.Transparency = 1
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromScale(9, 2)
	billboard.AlwaysOnTop = true
	billboard.Parent = ancre
	local etiquette = Instance.new("TextLabel")
	etiquette.Size = UDim2.fromScale(1, 1)
	etiquette.BackgroundTransparency = 1
	etiquette.TextColor3 = Color3.fromRGB(255, 220, 60)
	etiquette.TextStrokeTransparency = 0.2
	etiquette.Font = Enum.Font.GothamBlack
	etiquette.TextScaled = true
	etiquette.Text = nomCadeau .. " x" .. tostring(ev.n or 1)
	etiquette.Parent = billboard

	modele.Parent = workspace
	Debris:AddItem(modele, 6)
end

----------------------------------------------------------------------
-- File d'attente et décisions
----------------------------------------------------------------------
local function nextVisitor()
	if current or #queue == 0 then return end
	current = table.remove(queue, 1)
	current.job = JOBS[math.random(#JOBS)]
	pushUI("visitor", current)
	pushUI("queue", #queue)

	local modele, humanoide = creerPNJ(current.user)
	currentNPC = { modele = modele, humanoide = humanoide }
	task.spawn(function()
		marcherVers(humanoide, point("PointBarriere", Vector3.new(0, 3, 4.5)), 10)
	end)
end

local function decide(accept)
	if not current then return end
	if accept then
		stats.habitants += 1
	else
		stats.refuses += 1
	end
	pushUI("stamp", { accepted = accept, user = current.user })
	pushUI("stats", stats)

	local npc = currentNPC
	current = nil
	currentNPC = nil

	task.spawn(function()
		if npc and npc.modele.Parent then
			if accept then
				bougerBarriere(true)
				marcherVers(npc.humanoide, point("PointSortie", Vector3.new(0, 3, -26)), 10)
				bougerBarriere(false)
			else
				marcherVers(npc.humanoide, point("PointRefus", Vector3.new(-14, 3, 30)), 10)
			end
			npc.modele:Destroy()
		end
	end)

	task.delay(2.5, nextVisitor)
end

Events.Event:Connect(function(ev)
	if type(ev) ~= "table" or type(ev.type) ~= "string" then return end

	if ev.type == "chat" then
		if type(ev.user) ~= "string" or ev.user == "" then return end
		if alreadySeen[ev.user] or #queue >= MAX_QUEUE then return end
		alreadySeen[ev.user] = true
		task.spawn(function()
			local texte = filtrer(ev.text)
			if texte == "" then
				alreadySeen[ev.user] = nil -- message vide ou lien seul : il pourra réécrire
				return
			end
			table.insert(queue, { user = filtrer(ev.user), text = texte, avatar = ev.avatar })
			pushUI("queue", #queue)
			nextVisitor()
		end)
	elseif ev.type == "gift" then
		task.spawn(function()
			local propre = {
				type = "gift",
				user = filtrer(ev.user),
				gift = nettoyer(ev.gift),
				n = ev.n,
				diamonds = ev.diamonds,
			}
			pushUI("gift", propre)
			effetCadeau(propre)
			if ev.diamonds and ev.diamonds >= 100 then
				decide(true) -- gros cadeau = accepté d'office
			end
		end)
	elseif ev.type == "like" then
		if type(ev.total) == "number" then
			stats.likes = ev.total
			pushUI("stats", stats)
		end
	elseif ev.type == "follow" then
		task.spawn(function()
			pushUI("toast", filtrer(ev.user) .. " a suivi le créateur")
		end)
	elseif ev.type == "share" then
		task.spawn(function()
			pushUI("toast", filtrer(ev.user) .. " a partagé le live")
		end)
	elseif ev.type == "leaderboard" then
		if type(ev.top) == "table" then
			pushUI("leaderboard", ev.top)
		end
	end
end)

-- Décision par le streamer (touches Y/N ou boutons à l'écran, voir LiveClient)
Decide.OnServerEvent:Connect(function(player, accept)
	if player.UserId == game.CreatorId then
		decide(accept == true)
	end
end)

pushUI("stats", stats)
