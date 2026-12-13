-- Script (ServerScriptService). Active Game Settings > Security > "Allow HTTP Requests".
local HttpService = game:GetService("HttpService")
local ServerStorage = game:GetService("ServerStorage")
local Events = ServerStorage:WaitForChild("LiveEvents") -- BindableEvent

local URL = "https://TON-RELAIS.example.com/events"
local API_KEY = "change-moi-par-un-secret-long" -- le même que dans .env
local POLL = 1.5

-- Roblox limite à ~500 requêtes/min par serveur : 1.5 s est largement ok.
-- Si le relais est injoignable, on espace les tentatives (3 s, 6 s, 12 s, max 30 s)
-- et on reprend tout seul dès qu'il répond : le jeu ne plante jamais.
task.spawn(function()
	local attenteErreur = 3
	while true do
		local ok, res = pcall(function()
			return HttpService:RequestAsync({ Url = URL, Method = "GET", Headers = { ["x-api-key"] = API_KEY } })
		end)
		if ok and res.Success then
			attenteErreur = 3
			local parsed, list = pcall(HttpService.JSONDecode, HttpService, res.Body)
			if parsed and type(list) == "table" then
				for _, ev in ipairs(list) do Events:Fire(ev) end
			end
			task.wait(POLL)
		else
			warn("LiveBridge: relais injoignable, nouvel essai dans", attenteErreur, "s")
			task.wait(attenteErreur)
			attenteErreur = math.min(attenteErreur * 2, 30)
		end
	end
end)
