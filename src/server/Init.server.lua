-- Init.server.lua
-- Скрипт для запуска служб DataHandler и JobService в ServerScriptService

local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")

local DataHandler = require(ServerScriptService.DataHandler)
local JobService = require(ServerScriptService.JobService)

DataHandler:Init()
JobService:Init()

print("[Framework] Services initialized")

Players.PlayerAdded:Connect(function(player)
	task.wait(2)

	local jobs = {"Dispatch", "Maintenance", "Logistics"}
	local randomJob = jobs[math.random(1, #jobs)]

	local success = JobService:AssignJob(player, randomJob)
	if success then
		print("[Test] Assigned", player.Name, "to", randomJob)
	else
		warn("[Test] Failed to assign job to", player.Name)
	end
end)

task.spawn(function()
	while task.wait(10) do
		print("[Test] Active jobs:", JobService:GetActiveJobCount())
	end
end)

print("[Framework] Test harness running")