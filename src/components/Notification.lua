local Creator = require("../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

local NotificationModule = {
	Size = UDim2.new(0, 280, 1, -100 - 56),
	SizeLower = UDim2.new(0, 280, 1, -56),
	UICorner = 10,
	UIPadding = 14,
	--ButtonPadding = 9,
	Holder = nil,
	NotificationIndex = 0,
	Notifications = {},
}

function NotificationModule.Init(Parent)
	local NotModule = {
		Lower = false,
	}

	function NotModule.SetLower(val)
		NotModule.Lower = val
		NotModule.Frame.Size = val and NotificationModule.SizeLower or NotificationModule.Size
	end

	NotModule.Frame = New("Frame", {
		Position = UDim2.new(1, -116 / 4, 0, 56),
		AnchorPoint = Vector2.new(1, 0),
		Size = NotificationModule.Size,
		Parent = Parent,
		BackgroundTransparency = 1,
		--[[ScrollingDirection = "Y",
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(0,0,0,0),
        AutomaticCanvasSize = "Y",--]]
	}, {
		New("UIListLayout", {
			HorizontalAlignment = "Center",
			SortOrder = "LayoutOrder",
			VerticalAlignment = "Bottom",
			Padding = UDim.new(0, 8),
		}),
		New("UIPadding", {
			PaddingBottom = UDim.new(0, 116 / 4),
		}),
	})
	return NotModule
end

function NotificationModule.New(Config)
	local Notification = {
		Title = Config.Title or "Notification",
		Content = Config.Content or nil,
		Icon = Config.Icon or nil,
		IconThemed = Config.IconThemed,
		Background = Config.Background,
		BackgroundImageTransparency = Config.BackgroundImageTransparency,
		Duration = Config.Duration or 4,
		ProgressBar = Config.ProgressBar ~= false,
		ProgressBarColor = typeof(Config.ProgressBarColor) == "Color3" and Config.ProgressBarColor or Color3.fromRGB(255, 255, 255),
		ProgressBarHeight = math.clamp(tonumber(Config.ProgressBarHeight) or 2, 1, 6),
		Buttons = Config.Buttons or {},
		CanClose = Config.CanClose ~= false,
		UIElements = {},
		Closed = false,
	}
	--[[if Notification.CanClose == nil then
        Notification.CanClose = true
    end--]]
	NotificationModule.NotificationIndex = NotificationModule.NotificationIndex + 1
	local Index = NotificationModule.NotificationIndex
	NotificationModule.Notifications[Index] = Notification

	-- local UIStroke = New("UIStroke", {
	--     ThemeTag = {
	--         Color = "Text"
	--     },
	--     Transparency = 1, -- - .9
	--     Thickness = .6,
	-- })

	local Icon

	if Notification.Icon then
		-- if Creator.Icon(Notification.Icon) and Creator.Icon(Notification.Icon)[2] then
		--     Icon = New("ImageLabel", {
		--         Size = UDim2.new(0,26,0,26),
		--         Position = UDim2.new(0,NotificationModule.UIPadding,0,NotificationModule.UIPadding),
		--         BackgroundTransparency = 1,
		--         Image = Creator.Icon(Notification.Icon)[1],
		--         ImageRectSize = Creator.Icon(Notification.Icon)[2].ImageRectSize,
		--         ImageRectOffset = Creator.Icon(Notification.Icon)[2].ImageRectPosition,
		--         ThemeTag = {
		--             ImageColor3 = "Text"
		--         }
		--     })
		-- elseif string.find(Notification.Icon, "rbxassetid") then
		--     Icon = New("ImageLabel", {
		--         Size = UDim2.new(0,26,0,26),
		--         BackgroundTransparency = 1,
		--         Position = UDim2.new(0,NotificationModule.UIPadding,0,NotificationModule.UIPadding),
		--         Image = Notification.Icon
		--     })
		-- end

		Icon = Creator.Image(
			Notification.Icon,
			Notification.Title .. ":" .. Notification.Icon,
			0,
			Config.Window,
			"Notification",
			Notification.IconThemed
		)
		Icon.Size = UDim2.new(0, 26, 0, 26)
		Icon.Position = UDim2.new(0, NotificationModule.UIPadding, 0, NotificationModule.UIPadding)
		-- Icon.LayoutOrder = -1
	end

	local CloseButton
	if Notification.CanClose then
		local CloseIconData = Creator.Icon("x")
		CloseButton = New("ImageButton", {
			Image = CloseIconData and CloseIconData[1],
			ImageRectSize = CloseIconData and CloseIconData[2] and CloseIconData[2].ImageRectSize,
			ImageRectOffset = CloseIconData and CloseIconData[2] and CloseIconData[2].ImageRectPosition,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 16, 0, 16),
			Position = UDim2.new(1, -NotificationModule.UIPadding, 0, NotificationModule.UIPadding),
			AnchorPoint = Vector2.new(1, 0),
			ThemeTag = {
				ImageColor3 = "Text",
			},
			ImageTransparency = 0.4,
		}, {
			New("TextButton", {
				Size = UDim2.new(1, 8, 1, 8),
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Text = "",
			}),
		})
	end

	local Duration = Creator.NewRoundFrame(NotificationModule.UICorner, "Squircle", {
		Size = UDim2.new(0, 0, 1, 0),
		ThemeTag = {
			ImageTransparency = "NotificationDurationTransparency",
			ImageColor3 = "NotificationDuration",
		},
		--Visible = false,
	})

	local TextContainer = New("Frame", {
		Size = UDim2.new(1, Notification.Icon and -28 - NotificationModule.UIPadding or 0, 1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		AnchorPoint = Vector2.new(1, 0),
		BackgroundTransparency = 1,
		AutomaticSize = "Y",
	}, {
		New("UIPadding", {
			PaddingTop = UDim.new(0, NotificationModule.UIPadding),
			PaddingLeft = UDim.new(0, NotificationModule.UIPadding),
			PaddingRight = UDim.new(0, NotificationModule.UIPadding),
			PaddingBottom = UDim.new(0, NotificationModule.UIPadding),
		}),
		New("TextLabel", {
			AutomaticSize = "Y",
			Size = UDim2.new(1, -30 - NotificationModule.UIPadding, 0, 0),
			TextWrapped = true,
			TextXAlignment = "Left",
			RichText = true,
			BackgroundTransparency = 1,
			TextSize = 18,
			ThemeTag = {
				TextColor3 = "NotificationTitle",
				TextTransparency = "NotificationTitleTransparency",
			},
			Text = Notification.Title,
			FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		}),
		New("UIListLayout", {
			Padding = UDim.new(0, NotificationModule.UIPadding / 3),
		}),
	})

	if Notification.Content then
		New("TextLabel", {
			AutomaticSize = "Y",
			Size = UDim2.new(1, 0, 0, 0),
			TextWrapped = true,
			TextXAlignment = "Left",
			RichText = true,
			BackgroundTransparency = 1,
			--TextTransparency = .4,
			TextSize = 15,
			ThemeTag = {
				TextColor3 = "NotificationContent",
				TextTransparency = "NotificationContentTransparency",
			},
			Text = Notification.Content,
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
			Parent = TextContainer,
		})
	end

	local Main = Creator.NewRoundFrame(NotificationModule.UICorner, "Squircle", {
		Size = UDim2.new(1, 0, 0, 0),
		Position = UDim2.new(2, 0, 1, 0),
		AnchorPoint = Vector2.new(0, 1),
		AutomaticSize = "Y",
		ImageTransparency = 0,
		ThemeTag = {
			ImageColor3 = "Notification",
		},
		--ZIndex = 20
	}, {
		Creator.NewRoundFrame(NotificationModule.UICorner, "Squircle", {
			Size = UDim2.new(1, 0, 1, 0),
			ThemeTag = {
				ImageColor3 = "Notification2",
				ImageTransparency = "Notification2Transparency",
			},
		}),
		New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Name = "DurationFrame",
		}, {
			--[[Creator.NewRoundFrame(NotificationModule.UICorner, "SquircleOutline", {
				Size = UDim2.new(1, 0, 1, 0),
				ImageTransparency = 0.8,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
			}),]]
			New("Frame", {
				Size = UDim2.new(1, 0, 1, 0), -- 0,0,1,0
				BackgroundTransparency = 1,
				ClipsDescendants = true,
			}, {
				Duration,
			}),

			-- New("UICorner", {
			--     CornerRadius = UDim.new(0,NotificationModule.UICorner),
			-- })
		}),
		New("ImageLabel", {
			Name = "Background",
			Image = Notification.Background,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			ScaleType = "Crop",
			ImageTransparency = Notification.BackgroundImageTransparency,
			--ZIndex = 19,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, NotificationModule.UICorner),
			}),
		}),

		New("UICorner", {CornerRadius = UDim.new(0, NotificationModule.UICorner)}),
		New("UIStroke", {Color = Color3.new(1,1,1), Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}),
		TextContainer,
		Icon,
		CloseButton,
	})

	-- The original full-card duration overlay remains available for legacy calls.
	local ProgressFill
	local DurationTween
	if Notification.ProgressBar then
		Main.DurationFrame.Visible = false
		-- Clip a full-size native squircle to its bottom edge, then animate width.
		local Track = New("Frame", {
			Name = "ProgressBar",
			Parent = Main,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			Size = UDim2.new(1, 0, 0, Notification.ProgressBarHeight),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 5,
		})
		ProgressFill = New("Frame", {
			Name = "Fill",
			Parent = Track,
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 6,
		})
		local Edge = Creator.NewRoundFrame(NotificationModule.UICorner, "Squircle", {
			Parent = ProgressFill,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			Size = UDim2.new(0, 0, 0, 0),
			ImageColor3 = Notification.ProgressBarColor,
			ImageTransparency = 0,
			ZIndex = 7,
		})
		local function UpdateEdgeSize()
			local Scale = Creator.UIScale or 1
			if Scale <= 0 then Scale = 1 end
			Edge.Size = UDim2.fromOffset(Main.AbsoluteSize.X / Scale, Main.AbsoluteSize.Y / Scale)
		end
		Main:GetPropertyChangedSignal("AbsoluteSize"):Connect(UpdateEdgeSize)
		UpdateEdgeSize()
	end

	local MainContainer = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		Parent = Config.Holder,
	}, {
		Main,
	})

	function Notification:Close()
		if not Notification.Closed then
			Notification.Closed = true
			NotificationModule.Notifications[Index] = nil
			if DurationTween then
				DurationTween:Cancel()
				DurationTween = nil
			end
			Tween(
				MainContainer,
				0.45,
				{ Size = UDim2.new(1, 0, 0, -8) },
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.Out
			):Play()
			Tween(Main, 0.55, { Position = UDim2.new(2, 0, 1, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			task.wait(0.45)
			MainContainer:Destroy()
		end
	end

	task.spawn(function()
		task.wait()
		if Notification.Closed or not MainContainer.Parent then return end
		Tween(
			MainContainer,
			0.45,
			{ Size = UDim2.new(1, 0, 0, Main.AbsoluteSize.Y) },
			Enum.EasingStyle.Quint,
			Enum.EasingDirection.Out
		):Play()
		Tween(Main, 0.45, { Position = UDim2.new(0, 0, 1, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
		if Notification.Duration then
			if not ProgressFill then
				Duration.Size = UDim2.new(0, Main.DurationFrame.AbsoluteSize.X, 1, 0)
			end
			DurationTween = Tween(
				ProgressFill or Main.DurationFrame.Frame,
				Notification.Duration,
				{ Size = UDim2.new(0, 0, 1, 0) },
				Enum.EasingStyle.Linear,
				Enum.EasingDirection.InOut
			)
			DurationTween:Play()
			task.wait(Notification.Duration)
			if not Notification.Closed and MainContainer.Parent then Notification:Close() end
		end
	end)

	if CloseButton then
		Creator.AddSignal(CloseButton.TextButton.MouseButton1Click, function()
			Notification:Close()
		end)
	end

	--Tween():Play()
	return Notification
end

return NotificationModule
