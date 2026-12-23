local Creator = require("../modules/Creator")
local New = Creator.New

local Element = {}

local CreateButton = require("../components/ui/Button").New

function Element:New(ElementConfig)
	ElementConfig.Hover = false
	ElementConfig.TextOffset = 0
	ElementConfig.ParentConfig = ElementConfig
	ElementConfig.IsButtons = ElementConfig.Buttons and #ElementConfig.Buttons > 0 and true or false

	local ParagraphModule = {
		__type = "Paragraph",
		Title = ElementConfig.Title or "Paragraph",
		Desc = ElementConfig.Desc or nil,
		Locked = ElementConfig.Locked or false,
	}
	local Compact = ElementConfig.Colorful == true and not ElementConfig.IsButtons and (not ElementConfig.Thumbnail or ElementConfig.Thumbnail == "") and ElementConfig.Size ~= "Large"
	local Accent
	if Compact then
		local Color = ElementConfig.Color
		local Palette = {
			Red = "#F87171", Green = "#4ADE80", Blue = "#60A5FA", Yellow = "#FBBF24",
			Orange = "#FB923C", Purple = "#C084FC", Pink = "#F472B6", White = "#FFFFFF",
		}
		Accent = typeof(Color) == "Color3" and Color or Color3.fromHex(Palette[Color] or Creator.Colors[Color] or "#60A5FA")
		ElementConfig.Color = Accent:Lerp(Color3.new(0, 0, 0), 0.89)
		ElementConfig.Thumbnail = nil
		ElementConfig.Image = nil
	end
	local Paragraph = require("../components/window/Element")(ElementConfig)
	if Compact then
		local Main = Paragraph.UIElements.Main
		local Title = Paragraph.UIElements.Title
		local Desc = Paragraph.UIElements.Desc
		local Border = Accent:Lerp(Color3.new(0, 0, 0), 0.62)
		Main.ImageTransparency = 0
		Title.TextColor3 = Accent
		Desc.TextColor3 = Color3.fromRGB(176, 176, 176)
		Desc.TextTransparency = 0
		New("UIStroke", {Parent = Main, Color = Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
		New("UICorner", {Parent = Main, CornerRadius = UDim.new(0, 8)})
		local Row = Paragraph.UIElements.Container.TitleFrame
		local TextFrame = Row.TitleFrame
		local Icon = Creator.Icon(ElementConfig.Icon or "info")
		if Icon then
			local IconBox = New("Frame", {
				Parent = Row, Size = UDim2.fromOffset(36, 36), BackgroundColor3 = Border,
				BorderSizePixel = 0, LayoutOrder = -1,
			}, {
				New("UICorner", {CornerRadius = UDim.new(0, 8)}),
				New("ImageLabel", {
					BackgroundTransparency = 1, Size = UDim2.fromOffset(20, 20),
					AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
					Image = Icon[1], ImageRectSize = Icon[2].ImageRectSize,
					ImageRectOffset = Icon[2].ImageRectPosition, ImageColor3 = Accent,
				}),
			})
			Row.UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
			TextFrame.Size = UDim2.new(1, -36 - Paragraph.UIPadding, 0, 0)
		end
		ParagraphModule.Colorful = true
	end

	ParagraphModule.ParagraphFrame = Paragraph
	if ElementConfig.Buttons and #ElementConfig.Buttons > 0 then
		local ButtonsContainer = New("Frame", {
			Size = UDim2.new(1, 0, 0, 38),
			BackgroundTransparency = 1,
			AutomaticSize = "Y",
			Parent = Paragraph.UIElements.Container,
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 10),
				FillDirection = "Vertical",
			}),
		})

		for _, Button in next, ElementConfig.Buttons do
			local ButtonFrame = CreateButton(
				Button.Title,
				Button.Icon,
				Button.Callback,
				Button.Variant or "White",
				ButtonsContainer,
				nil,
				nil,
				ElementConfig.Window.NewElements and 999 or 10
			)
			ButtonFrame.Size = UDim2.new(1, 0, 0, 38)
		end
	end

	return ParagraphModule.__type, ParagraphModule
end

return Element
