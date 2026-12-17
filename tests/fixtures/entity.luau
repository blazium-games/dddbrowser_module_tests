-- Valid DDDBrowser entity lifecycle script fixture
local Entity = {}

function Entity:on_start()
	self._elapsed = 0
end

function Entity:on_update(dt)
	self._elapsed = (self._elapsed or 0) + (dt or 0)
end

return Entity
