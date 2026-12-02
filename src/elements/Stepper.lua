local Creator=require('../modules/Creator')
local New=Creator.New
local Input=game:GetService('UserInputService')
local Element={}
local function finite(v) return type(v)=='number' and v==v and math.abs(v)<math.huge end
function Element:New(C)
    local S={__type='Stepper',Locked=C.Locked==true}
    local lo,hi=C.Min or 0,C.Max or 100; local step=C.Step or 1
    assert(finite(lo) and finite(hi) and lo<=hi and finite(step) and step>0,'invalid Stepper range')
    local default=finite(C.Value) and C.Value or lo
    local root=New('Frame',{Parent=C.Parent,BackgroundColor3=Color3.fromHex('#0D0D0D'),BorderSizePixel=0,Size=UDim2.new(1,0,0,C.MinHeight or 60),LayoutOrder=C.Index})
    S.ElementFrame=root
    New('UICorner',{Parent=root,CornerRadius=UDim.new(0,C.Radius or 8)})
    New('UIStroke',{Parent=root,Color=Color3.new(1,1,1),Transparency=1-(C.OutlineOpacity or .45),Thickness=1})
    local size=C.ButtonSize or 20; local reset=C.ShowReset~=false; local width=size*(reset and 3 or 2)+54+12
    local offset=8
    if C.Icon then local d=Creator.Icon(C.Icon); New('ImageLabel',{Parent=root,BackgroundTransparency=1,Position=UDim2.new(0,8,.5,-10),Size=UDim2.fromOffset(20,20),Image=d[1],ImageRectOffset=d[2].ImageRectPosition,ImageRectSize=d[2].ImageRectSize,ImageColor3=Color3.new(1,1,1)}); offset=36 end
    local body=New('Frame',{Parent=root,BackgroundTransparency=1,Position=UDim2.new(0,offset,.5,0),AnchorPoint=Vector2.new(0,.5),Size=UDim2.new(1,-offset-width-12,0,0),AutomaticSize=Enum.AutomaticSize.Y})
    New('UIListLayout',{Parent=body,SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,3)})
    local function label(t,s,c,i) New('TextLabel',{Parent=body,BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,Text=t,TextSize=s,TextColor3=c,LayoutOrder=i,FontFace=Font.new(Creator.Font)}) end
    label(C.Title or 'Stepper',13,Color3.new(1,1,1),1); if C.Desc then label(C.Desc,10,Color3.fromHex('#999999'),2) end
    local controls=New('Frame',{Parent=root,BackgroundTransparency=1,Position=UDim2.new(1,-8,.5,0),AnchorPoint=Vector2.new(1,.5),Size=UDim2.fromOffset(width,math.max(size,26))})
    New('UIListLayout',{Parent=controls,FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center,HorizontalAlignment=Enum.HorizontalAlignment.Right,Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder})
    local function button(t,i) return New('TextButton',{Parent=controls,BackgroundTransparency=1,Size=UDim2.fromOffset(size,math.max(size,26)),Text=t,TextSize=18,TextColor3=Color3.new(1,1,1),LayoutOrder=i,FontFace=Font.new(Creator.Font)}) end
    local r=reset and button('↺',0); local minus=button('−',1)
    local box=New('TextBox',{Parent=controls,BackgroundColor3=Color3.fromHex('#1F1F1F'),BorderSizePixel=0,Size=UDim2.fromOffset(46,26),Text='',TextSize=12,TextColor3=Color3.new(1,1,1),LayoutOrder=2,ClearTextOnFocus=false,TextEditable=C.Editable~=false,FontFace=Font.new(Creator.Font)})
    New('UICorner',{Parent=box,CornerRadius=UDim.new(0,5)})
    local plus=button('+',3); local dead=false; local held; local connections={}
    local function connect(signal,fn) local c=signal:Connect(fn); connections[#connections+1]=c end
    local function render() box.Text=string.format('%.10g',S.Value); box.TextEditable=not S.Locked and C.Editable~=false; minus.TextTransparency=(S.Locked or (not C.Wrap and S.Value<=lo)) and .6 or 0; plus.TextTransparency=(S.Locked or (not C.Wrap and S.Value>=hi)) and .6 or 0 end
    function S:Set(v,silent) if dead or not finite(v) then return false end; v=math.clamp(v,lo,hi); local changed=v~=self.Value; self.Value=v; render(); if changed and not silent then Creator.SafeCallback(C.Callback,v) end; return true end
    function S:Get() return self.Value end
    local function move(d) if S.Locked then return end; local v=S.Value+d*step; if C.Wrap then if v>hi then v=lo elseif v<lo then v=hi end end; S:Set(tonumber(string.format('%.12g',v))) end
    function S:Increment() move(1) end
    function S:Decrement() move(-1) end
    function S:Reset() if not self.Locked then self:Set(default) end end
    function S:SetRange(a,b) if not finite(a) or not finite(b) or a>b then return false end; lo,hi=a,b; return self:Set(self.Value) end
    function S:SetStep(v) if not finite(v) or v<=0 then return false end; step=v; return true end
    function S:Lock() self.Locked=true; held=nil; render() end
    function S:Unlock() self.Locked=false; render() end
    local function bind(b,d)
        connect(b.InputBegan,function(i) if S.Locked or held or (i.UserInputType~=Enum.UserInputType.Touch and i.UserInputType~=Enum.UserInputType.MouseButton1) then return end; held=i; move(d); if C.HoldToRepeat~=false then task.spawn(function() task.wait(.4); while not dead and held==i and not S.Locked do move(d); task.wait(.1) end end) end end)
    end
    bind(minus,-1); bind(plus,1)
    connect(Input.InputEnded,function(i) if held==i then held=nil end end)
    connect(Input.WindowFocusReleased,function() held=nil end)
    connect(box.FocusLost,function() if not S.Locked then S:Set(tonumber(box.Text)) end; render() end)
    if r then connect(r.Activated,function() S:Reset() end) end
    connect(root.Destroying,function() dead=true; held=nil; for _,c in ipairs(connections) do c:Disconnect() end end)
    function S:Destroy() root:Destroy() end
    S:Set(default,true); return S.__type,S
end
return Element
