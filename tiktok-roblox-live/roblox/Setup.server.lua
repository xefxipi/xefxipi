-- Script (ServerScriptService). Installation automatique "La Douane" :
-- 1) crée les objets attendus (LiveEvents, LiveUI, Decide) s'ils n'existent pas ;
-- 2) construit le décor (poste de douane, barrière, rue, bâtiments) par code,
--    pour ne rien avoir à modéliser à la main dans Studio.
-- Idempotent : relancer le serveur ne duplique ni les objets ni le décor.

local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local NOM_VILLE = "DAKAR" -- affiché sur la guérite et le panneau d'entrée

----------------------------------------------------------------------
-- 1. Objets de communication
----------------------------------------------------------------------
local function assurer(parent, classe, nom)
	local existant = parent:FindFirstChild(nom)
	if existant then return existant end
	local objet = Instance.new(classe)
	objet.Name = nom
	objet.Parent = parent
	return objet
end

assurer(ServerStorage, "BindableEvent", "LiveEvents")
assurer(ReplicatedStorage, "RemoteEvent", "LiveUI")
assurer(ReplicatedStorage, "RemoteEvent", "Decide")

----------------------------------------------------------------------
-- 2. Décor
----------------------------------------------------------------------
if workspace:FindFirstChild("Douane") then return end -- déjà construit

Lighting.ClockTime = 14
Lighting.Brightness = 2

local douane = Instance.new("Folder")
douane.Name = "Douane"
douane.Parent = workspace

local function part(nom, taille, position, couleur, parent, materiau)
	local p = Instance.new("Part")
	p.Name = nom
	p.Size = taille
	p.Position = position
	p.Color = couleur
	p.Material = materiau or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent or douane
	return p
end

local function texteSur(partie, face, texte, couleurFond, couleurTexte)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.Parent = partie
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = couleurFond
	label.TextColor3 = couleurTexte
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.Text = texte
	label.Parent = gui
	return label
end

-- Sol et rue (axe Z : les visiteurs arrivent de z = 28, la ville est vers z = -30)
part("Sol", Vector3.new(120, 1, 140), Vector3.new(0, -0.5, 0), Color3.fromRGB(106, 190, 96))
part("Rue", Vector3.new(14, 0.2, 140), Vector3.new(0, 0.1, 0), Color3.fromRGB(58, 58, 66), nil, Enum.Material.Asphalt)
for z = -60, 60, 8 do
	part("LigneRue", Vector3.new(0.5, 0.22, 3.5), Vector3.new(0, 0.12, z), Color3.fromRGB(255, 255, 255))
end
-- Trottoirs
part("TrottoirG", Vector3.new(3, 0.4, 140), Vector3.new(-8.5, 0.2, 0), Color3.fromRGB(180, 180, 185))
part("TrottoirD", Vector3.new(3, 0.4, 140), Vector3.new(8.5, 0.2, 0), Color3.fromRGB(180, 180, 185))

-- Guérite de douane (à droite de la barrière)
local guerite = Instance.new("Model")
guerite.Name = "Guerite"
guerite.Parent = douane
part("Murs", Vector3.new(7, 6, 7), Vector3.new(11, 3, 2), Color3.fromRGB(245, 240, 225), guerite)
part("Toit", Vector3.new(8.4, 0.8, 8.4), Vector3.new(11, 6.4, 2), Color3.fromRGB(200, 40, 40), guerite)
local fenetre = part("Fenetre", Vector3.new(0.2, 2.2, 4.5), Vector3.new(7.45, 3.6, 2), Color3.fromRGB(140, 210, 240), guerite, Enum.Material.Glass)
fenetre.Transparency = 0.35
local enseigne = part("Enseigne", Vector3.new(0.3, 1.8, 7), Vector3.new(7.4, 5.6, 2), Color3.fromRGB(200, 40, 40), guerite)
texteSur(enseigne, Enum.NormalId.Left, "DOUANE", Color3.fromRGB(200, 40, 40), Color3.fromRGB(255, 255, 255))

-- Panneau d'entrée de ville, derrière la barrière
local panneau = part("PanneauVille", Vector3.new(16, 3, 0.4), Vector3.new(0, 9, -8), Color3.fromRGB(20, 90, 180))
texteSur(panneau, Enum.NormalId.Back, "BIENVENUE A " .. NOM_VILLE, Color3.fromRGB(20, 90, 180), Color3.fromRGB(255, 255, 255))
part("PoteauPanneauG", Vector3.new(0.6, 9, 0.6), Vector3.new(-7, 4.5, -8), Color3.fromRGB(90, 90, 95))
part("PoteauPanneauD", Vector3.new(0.6, 9, 0.6), Vector3.new(7, 4.5, -8), Color3.fromRGB(90, 90, 95))

