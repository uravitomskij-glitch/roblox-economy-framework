--!strict
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local playerDataStore = DataStoreService:GetDataStore("PlayerData")
local playerData: { [number]: { [string]: any } } = {}
local leaderstatsName = "leaderstats"

local DataHandler = {}

local function createLeaderstats(player: Player)
	local leaderstats = player:FindFirstChild(leaderstatsName)
	if not leaderstats then
		leaderstats = Instance.new("Folder")
		leaderstats.Name = leaderstatsName
		leaderstats.Parent = player
	end

	local moneyValue = leaderstats:FindFirstChild("Money")
	if not moneyValue then
		moneyValue = Instance.new("IntValue")
		moneyValue.Name = "Money"
		moneyValue.Parent = leaderstats
	end

	return moneyValue
end

local function loadPlayerData(player: Player)
	local userId = player.UserId
	local key = tostring(userId)

	local success, data = pcall(function()
		return playerDataStore:GetAsync(key)
	end)

	if success then
		playerData[userId] = data or { Money = 0, Level = 1 }
	else
		warn("[DataHandler] Failed to load data for " .. player.Name .. ": " .. tostring(data))
		playerData[userId] = { Money = 0, Level = 1 }
	end

	local moneyValue = createLeaderstats(player)
	moneyValue.Value = playerData[userId].Money
end

local function savePlayerData(player: Player)
	local userId = player.UserId
	local key = tostring(userId)
	local data = playerData[userId]

	if not data then
		return
	end

	local success, err = pcall(function()
		playerDataStore:SetAsync(key, data)
	end)

	if not success then
		warn("[DataHandler] Failed to save data for " .. player.Name .. ": " .. tostring(err))
	end

	playerData[userId] = nil
end

function DataHandler:Init()
	Players.PlayerAdded:Connect(loadPlayerData)
	Players.PlayerRemoving:Connect(savePlayerData)
end

function DataHandler:GetPlayerData(player: Player, key: string)
	if not player or not player:IsA("Player") then
		return nil
	end

	local data = playerData[player.UserId]
	return data and data[key]
end

function DataHandler:SetPlayerData(player: Player, key: string, value: any)
	if not player or not player:IsA("Player") then
		return
	end

	local data = playerData[player.UserId]
	if not data then
		return
	end

	data[key] = value

	if key == "Money" then
		local leaderstats = player:FindFirstChild(leaderstatsName)
		if leaderstats then
			local moneyValue = leaderstats:FindFirstChild("Money")
			if moneyValue and moneyValue:IsA("IntValue") then
				moneyValue.Value = value
			end
		end
	end
end

function DataHandler:AddToPlayerData(player: Player, key: string, amount: number)
	if type(amount) ~= "number" then
		return
	end

	local currentValue = self:GetPlayerData(player, key) or 0
	self:SetPlayerData(player, key, currentValue + amount)
end

return DataHandler