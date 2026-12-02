local Creator = require('../modules/Creator')
local New = Creator.New
local Element = {}
function Element:New(C)
    local S = {__type='StatCard', Cards={}}
    local root = New('Frame',{Parent=C.Parent,BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=C.Index})
    S.ElementFrame=root
    local gap=C.Gap or 8
    New('UIListLayout',{Parent=root,Padding=UDim.new(0,gap),SortOrder=Enum.SortOrder.LayoutOrder})
    local function label(parent,text,size,order,color)
        return New('TextLabel',{Parent=parent,BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,Text=tostring(text or ''),TextSize=size,LayoutOrder=order,FontFace=Font.new(Creator.Font,Enum.FontWeight.Medium),TextColor3=color or Color3.new(1,1,1)})
    end
    if C.Title then label(root,C.Title,13,0) end
    local grid=New('Frame',{Parent=root,BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),LayoutOrder=1})
    local cols=math.max(1,math.floor(C.Columns or 2)); local h=C.MinHeight or 89; local pad=C.Padding or 8
    local layout=New('UIGridLayout',{Parent=grid,CellPadding=UDim2.fromOffset(gap,gap),FillDirectionMaxCells=cols,SortOrder=Enum.SortOrder.LayoutOrder})
    local function resize()
        local n=math.max(1,math.min(cols,math.floor((grid.AbsoluteSize.X+gap)/(120+gap))))
        layout.FillDirectionMaxCells=n; layout.CellSize=UDim2.new(1/n,-gap*(n-1)/n,0,h)
        grid.Size=UDim2.new(1,0,0,math.ceil(#(C.Cards or {})/n)*(h+gap)-(#(C.Cards or {})>0 and gap or 0))
    end
    for i,o in ipairs(C.Cards or {}) do
        local card=New('Frame',{Parent=grid,BackgroundColor3=o.BackgroundColor or Color3.fromHex('#0D0D0D'),BorderSizePixel=0,LayoutOrder=i})
        New('UICorner',{Parent=card,CornerRadius=UDim.new(0,C.Radius or 8)})
        New('UIStroke',{Parent=card,Color=Color3.new(1,1,1),Transparency=1-(C.OutlineOpacity or .45),Thickness=1})
        local offset=0; local image
        if o.Icon then local d=Creator.Icon(o.Icon); image=New('ImageLabel',{Parent=card,BackgroundTransparency=1,Position=UDim2.new(0,pad,.5,-10),Size=UDim2.fromOffset(20,20),Image=d[1],ImageRectOffset=d[2].ImageRectPosition,ImageRectSize=d[2].ImageRectSize,ImageColor3=o.IconColor or Color3.new(1,1,1)}); offset=28 end
        local body=New('Frame',{Parent=card,BackgroundTransparency=1,Position=UDim2.new(0,pad+offset,.5,0),AnchorPoint=Vector2.new(0,.5),Size=UDim2.new(1,-2*pad-offset,0,0),AutomaticSize=Enum.AutomaticSize.Y})
        New('UIListLayout',{Parent=body,Padding=UDim.new(0,2),SortOrder=Enum.SortOrder.LayoutOrder})
        local title=label(body,o.Title,11,1,Color3.fromHex('#AAAAAA')); local val=label(body,o.Value,C.ValueSize or 24,2,o.ValueColor or o.IconColor); local desc=label(body,o.Desc,10,3,Color3.fromHex('#999999')); desc.Visible=o.Desc~=nil
        local bar=New('Frame',{Parent=body,BackgroundColor3=Color3.fromHex('#262626'),BorderSizePixel=0,Size=UDim2.new(1,0,0,3),LayoutOrder=4,Visible=o.Progress~=nil})
        local fill=New('Frame',{Parent=bar,BackgroundColor3=o.ValueColor or o.IconColor or Color3.new(1,1,1),BorderSizePixel=0,Size=UDim2.new(math.clamp(o.Progress or 0,0,1),0,1,0)})
        S.Cards[o.Id or o.Title]={Value=val,Desc=desc,Icon=image,Title=title,Bar=bar,Fill=fill}
    end
    function S:SetValue(id,v) local c=self.Cards[id]; if c then c.Value.Text=tostring(v); return true end return false end
    function S:SetColor(id,v) local c=self.Cards[id]; if c then c.Value.TextColor3=v; c.Fill.BackgroundColor3=v; return true end return false end
    function S:SetDesc(id,v) local c=self.Cards[id]; if c then c.Desc.Text=tostring(v or ''); c.Desc.Visible=v~=nil; return true end return false end
    function S:SetIcon(id,v) local c=self.Cards[id]; if c and c.Icon then local d=Creator.Icon(v); c.Icon.Image=d[1]; c.Icon.ImageRectOffset=d[2].ImageRectPosition; c.Icon.ImageRectSize=d[2].ImageRectSize; return true end return false end
    function S:SetProgress(id,v) local c=self.Cards[id]; if c then c.Bar.Visible=v~=nil; c.Fill.Size=UDim2.new(math.clamp(v or 0,0,1),0,1,0); return true end return false end
    grid:GetPropertyChangedSignal('AbsoluteSize'):Connect(resize); resize()
    function S:Destroy() root:Destroy() end
    return S.__type,S
end
return Element
