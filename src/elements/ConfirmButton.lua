local Creator = require("../modules/Creator")
local Input = game:GetService("UserInputService")
local Run = game:GetService("RunService")
local New = Creator.New

return function(Mode)
    local Element = {}
    function Element:New(C)
        local Swipe = Mode == "SwipeButton"
        local S = {__type = Mode, Title = C.Title or (Swipe and "Swipe to Confirm" or "Hold to Confirm"), Locked = C.Locked == true}
        local Duration = math.clamp(tonumber(C.Duration) or 2, 0.2, 30)
        local Accent = C.Color or Color3.fromRGB(255,255,255)
        local Root = New("Frame", {Parent=C.Parent, Size=UDim2.new(1,0,0,48), LayoutOrder=C.Index, BackgroundColor3=Color3.fromRGB(23,23,23), BorderSizePixel=0, ClipsDescendants=true})
        S.ElementFrame = Root
        New("UICorner",{Parent=Root,CornerRadius=UDim.new(0,8)})
        New("UIStroke",{Parent=Root,Color=Color3.fromRGB(51,51,51),Thickness=1})
        local Fill=New("Frame",{Parent=Root,Position=UDim2.fromOffset(6,6),Size=UDim2.fromOffset(0,36),BackgroundColor3=Accent,BackgroundTransparency=.78,BorderSizePixel=0,Visible=false})
        New("UICorner",{Parent=Fill,CornerRadius=UDim.new(0,6)})
        local Label=New("TextLabel",{Parent=Root,Size=UDim2.new(1,Swipe and -88 or -16,1,0),Position=UDim2.fromOffset(Swipe and 44 or 8,0),BackgroundTransparency=1,Text=S.Title,TextColor3=Color3.new(1,1,1),TextSize=14,FontFace=Font.new(Creator.Font,Enum.FontWeight.SemiBold),TextTruncate=Enum.TextTruncate.AtEnd})
        local Target=New("TextButton",{Parent=Root,Size=Swipe and UDim2.fromOffset(36,36) or UDim2.fromScale(1,1),Position=Swipe and UDim2.fromOffset(6,6) or UDim2.fromOffset(0,0),BackgroundColor3=Accent,BackgroundTransparency=Swipe and 0 or 1,Text="",AutoButtonColor=false,ZIndex=3})
        New("UICorner",{Parent=Target,CornerRadius=UDim.new(0,6)})
        local D=Creator.Icon(C.Icon or (Swipe and "chevrons-right" or "fingerprint"))
        if D and D[2] then
            New("ImageLabel",{Parent=Swipe and Target or Root,Size=UDim2.fromOffset(16,16),Position=Swipe and UDim2.fromScale(.5,.5) or UDim2.new(0,16,.5,0),AnchorPoint=Vector2.new(.5,.5),BackgroundTransparency=1,Image=D[1],ImageRectSize=D[2].ImageRectSize,ImageRectOffset=D[2].ImageRectPosition,ImageColor3=Swipe and Color3.new(0,0,0) or Color3.new(1,1,1),ZIndex=4})
        end
        local Active, Started, Origin, Progress, Dead, Busy = nil,0,0,0,false,false
        local Connections={}
        local function Connect(Signal,Fn)
            Connections[#Connections+1]=Signal:Connect(Fn)
        end
        local function Render(P)
            Progress=math.clamp(P,0,1)
            Fill.Visible=Progress>0
            Fill.Size=UDim2.new(Progress,-12*Progress,0,36)
            if Swipe then
                Target.Position=UDim2.new(Progress,6-48*Progress,0,6)
            end
        end
        local function Reset()
            Active=nil
            Render(0)
            Label.Text=S.Title
        end
        local function Complete()
            if Busy or S.Locked or Dead then return end
            Busy=true
            Active=nil
            Render(1)
            Label.Text=C.ConfirmedTitle or "Confirmed"
            task.spawn(function() if C.Callback then Creator.SafeCallback(C.Callback) end end)
            task.delay(.65,function()
                if Dead then return end
                Busy=false
                Reset()
            end)
        end
        Connect(Target.InputBegan,function(I)
            if Dead or Busy or S.Locked or Active then return end
            if I.UserInputType~=Enum.UserInputType.Touch and I.UserInputType~=Enum.UserInputType.MouseButton1 then return end
            Active=I
            Started=os.clock()
            Origin=I.Position.X
        end)
        Connect(Input.InputChanged,function(I)
            if not Swipe or not Active then return end
            if I~=Active and not (Active.UserInputType==Enum.UserInputType.MouseButton1 and I.UserInputType==Enum.UserInputType.MouseMovement) then return end
            local Travel=math.max(1,Root.AbsoluteSize.X-Target.AbsoluteSize.X*48/36)
            Render((I.Position.X-Origin)/Travel)
            if Progress>=.98 then Complete() end
        end)
        Connect(Input.InputEnded,function(I)
            if Active and (I==Active or (Active.UserInputType==Enum.UserInputType.MouseButton1 and I.UserInputType==Enum.UserInputType.MouseButton1)) then Reset() end
        end)
        Connect(Input.WindowFocusReleased,function() if Active then Reset() end end)
        Connect(Run.Heartbeat,function()
            if not Active then return end
            if S.Locked or not Root.Visible or not Root:IsDescendantOf(game) or Active.UserInputState==Enum.UserInputState.Cancel then Reset(); return end
            if not Swipe then
                Render((os.clock()-Started)/Duration)
                if Progress>=1 then Complete() end
            end
        end)
        function S:Lock() self.Locked=true; Reset(); Label.TextTransparency=.5 end
        function S:Unlock() self.Locked=false; Label.TextTransparency=0 end
        function S:SetTitle(T) self.Title=tostring(T); Label.Text=self.Title end
        function S:Destroy() Root:Destroy() end
        Connect(Root.Destroying,function()
            Dead=true
            Active=nil
            for _,Connection in ipairs(Connections) do Connection:Disconnect() end
        end)
        if S.Locked then S:Lock() end
        return S.__type,S
    end
    return Element
end
