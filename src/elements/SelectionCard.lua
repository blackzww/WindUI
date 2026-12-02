local Creator = require("../modules/Creator")
local New = Creator.New
local Element = {}
local function color(v, fallback)
    if typeof(v) == "Color3" then return v end
    if type(v) == "string" then local ok,c = pcall(Color3.fromHex,v); if ok then return c end end
    return fallback
end
local function copy(t) local r={} for k,v in pairs(t or {}) do r[k]=v end return r end
local function number(v,d,lo,hi) return math.clamp(tonumber(v) or d,lo,hi) end
function Element:New(C)
    local S={__type="SelectionCard",Title=C.Title or "Selection",Options={},Value=nil}
    local multi=C.Multi==true; local required=C.Required~=false
    local limit=multi and math.floor(number(C.MaxSelections,0,0,10000)) or 1
    local selected,views,connections={}, {}, {}
    local dead=false; local gap=number(C.Gap,8,0,40); local pad=number(C.Padding,12,0,40)
    local height=number(C.MinHeight,110,30,500); local columns=math.floor(number(C.Columns,2,1,12))
    local white=Color3.new(1,1,1); local bg=color(C.BackgroundColor,Color3.fromHex("#0D0D0D"))
    local normal=color(C.OutlineColor,white); local opacity=number(C.OutlineOpacity,.45,0,1)
    local animated=C.Animations==true; local duration=number(C.AnimationDuration,.1,0,2)
    local root=New("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,Parent=C.Parent,LayoutOrder=C.Index or 0})
    S.ElementFrame=root
    local function connect(signal,fn) local c=signal:Connect(fn); table.insert(connections,c); return c end
    local function label(parent,text,size,order,custom,tag,weight)
        local p={Parent=parent,BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,Text=tostring(text),TextSize=size,FontFace=Font.new(Creator.Font,weight or Enum.FontWeight.Medium),LayoutOrder=order}
        if custom then p.TextColor3=custom else p.ThemeTag={TextColor3=tag or "Text"} end
        return New("TextLabel",p)
    end
    New("UIListLayout",{Parent=root,SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,gap)})
    local title=label(root,S.Title,12,0,nil,"Text"); title.Visible=C.Title~=nil
    local grid=New("Frame",{Parent=root,BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),LayoutOrder=1})
    local function find(v) for _,o in ipairs(S.Options) do if o.Value==v then return o end end end
    local function eligible(o) return o and not o.Disabled and o.Visible~=false end
    local function normalize(input)
        local out,seen={},{}; local list=type(input)=="table" and input or {input}
        for _,v in ipairs(list) do if eligible(find(v)) and not seen[v] and (limit==0 or #out<limit) then out[#out+1]=v; seen[v]=true end end
        if required and #out==0 then for _,o in ipairs(S.Options) do if eligible(o) then out[1]=o.Value; break end end end
        return out
    end
    local function contains(t,v) for _,x in ipairs(t) do if x==v then return true end end return false end
    local function value() return multi and copy(selected) or selected[1] end
    local function icon(parent,name,size,c)
        local d=Creator.Icon(name); local rect=d[2] or {}
        return New("ImageLabel",{Parent=parent,BackgroundTransparency=1,Size=UDim2.fromOffset(size,size),Image=d[1] or "",ImageRectOffset=rect.ImageRectPosition or Vector2.zero,ImageRectSize=rect.ImageRectSize or Vector2.zero,ImageColor3=c})
    end
    local function update()
        for v,w in pairs(views) do
            local on=contains(selected,v); local o=find(v); local accent=color(o.SelectedColor,color(o.IconColor,white))
            if w.tween then w.tween:Cancel(); w.tween=nil end
            local target={Color=on and accent or color(o.OutlineColor,normal),Transparency=on and 0 or 1-number(o.OutlineOpacity,opacity,0,1)}
            if animated and C.AnimateBorder==true then w.tween=Creator.Tween(w.stroke,duration,target,Enum.EasingStyle.Linear); w.tween:Play() else for k,x in pairs(target) do w.stroke[k]=x end end
            local d=Creator.Icon(o.Disabled and "lock" or on and "circle-check" or "circle"); w.check.Image=d[1]; w.check.ImageRectOffset=d[2].ImageRectPosition; w.check.ImageRectSize=d[2].ImageRectSize; w.check.ImageColor3=on and accent or Color3.fromHex("#555555")
            w.hit.Active=eligible(o); w.hit.Selectable=eligible(o); w.button.Visible=o.Visible~=false; w.button.GroupTransparency=o.Disabled and .45 or 0
        end
    end
    local function apply(input,silent)
        if dead then return false end
        local old=selected; selected=normalize(input); S.Value=value(); update()
        local changed=#old~=#selected; if not changed then for i,v in ipairs(old) do if selected[i]~=v then changed=true; break end end end
        if changed and not silent then
            local snapshot=copy(selected)
            for _,o in ipairs(copy(S.Options)) do if contains(old,o.Value)~=contains(snapshot,o.Value) then Creator.SafeCallback(o.Callback,contains(snapshot,o.Value),o.Value) end end
            Creator.SafeCallback(C.Callback,multi and snapshot or snapshot[1])
        end
        return changed
    end
    local function layout()
        if dead then return end
        local scale=tonumber(C.UIScale) or 1; if scale<=0 then scale=1 end
        local width=grid.AbsoluteSize.X/scale; if width<=0 then return end
        local n=columns; if C.Responsive~=false then n=math.max(1,math.min(n,math.floor((width+gap)/(number(C.MinCardWidth,110,40,500)+gap)))) end
        local w=math.max(1,(width-gap*(n-1))/n); local x,y,rowH=0,0,0; local i=0; local row={}
        local function finishRow() for _,b in ipairs(row) do b.Size=UDim2.fromOffset(w,rowH) end; row={} end
        for _,o in ipairs(S.Options) do local view=views[o.Value]; if view and o.Visible~=false then
            if i>0 and i%n==0 then finishRow(); y=y+rowH+gap; rowH=0; x=0 end
            local h=math.max(height,view.content.AbsoluteSize.Y/scale+pad*2)
            row[#row+1]=view.button; view.button.Position=UDim2.fromOffset(x,y); rowH=math.max(rowH,h); x=x+w+gap; i=i+1
        end end
        finishRow()
        local target=UDim2.new(1,0,0,i>0 and y+rowH or 0); if grid.Size~=target then grid.Size=target end
    end
    local function cleanup(instance)
        for _,obj in ipairs(instance:GetDescendants()) do Creator.Objects[obj]=nil; for i=#Creator.FontObjects,1,-1 do if Creator.FontObjects[i]==obj then table.remove(Creator.FontObjects,i) end end end
        Creator.Objects[instance]=nil
    end
    local function rebuild()
        for _,w in pairs(views) do if w.tween then w.tween:Cancel() end; for _,c in ipairs(w.connections) do c:Disconnect() end; cleanup(w.button); w.button:Destroy() end; views={}
        for _,o in ipairs(S.Options) do
            local accent=color(o.IconColor,white); local base=color(o.BackgroundColor,bg)
            local b=New("CanvasGroup",{Parent=grid,BackgroundColor3=base,BorderSizePixel=0,ClipsDescendants=true,Size=UDim2.fromOffset(100,height)})
            New("UICorner",{Parent=b,CornerRadius=UDim.new(0,number(o.Radius or C.Radius,10,0,40))})
            local stroke=New("UIStroke",{Parent=b,Thickness=number(o.OutlineThickness or C.OutlineThickness,1,0,6),Color=normal,Transparency=1-opacity})
            if typeof(o.Gradient)=="ColorSequence" then New("UIGradient",{Parent=b,Color=o.Gradient,Rotation=tonumber(o.GradientRotation) or 0}) end
            local content=New("Frame",{Parent=b,BackgroundTransparency=1,Position=UDim2.fromOffset(pad,pad),Size=UDim2.new(1,-pad*2,0,0),AutomaticSize=Enum.AutomaticSize.Y})
            New("UIListLayout",{Parent=content,SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,4)})
            local size=number(o.IconSize or C.IconSize,26,8,64)
            local tileSize=number(o.IconBackgroundSize or C.IconBackgroundSize,36,8,100)
            local showTile=o.IconBackground~=false and C.IconBackground~=false
            local topHeight=o.Image and math.max(size,tileSize) or (showTile and math.max(size,tileSize) or size)
            local top=New("Frame",{Parent=content,BackgroundTransparency=1,Size=UDim2.new(1,0,0,topHeight),LayoutOrder=0})
            if o.Image then local asset=tostring(o.Image); if asset:match("^%d+$") then asset="rbxassetid://"..asset end; New("ImageLabel",{Parent=top,BackgroundTransparency=1,Size=UDim2.new(1,-20,1,0),Image=asset,ScaleType=Enum.ScaleType.Fit}) elseif o.Icon then
                local holder=top
                if showTile then
                    holder=New("Frame",{Parent=top,BackgroundColor3=color(o.IconBackgroundColor or C.IconBackgroundColor,accent),BackgroundTransparency=1-number(o.IconBackgroundOpacity or C.IconBackgroundOpacity,.07,0,1),Size=UDim2.fromOffset(topHeight,topHeight),BorderSizePixel=0})
                    New("UICorner",{Parent=holder,CornerRadius=UDim.new(0,number(o.IconBackgroundRadius or C.IconBackgroundRadius,8,0,40))})
                end
                local image=icon(holder,o.Icon,size,accent)
                if showTile then image.AnchorPoint=Vector2.new(.5,.5); image.Position=UDim2.fromScale(.5,.5) end
            end
            local check=icon(top,"circle",number(o.CheckSize or C.CheckSize,16,8,32),white); check.AnchorPoint=Vector2.new(1,0); check.Position=UDim2.fromScale(1,0)
            label(content,o.Title or o.Value,number(o.TitleSize or C.TitleSize,13,8,32),1,color(o.TitleColor,nil),"Text",Enum.FontWeight.SemiBold)
            if o.Desc then label(content,o.Desc,number(o.DescSize or C.DescSize,10,8,24),2,color(o.DescColor,nil),"Placeholder") end
            local hit=New("TextButton",{Parent=b,BackgroundTransparency=1,Text="",Size=UDim2.fromScale(1,1),AutoButtonColor=false,ZIndex=5})
            local scale=New("UIScale",{Parent=content,Scale=1})
            local w={hit=hit,button=b,stroke=stroke,check=check,content=content,connections={}}; views[o.Value]=w
            local function on(signal,fn) table.insert(w.connections,signal:Connect(fn)) end
            on(hit.Activated,function() if not eligible(o) then return end; if contains(selected,o.Value) then S:Deselect(o.Value) else S:Select(o.Value) end end)
            on(content:GetPropertyChangedSignal("AbsoluteSize"),layout)
            local tip
            if o.Tooltip then tip=label(b,o.Tooltip,10,10,nil,"Text"); tip.BackgroundTransparency=0; tip.BackgroundColor3=Color3.fromHex("#242424"); tip.ZIndex=6; tip.AnchorPoint=Vector2.new(0,1); tip.Position=UDim2.fromScale(0,1); tip.Visible=false end
            on(hit.MouseEnter,function() if eligible(o) then if tip then tip.Visible=true end; if animated and C.Hover~="none" then b.BackgroundColor3=base:Lerp(white,.05) end end end)
            on(hit.MouseLeave,function() if tip then tip.Visible=false end; b.BackgroundColor3=base; scale.Scale=1 end)
            on(hit.InputBegan,function(input) if eligible(o) and (input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1) then if animated and C.Touch~="none" then scale.Scale=.97 end; if tip then tip.Visible=true end end end)
            on(hit.InputEnded,function() scale.Scale=1; if tip then tip.Visible=false end end)
        end
        update(); layout(); task.defer(layout)
    end
    local function options(list)
        local out,seen={},{}; for _,o in ipairs(list or {}) do if type(o)=="table" then local item=copy(o); local v=item.Value or item.Title; if (type(v)=="string" or type(v)=="number") and not seen[v] then item.Value=v; seen[v]=true; out[#out+1]=item end end end; return out
    end
    function S:GetSelected() return value() end
    function S:SetSelected(v,silent) return apply(v,silent) end
    S.Set=S.SetSelected
    function S:Select(v) if not eligible(find(v)) or contains(selected,v) then return false end; local next=multi and copy(selected) or {}; if limit>0 and #next>=limit then return false end; next[#next+1]=v; return apply(next) end
    function S:Deselect(v) if required and #selected==1 then return false end; local next={}; for _,x in ipairs(selected) do if x~=v then next[#next+1]=x end end; return apply(next) end
    function S:Clear() if required then return false end; return apply({}) end
    function S:Refresh(list) if dead then return false end; S.Options=options(list or S.Options); rebuild(); apply(selected); return true end
    function S:Add(o) local list=copy(S.Options); list[#list+1]=o; return self:Refresh(list) end
    function S:Remove(v) local list={}; for _,o in ipairs(S.Options) do if o.Value~=v then list[#list+1]=o end end; return self:Refresh(list) end
    function S:Update(v,props) local o=find(v); if not o then return false end; for k,x in pairs(props) do if k~="Value" then o[k]=x end end; return self:Refresh() end
    function S:Lock(v) return self:Update(v,{Disabled=true}) end
    function S:Unlock(v) return self:Update(v,{Disabled=false}) end
    function S:SetVisible(v,visible) return self:Update(v,{Visible=visible==true}) end
    function S:SetTitle(v) title.Text=tostring(v); title.Visible=true; self.Title=v end
    function S:Destroy() if not dead then root:Destroy() end end
    connect(root.Destroying,function() dead=true; for _,c in ipairs(connections) do c:Disconnect() end; for _,w in pairs(views) do if w.tween then w.tween:Cancel() end; for _,c in ipairs(w.connections) do c:Disconnect() end end; cleanup(root) end)
    connect(grid:GetPropertyChangedSignal("AbsoluteSize"),layout)
    S.Options=options(C.Options); selected=normalize(C.Default); S.Value=value(); rebuild()
    return S.__type,S
end
return Element
