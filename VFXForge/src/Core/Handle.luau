--!strict
-- A Handle owns everything an effect creates (parts, connections, delayed
-- threads, child handles) and cleans all of it up exactly once.

local Handle = {}
Handle.__index = Handle

export type Handle = typeof(setmetatable(
	{} :: { _items: { any }, _destroyed: boolean },
	Handle
))

local function cleanItem(item: any)
	local kind = typeof(item)
	if kind == "Instance" then
		item:Destroy()
	elseif kind == "RBXScriptConnection" then
		item:Disconnect()
	elseif kind == "thread" then
		if coroutine.status(item) ~= "dead" then
			pcall(task.cancel, item)
		end
	elseif kind == "function" then
		item()
	elseif kind == "table" and type(item.destroy) == "function" then
		item:destroy()
	end
end

function Handle.new(): Handle
	return setmetatable({ _items = {}, _destroyed = false }, Handle)
end

-- Registers something for cleanup and returns it.
function Handle.add<T>(self: Handle, item: T): T
	if self._destroyed then
		cleanItem(item)
	else
		table.insert(self._items, item)
	end
	return item
end

-- Runs fn after `seconds` unless the handle is destroyed first.
function Handle.delay(self: Handle, seconds: number, fn: () -> ())
	self:add(task.delay(seconds, fn))
end

function Handle.isDestroyed(self: Handle): boolean
	return self._destroyed
end

function Handle.destroy(self: Handle)
	if self._destroyed then
		return
	end
	self._destroyed = true
	local items = self._items
	self._items = {}
	for i = #items, 1, -1 do
		local ok, err = pcall(cleanItem, items[i])
		if not ok then
			warn("[VFXForge] cleanup error:", err)
		end
	end
end

function Handle.destroyAfter(self: Handle, seconds: number)
	task.delay(seconds, function()
		self:destroy()
	end)
end

return Handle
