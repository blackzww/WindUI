local PopupModule = {}

local Creator = require("../../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

local Holder

local function GetHolder(Parent)
    if Holder and Holder.Parent == Parent then
        return Holder
    end

    Holder = New("Frame", {
        Name = "MirrorsPopupHolder",
        Parent = Parent,
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -20, 1, -20),
        Size = UDim2.new(0, 340, 1, -40),
        BackgroundTransparency = 1,
        ClipsDescendants = false,
        ZIndex = 10000,
    }, {
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            VerticalAlignment = Enum.VerticalAlignment.Bottom,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 10),
        }),
    })

    return Holder
end

function PopupModule.new(Config, Parent)
    local Popup = {
        Title = Config.Title or "Popup",
        Content = Config.Content,
        Icon = Config.Icon,
        Buttons = Config.Buttons or {},
        Closed = false,
    }

    local HolderFrame = GetHolder(Parent)
    local Width = math.clamp(tonumber(Config.Width) or 340, 240, 430)
    if Width > HolderFrame.Size.X.Offset then
        HolderFrame.Size = UDim2.new(0, Width, 1, -40)
    end

    local Wrapper = New("Frame", {
        Name = "MirrorsPopup",
        Parent = HolderFrame,
        BackgroundTransparency = 1,
        Size = UDim2.new(0, Width, 0, 0),
        ClipsDescendants = false,
    })

    local Scale = New("UIScale", {
        Scale = 1,
        Parent = Wrapper,
    })

    local Card = New("CanvasGroup", {
        Name = "Card",
        Parent = Wrapper,
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        GroupTransparency = 1,
        Position = UDim2.new(1, 24, 0, 0),
        ZIndex = 10000,
    }, {
        New("UICorner", {
            CornerRadius = UDim.new(0, 10),
        }),
        New("UIStroke", {
            Color = Color3.fromRGB(51, 51, 51),
            Thickness = 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }),
        New("UIPadding", {
            PaddingTop = UDim.new(0, 16),
            PaddingBottom = UDim.new(0, 16),
            PaddingLeft = UDim.new(0, 16),
            PaddingRight = UDim.new(0, 16),
        }),
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 12),
        }),
    })

    local Heading = New("Frame", {
        Name = "Heading",
        Parent = Card,
        LayoutOrder = 1,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 22),
    })

    local IconWidth = 0
    if Popup.Icon then
        local IconImage = Creator.Image(
            Popup.Icon,
            Popup.Title .. ":" .. Popup.Icon,
            0,
            Config.WindUI.Window,
            "Popup",
            true,
            Config.IconThemed,
            "PopupIcon"
        )
        if IconImage then
            IconImage.Size = UDim2.fromOffset(20, 20)
            IconImage.Position = UDim2.new(0, 0, 0, 1)
            IconImage.Parent = Heading
            IconWidth = 29
        end
    end

    New("TextLabel", {
        Parent = Heading,
        Position = UDim2.new(0, IconWidth, 0, 0),
        Size = UDim2.new(1, -IconWidth - 26, 1, 0),
        BackgroundTransparency = 1,
        Text = Popup.Title,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 17,
        FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    local CloseIcon = Creator.Icon("x")
    local CloseButton = New("ImageButton", {
        Name = "Close",
        Parent = Heading,
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -20, 0, 1),
        Size = UDim2.fromOffset(18, 18),
        Image = CloseIcon and CloseIcon[1] or "",
        ImageRectSize = CloseIcon and CloseIcon[2] and CloseIcon[2].ImageRectSize or Vector2.new(0, 0),
        ImageRectOffset = CloseIcon and CloseIcon[2] and CloseIcon[2].ImageRectPosition or Vector2.new(0, 0),
        ImageColor3 = Color3.fromRGB(135, 135, 135),
        AutoButtonColor = false,
    })

    if Popup.Content and Popup.Content ~= "" then
        New("TextLabel", {
            Name = "Content",
            Parent = Card,
            LayoutOrder = 2,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = Popup.Content,
            TextWrapped = true,
            RichText = true,
            FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
            TextSize = 14,
            TextColor3 = Color3.fromRGB(160, 160, 160),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
        })
    end

    if Config.Thumbnail and Config.Thumbnail.Image then
        local Thumbnail = New("ImageLabel", {
            Parent = Card,
            LayoutOrder = 3,
            Size = UDim2.new(1, 0, 0, 100),
            BackgroundTransparency = 1,
            Image = Config.Thumbnail.Image,
            ScaleType = Enum.ScaleType.Crop,
        }, {
            New("UICorner", {
                CornerRadius = UDim.new(0, 6),
            }),
        })
        if Config.Thumbnail.Title then
            New("TextLabel", {
                Parent = Thumbnail,
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                Text = Config.Thumbnail.Title,
                TextColor3 = Color3.fromRGB(255, 255, 255),
                FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
                TextSize = 16,
            })
        end
    end

    local ActionRow = New("Frame", {
        Name = "Actions",
        Parent = Card,
        LayoutOrder = 4,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 34),
        Visible = #Popup.Buttons > 0,
    }, {
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 8),
        }),
    })

    local function ActionButton(Data, Index)
        local IsPrimary = Data.Variant == "Primary" or (not Data.Variant and Index == #Popup.Buttons)
        local White = IsPrimary
        local TextColor = White and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(255, 255, 255)
        local Label = tostring(Data.Title or "Button")
        local IconData = Creator.Icon(Data.Icon or (IsPrimary and "arrow-right" or "x"))
        local IconSize = IconData and 15 or 0
        local TextWidth = math.min(170, math.max(35, #Label * 7.7))
        local ButtonWidth = math.max(76, math.floor(TextWidth + (IconSize > 0 and 23 or 0) + 22))
        local Button = New("TextButton", {
            Name = "Action" .. Index,
            Parent = ActionRow,
            Size = UDim2.fromOffset(ButtonWidth, 34),
            BackgroundColor3 = White and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(16, 16, 16),
            Text = "",
            AutoButtonColor = false,
            BorderSizePixel = 0,
            LayoutOrder = Index,
        }, {
            New("UICorner", {
                CornerRadius = UDim.new(0, 6),
            }),
            New("UIStroke", {
                Color = White and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(51, 51, 51),
                Thickness = 1,
            }),
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 7),
            }),
        })
        if IconData and not IsPrimary then
            New("ImageLabel", {
                Parent = Button,
                LayoutOrder = 1,
                BackgroundTransparency = 1,
                Image = IconData[1],
                ImageRectSize = IconData[2].ImageRectSize,
                ImageRectOffset = IconData[2].ImageRectPosition,
                ImageColor3 = TextColor,
                Size = UDim2.fromOffset(15, 15),
            })
        end
        New("TextLabel", {
            Parent = Button,
            LayoutOrder = 2,
            BackgroundTransparency = 1,
            Text = Label,
            FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
            TextSize = 14,
            TextColor3 = TextColor,
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.new(0, 0, 1, 0),
        })
        if IconData and IsPrimary then
            New("ImageLabel", {
                Parent = Button,
                LayoutOrder = 3,
                BackgroundTransparency = 1,
                Image = IconData[1],
                ImageRectSize = IconData[2].ImageRectSize,
                ImageRectOffset = IconData[2].ImageRectPosition,
                ImageColor3 = TextColor,
                Size = UDim2.fromOffset(15, 15),
            })
        end
        Creator.AddSignal(Button.MouseEnter, function()
            Tween(Button, 0.15, { BackgroundColor3 = White and Color3.fromRGB(230, 230, 230) or Color3.fromRGB(29, 29, 29) }):Play()
        end)
        Creator.AddSignal(Button.MouseLeave, function()
            Tween(Button, 0.15, { BackgroundColor3 = White and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(16, 16, 16) }):Play()
        end)
        Creator.AddSignal(Button.MouseButton1Click, function()
            if Popup.Closed then return end
            Popup:Close()
            if Data.Callback then
                Creator.SafeCallback(Data.Callback)
            end
        end)
    end

    for i, Data in ipairs(Popup.Buttons) do
        ActionButton(Data, i)
    end

    function Popup:Close()
        if Popup.Closed then
            return
        end
        Popup.Closed = true
        Tween(Card, 0.25, { Position = UDim2.new(1, 24, 0, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In):Play()
        Tween(Card, 0.23, { GroupTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In):Play()
        Tween(Scale, 0.23, { Scale = 0.96 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In):Play()
        Tween(Wrapper, 0.25, { Size = UDim2.new(0, Width, 0, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In):Play()
        task.delay(0.27, function()
            if Wrapper.Parent then
                Wrapper:Destroy()
            end
        end)
    end

    Creator.AddSignal(CloseButton.MouseButton1Click, function()
        Popup:Close()
    end)
    Creator.AddSignal(CloseButton.MouseEnter, function()
        Tween(CloseButton, 0.15, { ImageColor3 = Color3.fromRGB(255, 255, 255) }):Play()
    end)
    Creator.AddSignal(CloseButton.MouseLeave, function()
        Tween(CloseButton, 0.15, { ImageColor3 = Color3.fromRGB(135, 135, 135) }):Play()
    end)

    task.defer(function()
        if Popup.Closed or not Wrapper.Parent then
            return
        end
        local Height = Card.AbsoluteSize.Y
        Tween(Card, 0.34, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
        Tween(Wrapper, 0.34, { Size = UDim2.new(0, Width, 0, Height) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
        Tween(Card, 0.27, { GroupTransparency = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out):Play()
    end)

    return Popup
end

return PopupModule
