-- simple story manager that handles objectives | also tells ui to display

local Story = {}

local RunService = game:GetService("RunService")

local Remotes = script.Parent.Parent.Remotes
local UpdateObjective = Remotes.UpdateObjective
local Bindevents = script.Parent.Parent.Bindevents
local UpdateBindEvent = Bindevents.UpdateObjective

--// modules
local Objectives = require(script.Parent.Objectives)
local HighlightManger = require(script.Parent.HighLightManager)

Story.CurrentObjective = {}

function Story:ShowObjective(player)

	local index = self.CurrentObjective[player]
	local objective = Objectives[index]

	if not objective then
		print("História terminada!")
		return
	end

	if objective.Start then
		objective.Start(player)
	end
	
	if objective.Target then
		HighlightManger:Highlight(objective.Target)
	end

	if RunService:IsServer() then
		UpdateObjective:FireClient(player, objective.Text)
	else
		UpdateBindEvent:Fire(objective.Text)
	end
end

function Story:Start(player)

	self.CurrentObjective[player] = 1

	self:ShowObjective(player)
end

function Story:Next(player)

	self.CurrentObjective[player] += 1

	self:ShowObjective(player)
end

function Story:CompleteObjective(player, objectiveId)

	local index = self.CurrentObjective[player]
	local currentObjective = Objectives[index]

	if not currentObjective then
		return
	end

	if currentObjective.Id == objectiveId then

		print(player.Name .. " completou: " .. objectiveId)
		HighlightManger:Clear()
		
		self:Next(player)

	else

		warn(player.Name .." tentou completar " ..objectiveId .. ", mas o objetivo atual é " ..currentObjective.Id)

	end
end

function Story:GetCurrentObjective(player)
	
	local index = self.CurrentObjective[player]
	
	return Objectives[index]
end

return Story
