--simple area controller framework (custom)

local AreaController = {}

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local registeredAreas = {}

function AreaController.Register(part, enter, exit)
	local area = {
		Part = part,
		Enter = enter,
		Exit = exit,
		TouchingPlayers = {}
	}

	table.insert(registeredAreas, area)
	
	part.Touched:Connect(function(hit)

		local character = hit.Parent
		if not character then return end

		local humanoid = character:FindFirstChild("Humanoid")
		if not humanoid then return end

		local player = Players:GetPlayerFromCharacter(character)
		if not player then return end

		if area.TouchingPlayers[player] then
			return
		end

		area.TouchingPlayers[player] = character

		if area.Enter then
			area.Enter(player)
		end
	end)
end

RunService.Heartbeat:Connect(function()

	for _, area in ipairs(registeredAreas) do

		local parts = workspace:GetPartsInPart(area.Part)

		for player, character in pairs(area.TouchingPlayers) do

			local inside = false

			for _, part in ipairs(parts) do
				if part:IsDescendantOf(character) then
					inside = true
					break
				end
			end

			if not inside then

				area.TouchingPlayers[player] = nil

				if area.Exit then
					area.Exit(player)
				end

			end

		end

	end

end)

return AreaController