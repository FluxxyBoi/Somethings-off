--!strict
-- Who is playing with friends, and who brought one (GDD: Social features).

local Players = game:GetService("Players")

local SocialWrapper = {}

local friends: { [Player]: { [Player]: boolean } } = {}

function SocialWrapper.hasFriendHere(player: Player): boolean
	return friends[player] ~= nil and next(friends[player]) ~= nil
end

local function onPlayer(player: Player)
	friends[player] = {}
	for _, other in Players:GetPlayers() do
		if other ~= player then
			task.spawn(function()
				local ok, are = pcall(function()
					return player:IsFriendsWithAsync(other.UserId)
				end)
				if ok and are and friends[player] and friends[other] then
					friends[player][other], friends[other][player] = true, true
				end
			end)
		end
	end
	-- Set when the player joined through someone's invite. "Bring a Guard" shows on the inviter.
	local ok, joinData = pcall(function()
		return player:GetJoinData()
	end)
	local inviterId = if ok then (joinData :: any).ReferredByPlayerId else nil
	local inviter = if type(inviterId) == "number" and inviterId > 0 then Players:GetPlayerByUserId(inviterId) else nil
	if inviter then
		inviter:SetAttribute("BroughtAGuard", true)
	end
end

function SocialWrapper.Start()
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayer, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		friends[player] = nil
		for _, list in friends do
			list[player] = nil
		end
	end)
end

return SocialWrapper
