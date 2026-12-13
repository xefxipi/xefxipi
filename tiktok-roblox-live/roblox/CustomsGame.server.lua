-- Script (ServerScriptService). Logique "Douane" : file d'attente, accepter/refuser, compteurs.
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Events = ServerStorage:WaitForChild("LiveEvents")
local UI = ReplicatedStorage:WaitForChild("LiveUI") -- RemoteEvent vers l'interface

local MAX_QUEUE = 200
local queue = {}
local stats = { habitants = 0, refuses = 0, likes = 0, objectif = 335000 }
local current = nil
local alreadySeen = {} -- 1 visiteur par pseudo

local JOBS = { "Touriste mystère", "Gardien du frigo", "Gourmand officiel", "Chef cuistot" }

local function pushUI(kind, data) UI:FireAllClients(kind, data) end

local function nextVisitor()
	if current or #queue == 0 then return end
	current = table.remove(queue, 1)
	current.job = JOBS[math.random(#JOBS)]
	pushUI("visitor", current)           -- carte "LAISSEZ-PASSER" + spawn du personnage
	pushUI("queue", #queue)
end

local function decide(accept)
	if not current then return end
	if accept then stats.habitants += 1 else stats.refuses += 1 end
	pushUI("stamp", { accepted = accept, user = current.user })
	pushUI("stats", stats)
	current = nil
	task.delay(2.5, nextVisitor)
end

Events.Event:Connect(function(ev)
	if ev.type == "chat" then
		if alreadySeen[ev.user] or #queue >= MAX_QUEUE then return end
		alreadySeen[ev.user] = true
		table.insert(queue, { user = ev.user, text = ev.text, avatar = ev.avatar })
		pushUI("queue", #queue)
		nextVisitor()
	elseif ev.type == "gift" then
		pushUI("gift", ev)               -- animation/son/modèle 3D selon ev.gift
		if ev.diamonds and ev.diamonds >= 100 then decide(true) end -- gros cadeau = accepté d'office
	elseif ev.type == "like" then
		stats.likes = ev.total
		pushUI("stats", stats)
	elseif ev.type == "follow" then
		pushUI("toast", ev.user .. " a suivi le créateur")
	elseif ev.type == "leaderboard" then
		pushUI("leaderboard", ev.top)
	end
end)

-- Décision par le streamer (boutons ou touches dans le jeu : Y = accepter, N = refuser)
local Decide = Instance.new("RemoteEvent"); Decide.Name = "Decide"; Decide.Parent = ReplicatedStorage
Decide.OnServerEvent:Connect(function(player, accept)
	if player.UserId == game.CreatorId then decide(accept) end
end)
