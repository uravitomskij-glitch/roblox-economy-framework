--!strict
local Players = game:GetService("Players")

local DataHandler = require(script.Parent.DataHandler)

local JobService = {}

local JOBS_CONFIG = {
	Dispatch = {
		DisplayName = "Dispatcher",
		Salary = 50,
		CycleTime = 60,
		MaxSlots = 10,
		RequiredLevel = 1,
	},
	Maintenance = {
		DisplayName = "Maintenance Worker",
		Salary = 45,
		CycleTime = 60,
		MaxSlots = 8,
		RequiredLevel = 1,
	},
	Logistics = {
		DisplayName = "Logistics Manager",
		Salary = 60,
		CycleTime = 60,
		MaxSlots = 5,
		RequiredLevel = 2,
	},
}

local activeJobs: { [number]: { JobName: string, LastPayout: number, AssignedAt: number } } = {}
local salaryLoopActive = false

local function getJobSlotCount(jobName: string): number
	local count = 0
	for _, jobData in pairs(activeJobs) do
		if jobData.JobName == jobName then
			count += 1
		end
	end
	return count
end

local function startSalaryLoop()
	if salaryLoopActive then
		return
	end

	salaryLoopActive = true
	task.spawn(function()
		while salaryLoopActive do
			task.wait(5)

			local now = tick()
			for userId, jobData in pairs(activeJobs) do
				local player = Players:GetPlayerByUserId(userId)
				if not player then
					activeJobs[userId] = nil
					continue
				end

				local config = JOBS_CONFIG[jobData.JobName]
				if not config then
					continue
				end

				local elapsed = now - jobData.LastPayout
				if elapsed >= config.CycleTime then
					DataHandler:AddToPlayerData(player, "Money", config.Salary)
					jobData.LastPayout = now
					print(string.format("[JobService] %s earned $%d (%s)", player.Name, config.Salary, config.DisplayName))
				end
			end
		end
	end)

	print("[JobService] Salary loop started")
end

function JobService:Init()
	Players.PlayerRemoving:Connect(function(player)
		activeJobs[player.UserId] = nil
	end)

	startSalaryLoop()
	print("[JobService] Initialized")
end

function JobService:AssignJob(player: Player, jobName: string): boolean
	if not player or not player:IsA("Player") then
		return false
	end

	local config = JOBS_CONFIG[jobName]
	if not config then
		warn("[JobService] Invalid job: " .. tostring(jobName))
		return false
	end

	if activeJobs[player.UserId] then
		warn("[JobService] Player already has job: " .. activeJobs[player.UserId].JobName)
		return false
	end

	local currentSlots = getJobSlotCount(jobName)
	if currentSlots >= config.MaxSlots then
		warn("[JobService] Job full: " .. jobName)
		return false
	end

	local playerLevel = DataHandler:GetPlayerData(player, "Level") or 1
	if playerLevel < config.RequiredLevel then
		warn("[JobService] Player level too low for " .. jobName)
		return false
	end

	activeJobs[player.UserId] = {
		JobName = jobName,
		LastPayout = tick(),
		AssignedAt = tick(),
	}

	print(string.format("[JobService] %s assigned to %s", player.Name, config.DisplayName))
	return true
end

function JobService:RemoveJob(player: Player): boolean
	if not player or not player:IsA("Player") then
		return false
	end

	if not activeJobs[player.UserId] then
		return false
	end

	local jobName = activeJobs[player.UserId].JobName
	activeJobs[player.UserId] = nil
	print(string.format("[JobService] %s removed from %s", player.Name, jobName))
	return true
end

function JobService:GetPlayerJob(player: Player): string?
	if not player or not player:IsA("Player") then
		return nil
	end

	local jobData = activeJobs[player.UserId]
	return jobData and jobData.JobName or nil
end

function JobService:GetActiveJobCount(): number
	local count = 0
	for _ in pairs(activeJobs) do
		count += 1
	end
	return count
end

function JobService:GetAvailableJobs(): { string }
	local available: { string } = {}
	for jobName, config in pairs(JOBS_CONFIG) do
		if getJobSlotCount(jobName) < config.MaxSlots then
			table.insert(available, jobName)
		end
	end
	return available
end

function JobService:GetJobConfig(jobName: string)
	return JOBS_CONFIG[jobName]
end

return JobService
