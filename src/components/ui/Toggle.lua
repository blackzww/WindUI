local Toggle = {}
local Creator = require("../../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

function Toggle.New(Value, Icon, IconSize, Parent, Callback, NewElement, Config)
    local Control = {}
    local Container = New("Frame", {
        Size = UDim2.fromOffset(2, 26),
        BackgroundTransparency = 1,
        Parent = Parent,
    })
    local Track = New("Frame", {
        Name = "ToggleFrame",
        Size = UDim2.fromOffset(42, 22),
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.fromScale(0, 0.5),
        BackgroundColor3 = Color3.fromRGB(38, 38, 38),
        BorderSizePixel = 0,
        Parent = Container,
    }, {
        New("UICorner", {CornerRadius = UDim.new(1, 0)}),
    })
    local Knob = New("Frame", {
        Size = UDim2.fromOffset(18, 18),
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 2, 0.5, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        ThemeTag = {BackgroundColor3 = "ToggleBar"},
        Parent = Track,
    }, {
        New("UICorner", {CornerRadius = UDim.new(1, 0)}),
    })
    local Symbol
    local Data = Icon and Icon ~= "" and Creator.Icon(Icon)
    if Data then
        Symbol = New("ImageLabel", {
            Size = UDim2.fromOffset(12, 12),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            BackgroundTransparency = 1,
            Image = Data[1],
            ImageRectOffset = Data[2].ImageRectPosition,
            ImageRectSize = Data[2].ImageRectSize,
            ImageColor3 = Color3.new(0, 0, 0),
            ImageTransparency = 1,
            Parent = Knob,
        })
    end
    New("TextButton", {
        Name = "Hitbox",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        Parent = Track,
        ZIndex = 5,
    })
    local Layer = New("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        ThemeTag = {BackgroundColor3 = "Toggle"},
        BorderSizePixel = 0,
        ZIndex = 1,
        Parent = Track,
    }, {
        New("UICorner", {CornerRadius = UDim.new(1, 0)}),
    })
    Knob.ZIndex = 2
    if Symbol then Symbol.ZIndex = 3 end
    local animations = {}
    local function animate(object, properties, instant)
        if animations[object] then animations[object]:Cancel() end
        if instant then
            for k, v in pairs(properties) do object[k] = v end
        else
            local animation = Tween(object, 0.22, properties, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            animations[object] = animation
            animation:Play()
        end
    end
    function Control:Set(state, isCallback, instant)
        animate(Knob, {Position = UDim2.new(0, state and 22 or 2, 0.5, 0)}, instant)
        animate(Layer, {BackgroundTransparency = state and 0 or 1}, instant)
        if Symbol then animate(Symbol, {ImageTransparency = state and 0 or 1}, instant) end
        if isCallback ~= false and Callback then
            task.spawn(function() Creator.SafeCallback(Callback, state) end)
        end
    end
    Control:Set(Value == true, false, true)
    return Container, Control
end

return Toggle