-- Barrière : poteau + bras pivotant (le bras tourne autour du pivot, axe Z)
part("PoteauBarriere", Vector3.new(1.2, 3.4, 1.2), Vector3.new(6.5, 1.7, 0), Color3.fromRGB(230, 230, 230))
part("BoitierBarriere", Vector3.new(1.6, 1.6, 1.6), Vector3.new(6.5, 3.6, 0), Color3.fromRGB(200, 40, 40))

local barriere = Instance.new("Model")
barriere.Name = "Barriere"
barriere.Parent = douane
local pivot = part("Pivot", Vector3.new(0.6, 0.6, 0.6), Vector3.new(6.5, 3.6, 0), Color3.fromRGB(60, 60, 60), barriere)
pivot.Transparency = 1
pivot.CanCollide = false
barriere.PrimaryPart = pivot
-- Bras rayé rouge/blanc, du poteau (x = 6.5) vers la gauche (x = -6.5)
for i = 0, 6 do
	local segment = part(
		"Bras" .. i,
		Vector3.new(1.9, 0.45, 0.45),
		Vector3.new(5.5 - i * 1.9, 3.6, 0),
		i % 2 == 0 and Color3.fromRGB(220, 40, 40) or Color3.fromRGB(255, 255, 255),
		barriere
	)
	segment.CanCollide = false
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = pivot
	weld.Part1 = segment
	weld.Parent = segment
end

-- Bâtiments colorés de la ville (côté accepté, z négatif) et quelques-uns côté arrivée
local couleursBatiments = {
	Color3.fromRGB(255, 183, 77), Color3.fromRGB(100, 181, 246), Color3.fromRGB(240, 98, 146),
	Color3.fromRGB(129, 199, 132), Color3.fromRGB(255, 241, 118), Color3.fromRGB(186, 104, 200),
}
local positions = {
	{ -18, -22, 16 }, { 18, -26, 22 }, { -20, -42, 26 }, { 20, -48, 18 },
	{ -18, 20, 12 }, { 19, 30, 15 }, { -21, -8, 20 }, { 22, -12, 14 },
}
for i, pos in ipairs(positions) do
	local hauteur = pos[3]
	local batiment = part(
		"Batiment" .. i,
		Vector3.new(12, hauteur, 12),
		Vector3.new(pos[1], hauteur / 2, pos[2]),
		couleursBatiments[(i - 1) % #couleursBatiments + 1]
	)
	part("ToitBatiment" .. i, Vector3.new(13, 1, 13), Vector3.new(pos[1], hauteur + 0.5, pos[2]), Color3.fromRGB(90, 70, 60))
	-- Fenêtres éclairées sur la face tournée vers la rue
	local cote = pos[1] < 0 and 1 or -1
	for etage = 1, math.floor(hauteur / 4) do
		for colonne = -1, 1 do
			local f = part(
				"Fenetre",
				Vector3.new(0.2, 1.6, 1.8),
				Vector3.new(pos[1] + cote * 6.05, etage * 4 - 1, pos[2] + colonne * 3.4),
				Color3.fromRGB(255, 240, 170),
				batiment,
				Enum.Material.Neon
			)
			f.CanCollide = false
		end
	end
end

-- Arbres simples
for _, pos in ipairs({ { -11, 12 }, { 12, 14 }, { -12, -16 }, { 13, -20 }, { -11, 34 }, { 12, 38 } }) do
	part("Tronc", Vector3.new(0.8, 4, 0.8), Vector3.new(pos[1], 2, pos[2]), Color3.fromRGB(120, 80, 50), nil, Enum.Material.Wood)
	local feuillage = part("Feuillage", Vector3.new(4.5, 4.5, 4.5), Vector3.new(pos[1], 6, pos[2]), Color3.fromRGB(60, 160, 70))
	feuillage.Shape = Enum.PartType.Ball
end

-- Points de passage des visiteurs (lus par CustomsGame)
local function point(nom, position)
	local p = part(nom, Vector3.new(1, 1, 1), position, Color3.fromRGB(255, 255, 255))
	p.Transparency = 1
	p.CanCollide = false
	p.CanQuery = false
	return p
end
point("PointArrivee", Vector3.new(0, 3, 30))   -- apparition du visiteur
point("PointBarriere", Vector3.new(0, 3, 4.5)) -- arrêt devant la barrière
point("PointSortie", Vector3.new(0, 3, -26))   -- accepté : entre en ville
point("PointRefus", Vector3.new(-14, 3, 30))   -- refusé : repart sur le côté

-- Emplacement du streamer (caméra OBS) : spawn face à la barrière
local spawn = Instance.new("SpawnLocation")
spawn.Name = "SpawnStreamer"
spawn.Size = Vector3.new(6, 1, 6)
spawn.Position = Vector3.new(0, 0.5, 16)
spawn.Color = Color3.fromRGB(40, 40, 50)
spawn.Anchored = true
spawn.Neutral = true
spawn.Parent = douane
