--!strict
-- One binding table for every device, on the Input Action System (GDD: Controls, Input).
-- Controllers register handlers here and never read keys themselves. Tapping and long-pressing the
-- world are gestures, which InputBindings cannot express, so those two come from UserInputService.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local InputController = {}

type Binding = { action: string, keys: { Enum.KeyCode } }

local GAMEPLAY: { Binding } = {
	{ action = "Tag", keys = { Enum.KeyCode.MouseLeftButton, Enum.KeyCode.ButtonX } },
	{ action = "Ping", keys = { Enum.KeyCode.Q, Enum.KeyCode.MouseMiddleButton, Enum.KeyCode.ButtonY } },
	{ action = "Emote", keys = { Enum.KeyCode.E, Enum.KeyCode.DPadUp } },
}
-- Open menus sit above gameplay and swallow its keys.
local MENU: { Binding } = {
	{ action = "Close", keys = { Enum.KeyCode.E, Enum.KeyCode.ButtonB } },
	{ action = "Choice1", keys = { Enum.KeyCode.One } },
	{ action = "Choice2", keys = { Enum.KeyCode.Two } },
	{ action = "Choice3", keys = { Enum.KeyCode.Three } },
	{ action = "Choice4", keys = { Enum.KeyCode.Four } },
	{ action = "BlockTag", keys = { Enum.KeyCode.ButtonX } },
	{ action = "BlockPing", keys = { Enum.KeyCode.Q, Enum.KeyCode.ButtonY } },
	{ action = "BlockEmote", keys = { Enum.KeyCode.DPadUp } },
}

local actions: { [string]: InputAction } = {}
local contexts: { [string]: InputContext } = {}
local pointHandlers: { [string]: { (Vector2) -> () } } = { Tag = {}, Ping = {} }
local menuOpen = false

local function build(name: string, priority: number, sink: boolean, bindings: { Binding }, parent: Instance)
	local context = Instance.new("InputContext")
	context.Name = name
	context.Priority = priority
	context.Sink = sink
	for _, row in bindings do
		local action = Instance.new("InputAction")
		action.Name = row.action
		action.Type = Enum.InputActionType.Bool
		for _, key in row.keys do
			local binding = Instance.new("InputBinding")
			binding.Name = key.Name
			binding.KeyCode = key
			binding.Parent = action
		end
		action.Parent = context
		actions[row.action] = action
	end
	context.Parent = parent
	contexts[name] = context
end

local function isGamepad(): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
end

local function pointer(): Vector2
	local camera = Workspace.CurrentCamera :: Camera
	return if isGamepad() then camera.ViewportSize / 2 else UserInputService:GetMouseLocation()
end

-- A click on a button must not also tag the wall behind it.
local function isOverGui(point: Vector2): boolean
	local inset = GuiService:GetGuiInset()
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui") :: PlayerGui
	for _, object in playerGui:GetGuiObjectsAtPosition(point.X - inset.X, point.Y - inset.Y) do
		-- Roblox lays an invisible, inactive button over the walking stick's whole area, the lower left
		-- of the screen. Of Roblox's touch controls only the active ones, such as jump, may block.
		local isTouchControl = object:FindFirstAncestor("TouchGui") ~= nil
		if object.Active or (object:IsA("GuiButton") and not isTouchControl) then
			return true
		end
	end
	return false
end

local function firePoint(name: string, point: Vector2)
	if menuOpen or (not isGamepad() and isOverGui(point)) then
		return
	end
	for _, handler in pointHandlers[name] do
		handler(point)
	end
end

-- "Tag" or "Ping": the handler gets the spot pointed at, in viewport pixels.
function InputController.onPoint(name: string, handler: (Vector2) -> ())
	table.insert(pointHandlers[name], handler)
end

function InputController.onPressed(name: string, handler: () -> ())
	actions[name].Pressed:Connect(handler)
end

-- While a menu is open its context blocks gameplay actions.
function InputController.setMenuOpen(open: boolean)
	-- Next frame, so the key that opened the menu does not also close it.
	task.defer(function()
		menuOpen = open
		contexts.MenuContext.Enabled = open
	end)
end

function InputController.isGamepad(): boolean
	return isGamepad()
end

function InputController.isTouch(): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

function InputController.onDeviceChanged(handler: () -> ())
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(handler)
	handler()
end

function InputController.Init(_modules: { [string]: any })
	local folder = Instance.new("Folder")
	folder.Name = "Inputs"
	build("PlayContext", 1000, false, GAMEPLAY, folder)
	build("MenuContext", 3000, true, MENU, folder)
	contexts.MenuContext.Enabled = false
	folder.Parent = ReplicatedStorage
end

function InputController.Start()
	for _, name in { "Tag", "Ping" } do
		actions[name].Pressed:Connect(function()
			firePoint(name, pointer())
		end)
	end
	UserInputService.TouchTapInWorld:Connect(function(position: Vector2, processed: boolean)
		if not processed then
			firePoint("Tag", position)
		end
	end)
	UserInputService.TouchLongPress:Connect(function(positions: { Vector2 }, inputState: Enum.UserInputState, processed: boolean)
		if inputState == Enum.UserInputState.Begin and not processed then
			firePoint("Ping", positions[1])
		end
	end)
end

return InputController
