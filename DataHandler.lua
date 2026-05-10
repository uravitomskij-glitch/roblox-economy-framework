-- DataHandler.lua
-- Базовый скрипт для сохранения данных игрока в Roblox с использованием DataStoreService
-- Этот скрипт фокусируется на сохранении денег игрока, но может быть легко расширен для других данных

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

-- Создаем DataStore для данных игрока
local playerDataStore = DataStoreService:GetDataStore("PlayerData")

-- Таблица для хранения данных игроков в памяти (для быстрого доступа)
local playerData = {}

-- Функция для загрузки данных игрока
local function loadPlayerData(player)
	local userId = player.UserId
	local key = tostring(userId)

	local success, data = pcall(function()
		return playerDataStore:GetAsync(key)
	end)

	if success then
		-- Если данные загружены успешно, используем их
		playerData[userId] = data or {Money = 0}
	else
		-- В случае ошибки, устанавливаем дефолтные значения
		warn("Failed to load data for player " .. player.Name .. ": " .. tostring(data))
		playerData[userId] = {Money = 0}
	end

	-- Создаем или обновляем leaderstats для отображения денег
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then
		leaderstats = Instance.new("Folder")
		leaderstats.Name = "leaderstats"
		leaderstats.Parent = player
	end

	local moneyValue = leaderstats:FindFirstChild("Money")
	if not moneyValue then
		moneyValue = Instance.new("IntValue")
		moneyValue.Name = "Money"
		moneyValue.Parent = leaderstats
	end

	moneyValue.Value = playerData[userId].Money
end

-- Функция для сохранения данных игрока
local function savePlayerData(player)
	local userId = player.UserId
	local key = tostring(userId)
	local data = playerData[userId]

	if data then
		local success, err = pcall(function()
			playerDataStore:SetAsync(key, data)
		end)

		if not success then
			warn("Failed to save data for player " .. player.Name .. ": " .. err)
		end
	end

	-- Очищаем данные из памяти после сохранения
	playerData[userId] = nil
end

-- Подключаем события для загрузки и сохранения данных
Players.PlayerAdded:Connect(loadPlayerData)
Players.PlayerRemoving:Connect(savePlayerData)

-- Примечание: Для расширения добавьте новые поля в таблицу playerData[userId], например:
-- playerData[userId].Level = 1
-- playerData[userId].Items = {}