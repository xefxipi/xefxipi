-- Script (ServerScriptService). Active Game Settings > Security > "Allow HTTP Requests".
local HttpService = game:GetService("HttpService")
local ServerStorage = game:GetService("ServerStorage")
local Events = ServerStorage:WaitForChild("LiveEvents") -- BindableEvent

local URL = "https://TON-RELAIS.example.com/events"
local API_KEY = "change-moi-par-un-secret-long" -- le même que dans .env
local POLL = 1.5

-- Roblox limite à ~500 requêtes/min par serveur : 1.5 s est largement ok.
task.spawn(function()
	while true do
		local ok, res = pcall(function()
			return HttpService:RequestAsync({ Url = URL, Method = "GET", Headers = { ["x-api-key"] = API_KEY } })
		end)
		if ok and res.Success then
			local parsed, list = pcall(HttpService.JSONDecode, HttpService, res.Body)
			if parsed then
				for _, ev in ipairs(list) do Events:Fire(ev) end
			end
		else
			warn("LiveBridge:", ok and res.StatusCode or res)
			task.wait(3)
		end
		task.wait(POLL)
	end
end)
