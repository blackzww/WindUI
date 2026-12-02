local Creator = require("../modules/Creator")
local New = Creator.New
local Input = game:GetService("UserInputService")
local Element = {}
local picker
local capturedInput
local function normalize(v)
    if typeof(v) == "EnumItem" then v = v.Name end
    if v == nil or v == "None" then return "None" end
    local ok, code = pcall(function() return Enum.KeyCode[v] end)
    if ok and code and code ~= Enum.KeyCode.Unknown and code ~= Enum.KeyCode.Escape then return code.Name end
end
function Element:New(Config)
    local K = type(Config.Keybind) == "table" and Config.Keybind or {}
    local T = {__type="Toggle", Title=Config.Title or "Toggle", Desc=Config.Desc,
        Value=Config.Value == true, Locked=false, UIElements={},
        Key=normalize(K.Default) or "None", Mode=K.Mode == "Hold" and "Hold" or "Toggle"}
    local accent = Config.ActiveColor or Color3.new(1,1,1)
    local white = Color3.new(1,1,1)
    local gray = Color3.fromRGB(119,119,119)
    local mobile = Input.TouchEnabled and not Input.KeyboardEnabled
    local showKey = not mobile
    local width = showKey and 142 or 44
    T.ToggleFrame = require("../components/window/Element")({Title=T.Title, Desc=T.Desc,
        UICorner=Config.Radius or 8, Image=Config.Icon, ImageSize=20, IconThemed=false, Window=Config.Window,
        Parent=Config.Parent, TextOffset=width+8, Hover=false, Tab=Config.Tab,
        Index=Config.Index, ElementTable=T, ParentConfig=Config, Tags=Config.Tags})
    local main = T.ToggleFrame.UIElements.Main
    New("UISizeConstraint", {Parent=main, MinSize=Vector2.new(0, Config.Height or 60)})
    local row = New("Frame", {Parent=main, BackgroundTransparency=1, Size=UDim2.fromOffset(width,26),
        AnchorPoint=Vector2.new(1,.5), Position=UDim2.fromScale(1,.5)})
    local key = New("TextButton", {Parent=row, Visible=showKey, Size=UDim2.fromOffset(90,26),
        BackgroundColor3=Color3.fromRGB(31,31,31), TextColor3=white, TextSize=12,
        FontFace=Font.new(Creator.Font), Text=T.Key, AutoButtonColor=false, TextTruncate=Enum.TextTruncate.AtEnd})
    New("UICorner", {Parent=key, CornerRadius=UDim.new(0,5)})
    if K.Outline ~= false then New("UIStroke", {Parent=key, Color=Color3.fromRGB(85,85,85), ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end
    local switch = New("TextButton", {Parent=row, Size=UDim2.fromOffset(36,20), AnchorPoint=Vector2.new(1,.5),
        Position=UDim2.fromScale(1,.5), Text="", AutoButtonColor=false})
    New("UICorner", {Parent=switch, CornerRadius=UDim.new(1,0)})
    local knob = New("Frame", {Parent=switch, Size=UDim2.fromOffset(14,14), AnchorPoint=Vector2.new(0,.5)})
    New("UICorner", {Parent=knob, CornerRadius=UDim.new(1,0)})
    local held, dead = false, false
    local connections = {}
    local function connect(signal, fn) table.insert(connections, Creator.AddSignal(signal,fn)) end
    local function render()
        switch.BackgroundColor3 = T.Value and accent or Color3.fromRGB(54,54,54)
        knob.BackgroundColor3 = T.Value and Color3.fromRGB(13,13,13) or gray
        knob.Position = UDim2.new(0,T.Value and 19 or 3,.5,0)
        key.Text = picker == T and "..." or T.Key
        local icon
        for _, child in ipairs(T.ToggleFrame.UIElements.Container.TitleFrame:GetChildren()) do
            if child:IsA("Frame") and child.Name ~= "TitleFrame" then icon=child; break end
        end
        if icon then local image = icon:FindFirstChildWhichIsA("ImageLabel",true); if image then image.ImageColor3 = T.Value and accent or gray end end
    end
    function T:Set(v, callback)
        if dead or self.Locked or type(v) ~= "boolean" then return false end
        local changed = self.Value ~= v
        self.Value = v; render()
        if changed and callback ~= false then Creator.SafeCallback(Config.Callback,v) end
        return true
    end
    local function release()
        if held then held=false; T:Set(false) end
    end
    function T:SetKey(v)
        local n=normalize(v); if not n or dead then return false end
        release(); self.Key=n; if picker==self then picker=nil end; render(); return true
    end
    function T:GetKey() return self.Key end
    function T:SetMode(v)
        if v~="Toggle" and v~="Hold" then return false end
        release(); self.Mode=v; return true
    end
    function T:GetMode() return self.Mode end
    function T:Lock()
        release(); self.Locked=true; if picker==self then picker=nil end; render(); self.ToggleFrame:Lock(Config.LockedTitle)
    end
    function T:Unlock() self.Locked=false; self.ToggleFrame:Unlock() end
    connect(key.Activated,function()
        if T.Locked or dead then return end
        if picker and picker~=T then return end
        if picker==T then picker=nil else picker=T end; render()
    end)
    connect(switch.Activated,function() if not held then T:Set(not T.Value) end end)
    connect(Input.InputBegan,function(i,processed)
        if capturedInput==i then return end
        if dead or i.UserInputType~=Enum.UserInputType.Keyboard then return end
        if picker then
            if picker~=T then return end
            capturedInput=i
            task.defer(function() if capturedInput==i then capturedInput=nil end end)
            if i.KeyCode==Enum.KeyCode.Escape then picker=nil; render()
            elseif i.KeyCode==Enum.KeyCode.Backspace then T:SetKey("None")
            else T:SetKey(i.KeyCode) end
            return
        end
        if processed or Input:GetFocusedTextBox() or T.Locked or T.Key=="None" or i.KeyCode.Name~=T.Key then return end
        if T.Mode=="Hold" then if not held then held=true; T:Set(true) end
        else T:Set(not T.Value) end
    end)
    connect(Input.InputEnded,function(i) if i.KeyCode.Name==T.Key then release() end end)
    connect(Input.WindowFocusReleased,function() release(); if picker==T then picker=nil; render() end end)
    connect(main.Destroying,function()
        release(); dead=true; if picker==T then picker=nil end
        for _,c in ipairs(connections) do c:Disconnect() end
    end)
    render(); if Config.Locked then T:Lock() end
    return T.__type,T
end
return Element
