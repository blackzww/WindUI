local Creator = require("../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

local Element = {
	UICorner = 8,
	UIPadding = 8,
}

local CreateButton = require("../components/ui/Button").New
local CreateInput = require("../components/ui/Input").New

function Element:New(Config)
	local Input = {
		__type = "Input",
		Title = Config.Title or "Input",
		Desc = Config.Desc or nil,
		Type = Config.Type or "Input", -- Input or Textarea
		Locked = Config.Locked or false,
		LockedTitle = Config.LockedTitle,
		InputIcon = Config.InputIcon or false,
		Placeholder = Config.Placeholder or "Enter Text...",
		Value = Config.Value or "",
		Callback = Config.Callback or function() end,
		ClearTextOnFocus = Config.ClearTextOnFocus or false,
		UIElements = {},

		Width = Config.Width or ((Config.Clearable or Config.Copyable) and 210 or 150),
		MaxLength = type(Config.MaxLength) == "number" and math.max(0, math.floor(Config.MaxLength)) or nil,
		Clearable = Config.Clearable == true,
		Copyable = Config.Copyable == true,
		ShowCounter = Config.ShowCounter == true,
	}

	local CanCallback = true

	Input.InputFrame = require("../components/window/Element")({
		Title = Input.Title,
		Desc = Input.Desc,
		Parent = Config.Parent,
		TextOffset = Input.Width,
		Hover = false,
		Tab = Config.Tab,
		Index = Config.Index,
		Window = Config.Window,
		ElementTable = Input,
		ParentConfig = Config,
		Tags = Config.Tags,
	})

	local InputComponent = CreateInput(
		Input.Placeholder,
		Input.InputIcon,
		Input.Type == "Textarea" and Input.InputFrame.UIElements.Container or Input.InputFrame.UIElements.Main,
		Input.Type,
		function(v)
			Input:Set(v, true)
		end,
		nil,
		Config.Window.NewElements and 12 or 10,
		Input.ClearTextOnFocus
	)

	if Input.Type ~= "Textarea" then
		InputComponent.Size = UDim2.new(0, Input.Width, 0, 36)
		InputComponent.Position = UDim2.new(1, 0, Config.Window.NewElements and 0 or 0.5, 0)
		InputComponent.AnchorPoint = Vector2.new(1, Config.Window.NewElements and 0 or 0.5)
	else
		InputComponent.Size = UDim2.new(1, 0, 0, 42 + 56 + 50)
	end

	local TextBox = InputComponent.Frame.Frame.TextBox
	local Field = TextBox.Parent
	local Count = (Input.Clearable and 1 or 0) + (Input.Copyable and 1 or 0)
	local Counter
	local Buttons = {}
	local Updating = false
	local function Limit(v)
		v = tostring(v or "")
		if Input.MaxLength then
			local ok, offset = pcall(utf8.offset, v, Input.MaxLength + 1)
			if ok and offset then v = string.sub(v, 1, offset - 1) end
		end
		return v
	end
	local function Refresh()
		local v = Limit(TextBox.Text)
		if v ~= TextBox.Text then TextBox.Text = v end
		if Counter then
			Counter.Text = tostring(utf8.len(v) or #v) .. (Input.MaxLength and "/" .. Input.MaxLength or "")
		end
		for _, Button in ipairs(Buttons) do
			Button.Visible = v ~= ""
			Button.Active = CanCallback
		end
	end
	if Count > 0 then
		TextBox.Size = UDim2.new(1, TextBox.Size.X.Offset - Count * 26, 1, 0)
		local function Action(icon, callback)
			local D = Creator.Icon(icon)
			local Button = New("ImageButton", {
				Parent = Field, Size = UDim2.fromOffset(18,18), BackgroundTransparency = 1,
				Image = D[1], ImageRectSize = D[2].ImageRectSize, ImageRectOffset = D[2].ImageRectPosition,
				ThemeTag = {ImageColor3 = "Icon"}, LayoutOrder = #Buttons + 1,
			})
			Buttons[#Buttons+1] = Button
			Creator.AddSignal(Button.Activated, function()
				if CanCallback and TextBox.Text ~= "" then callback() end
			end)
		end
		TextBox.LayoutOrder = 0
		if Input.Clearable then Action("x", function() Input:Set("") end) end
		if Input.Copyable then Action("copy", function()
			if type(Config.OnCopy) == "function" then
				Creator.SafeCallback(Config.OnCopy, TextBox.Text)
			else
				TextBox:CaptureFocus()
				TextBox.CursorPosition = #TextBox.Text + 1
				TextBox.SelectionStart = 1
			end
		end) end
	end
	if Input.ShowCounter then
		local Height = Input.Type == "Textarea" and 148 or 36
		InputComponent.Size = UDim2.new(InputComponent.Size.X.Scale, InputComponent.Size.X.Offset, 0, Height + 16)
		InputComponent.Frame.Size = UDim2.new(1,0,0,Height)
		Counter = New("TextLabel", {
			Parent = InputComponent, BackgroundTransparency = 1, Size = UDim2.new(1,0,0,14),
			Position = UDim2.fromOffset(0,Height+2), Text = "", TextSize = 11,
			FontFace = Font.new(Creator.Font), TextXAlignment = Enum.TextXAlignment.Right,
			ThemeTag = {TextColor3 = "Placeholder"},
		})
	end
	Creator.AddSignal(TextBox:GetPropertyChangedSignal("Text"), function()
		if Updating then return end
		Updating = true
		Refresh()
		Updating = false
	end)

	function Input:Lock()
		Input.Locked = true
		CanCallback = false
		TextBox.TextEditable = false
		Refresh()
		return Input.InputFrame:Lock(Input.LockedTitle)
	end
	function Input:Unlock()
		Input.Locked = false
		CanCallback = true
		TextBox.TextEditable = true
		Refresh()
		return Input.InputFrame:Unlock()
	end

	function Input:Set(v, IsUserInput)
		if CanCallback then
			v = Limit(v)
			Input.Value = v
			Creator.SafeCallback(Input.Callback, v)

			if not IsUserInput then
				TextBox.Text = v
			end
			Refresh()
		end
	end

	function Input:SetPlaceholder(v)
		InputComponent.Frame.Frame.TextBox.PlaceholderText = v
		Input.Placeholder = v
	end

	Input:Set(Input.Value)

	if Input.Locked then
		Input:Lock()
	end

	return Input.__type, Input
end

return Element
