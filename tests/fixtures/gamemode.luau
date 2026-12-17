-- Valid DDDBrowser gamemode script fixture
local Gamemode = {}

function Gamemode:on_start()
	self.started = true
end

function Gamemode:on_event(name, payload)
	return name, payload
end

return Gamemode
