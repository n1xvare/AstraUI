-- Astra UI | Roblox client | optional locally cached artwork
local UIS = game:GetService("UserInputService")
local Tween = game:GetService("TweenService")
local JSON = game:GetService("HttpService")
local rgb, px, dim = Color3.fromRGB, UDim2.fromOffset, UDim2.new
local ink, muted = rgb(241,241,243), rgb(171,173,184)
local base, rail, card, field = rgb(10,9,16), rgb(16,14,24), rgb(7,6,14), rgb(37,34,49)
local edge, dark = rgb(61,57,75), rgb(15,16,19)
local bold = Enum.Font.GothamBold
local function make(class,parent,props)
    local obj = Instance.new(class)
    if obj:IsA("GuiObject") then
        obj.BorderSizePixel = 0
        obj.BackgroundTransparency = 1
    end
    for key,value in pairs(props or {}) do obj[key] = value end
    obj.Parent = parent
    return obj
end
local function round(obj,r)
    make("UICorner",obj,{CornerRadius=UDim.new(0,r or 6)})
    return obj
end
local function box(parent,pos,size,color,r)
    local obj = make("Frame",parent,{Position=pos,Size=size,BackgroundColor3=color,BackgroundTransparency=0})
    if r then round(obj,r) end
    return obj
end
local function label(parent,str,pos,size,fontSize,color,strong)
    return make("TextLabel",parent,{Text=str,Position=pos,Size=size,TextSize=fontSize or 14,
        Font=strong and bold or Enum.Font.Gotham,TextColor3=color or ink,
        TextTruncate=Enum.TextTruncate.AtEnd,TextXAlignment=Enum.TextXAlignment.Left})
end
local function animate(obj,props)
    Tween:Create(obj,TweenInfo.new(.16,Enum.EasingStyle.Quad),props):Play()
end
local function button(parent,str,pos,size,color,fn)
    local b = round(make("TextButton",parent,{Position=pos,Size=size,Text=str,TextSize=13,
        TextColor3=ink,TextTruncate=Enum.TextTruncate.AtEnd,Font=bold,AutoButtonColor=false,BackgroundTransparency=0,BackgroundColor3=color}))
    local glow = round(make("Frame",b,{Size=dim(1,0,1,0),BackgroundColor3=ink}))
    b.MouseEnter:Connect(function() animate(glow,{BackgroundTransparency=.93}) end)
    b.MouseLeave:Connect(function() animate(glow,{BackgroundTransparency=1}) end)
    b.Activated:Connect(fn)
    return b
end
local function line(parent,x,y,w,h,color)
    return box(parent,px(x,y),px(w,h),color or edge)
end
local function outline(obj,color)
    return make("UIStroke",obj,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=color or edge,Thickness=1})
end
local function foreground(c)
    return if c.R*.299+c.G*.587+c.B*.114>.51 then dark else ink
end
local function scrolling(parent,pos,size,axis)
    return make("ScrollingFrame",parent,{Position=pos,Size=size,CanvasSize=px(0,0),
        ScrollingDirection=axis or Enum.ScrollingDirection.Y,ScrollBarThickness=3,
        ScrollBarImageColor3=muted,ScrollBarImageTransparency=.55,ClipsDescendants=true})
end
local function input(parent,hint,pos,size)
    return round(make("TextBox",parent,{Position=pos,Size=size,Text="",PlaceholderText=hint,
        PlaceholderColor3=muted,TextColor3=ink,ClearTextOnFocus=false,Font=Enum.Font.Gotham,
        TextSize=14,BackgroundTransparency=0,BackgroundColor3=field,ClipsDescendants=true}))
end
local function fire(fn,...)
    if fn then task.spawn(function(...)
        local ok,err=pcall(fn,...)
        if not ok then warn("[Astra] "..tostring(err)) end
    end,...) end
end
local function lower(str)
    return string.lower(str):gsub("[\208][\144-\175]",function(c)
        return utf8.char(utf8.codepoint(c)+32)
    end):gsub("Ё","ё")
end
local Astra={Version="2.1"}
-- Artwork is optional. Only the two versioned PNGs are fetched.
local assets={silk="silk-v2.png",lake="lake-v1.png"}
local function fetchAsset(name)
    local file=assets[name]
    local register=getcustomasset or getsynasset
    if not file or type(register)~="function" or type(writefile)~="function" then return end
    local path="AstraUI_"..file
    local sig="\137PNG\r\n\26\n"
    if type(isfile)=="function" and isfile(path) then
        local ok,url=pcall(register,path)
        if ok and url then return url end
    end
    local bytes=game:HttpGet("https://raw.githubusercontent.com/n1xvare/AstraUI/main/assets/"..file)
    assert(bytes:sub(1,8)==sig and #bytes<5000000,"Unexpected image data")
    writefile(path,bytes)
    return register(path)
end

function Astra.new(opts)
    opts=opts or {}
    local parent=opts.Parent
    if not parent and type(gethui)=="function" then
        local ok,res=pcall(gethui)
        if ok then parent=res end
    end
    parent=parent or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    local id="AstraUI_"..(opts.Id or "Main")
    local old=parent:FindFirstChild(id)
    if old then old:Destroy() end
    local gui=make("ScreenGui",parent,{Name=id,ResetOnSpawn=false,DisplayOrder=100,
        ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
    local win={Controls={},Gui=gui}
    local tabs,paint,connections={},{},{}
    local active,capture,drag,dead,blur
    local accent=opts.Accent or rgb(117,54,255)
    local hotkey=opts.Key or Enum.KeyCode.RightShift
    local function watch(signal,fn)
        table.insert(connections,signal:Connect(fn))
    end
    local function cleanup()
        dead=true
        if blur then blur:Destroy() blur=nil end
        for _,c in ipairs(connections) do c:Disconnect() end
        drag,capture=nil,nil
    end
    gui.Destroying:Connect(cleanup)
    function win:Connect(signal,fn) watch(signal,fn) end
    function win:Destroy()
        if not dead then cleanup() gui:Destroy() end
    end
    local function tint(fn)
        table.insert(paint,fn)
        fn(accent)
    end
    function win:SetAccent(color)
        assert(typeof(color)=="Color3")
        accent=color
        for _,fn in ipairs(paint) do fn(color) end
    end

    function win:OnAccent(fn) tint(fn) end
    local root=box(gui,dim(.5,0,.5,0),px(980,664),base,7)
    root.AnchorPoint=Vector2.new(.5,.5)
    root.Active=true
    root.Name="Menu"
    win.Menu=root
    local scale=make("UIScale",root)
    outline(root,rgb(64,65,72))
    local width,height,compact=980,664,false
    function win:Artwork(parent,name,radius)
        local photo=round(make("ImageLabel",parent,{Name=name,Size=dim(1,0,1,0),
            Image="",ScaleType=Enum.ScaleType.Crop}),radius or 10)
        local supplied=opts.Images and opts.Images[name]
        if supplied then
            photo.Image=supplied
        elseif opts.Assets~=false then
            task.spawn(function()
                local ok,url=pcall(fetchAsset,name)
                if ok and url and not dead then photo.Image=url end
            end)
        end
        return photo
    end
    local underlay=make("UIGradient",root,{Rotation=36})
    local silk=win:Artwork(root,"silk",7)
    silk.ScaleType=Enum.ScaleType.Stretch
    silk.ImageTransparency=.06
    local sheen=make("UIGradient",silk,{Rotation=-52})
    local wave=Tween:Create(sheen,TweenInfo.new(4.8,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),
        {Offset=Vector2.new(.22,-.21)})
    sheen.Offset=Vector2.new(-.22,.21)
    local moving=true
    local function syncMotion()
        if root.Visible and moving and silk.Visible then wave:Play() else wave:Pause() end
    end
    function win:Motion(on)
        moving=on
        syncMotion()
    end
    function win:Silk(amount)
        silk.ImageTransparency=1-math.clamp(amount,0,1)
        silk.Visible=amount>0
        syncMotion()
    end
    tint(function(c)
        root.BackgroundColor3=rgb(255,255,255)
        underlay.Color=ColorSequence.new({
            ColorSequenceKeypoint.new(0,base:Lerp(c,.24)),ColorSequenceKeypoint.new(.44,base),
            ColorSequenceKeypoint.new(1,base:Lerp(c,.16))})
        local h,s,v=c:ToHSV()
        local secondary=Color3.fromHSV((h+.093)%1,s,v)
        sheen.Color=ColorSequence.new({
            ColorSequenceKeypoint.new(0,Color3.fromHSV((h-.055)%1,s,v)),
            ColorSequenceKeypoint.new(.24,c:Lerp(ink,.17)),
            ColorSequenceKeypoint.new(.52,c),
            ColorSequenceKeypoint.new(.74,secondary:Lerp(ink,.14)),
            ColorSequenceKeypoint.new(1,secondary)})
    end)
    watch(root:GetPropertyChangedSignal("Visible"),syncMotion)
    syncMotion()
    -- Only our own client effect is changed. The GUI stays sharp.
    function win:Blur(size)
        size=math.clamp(size,0,30)
        if size==0 or dead then
            if blur then blur:Destroy() blur=nil end
            return
        end
        if not blur then
            blur=make("BlurEffect",game:GetService("Lighting"),{Name=id.."_Blur",Enabled=root.Visible,Size=size})
        end
        blur.Size=size
    end
    watch(root:GetPropertyChangedSignal("Visible"),function()
        if blur then blur.Enabled=root.Visible end
    end)
    local top=box(root,px(0,0),dim(1,0,0,48),base,6)
    top.BackgroundTransparency=.42
    local side=box(root,px(0,48),px(176,616),base,6)
    side.BackgroundTransparency=.27
    local quick=make("Frame",side,{Position=dim(0,0,1,-70),Size=px(176,70)})
    line(quick,14,0,148,1,ink).BackgroundTransparency=.89
    local function openTheme()
        if win.ThemePage then win.ThemePage:Select() else win:Silk(1) end
    end
    local first=button(quick,"",px(22,22),px(24,24),accent,openTheme)
    local second=button(quick,"",px(76,22),px(24,24),accent,openTheme)
    for _,swatch in ipairs({first,second}) do
        swatch:FindFirstChild("UICorner").CornerRadius=UDim.new(1,0)
        local glow=outline(swatch)
        glow.Thickness=5
        glow.Transparency=.86
        tint(function(c)
            local h,s,v=c:ToHSV()
            local color=swatch==first and Color3.fromHSV((h-.055)%1,s,v) or Color3.fromHSV((h+.093)%1,s,v)
            swatch.BackgroundColor3=color
            glow.Color=color
        end)
    end
    local reset=button(quick,"↻",px(121,16),px(36,36),base,function()
        local c=opts.Accent or rgb(117,54,255)
        if win.AccentControl then win.AccentControl:Set(c) else win:SetAccent(c) end
    end)
    reset.BackgroundTransparency=1
    reset.TextSize=22
    local brand=make("Frame",top,{Size=px(130,48)})
    local function symbol(on,x,y)
        local left=line(on,x+5,y,6,23,accent)
        local right=line(on,x+15,y,6,23,accent)
        left.Rotation=26
        right.Rotation=-26
        local cross=line(on,x+8,y+15,10,4,ink)
        cross.Rotation=-16
        tint(function(c)
            local h,s,v=c:ToHSV()
            left.BackgroundColor3=c
            right.BackgroundColor3=Color3.fromHSV((h+.085)%1,s,v)
            cross.BackgroundColor3=c:Lerp(ink,.35)
        end)
    end
    symbol(brand,15,12)
    label(brand,opts.Title or "Astra",px(51,0),px(78,48),18,ink,true)
    local nav=scrolling(root,px(9,61),px(160,410))
    local sections={}
    function win:Category(name)
        local item=label(nav,name,px(8,0),px(145,29),12,muted,true)
        table.insert(sections,{before=#tabs,label=item})
    end
    local search=input(top,"Поиск",px(12,9),px(151,30))
    search.BackgroundTransparency=1
    search.TextXAlignment=Enum.TextXAlignment.Left
    make("UIPadding",search,{PaddingLeft=UDim.new(0,32),PaddingRight=UDim.new(0,6)})
    local lens=box(top,px(20,17),px(11,11),rail,6)
    lens.BackgroundTransparency=1
    outline(lens,muted).Thickness=1.6
    local handle=box(top,px(28,27),px(7,2),muted)
    handle.Rotation=45
    search.Focused:Connect(function() animate(search,{BackgroundTransparency=.47}) end)
    search.FocusLost:Connect(function() animate(search,{BackgroundTransparency=1}) end)
    local badge=button(gui,"",dim(0,12,.5,-21),px(42,42),base,function() win:Toggle() end)
    symbol(badge,8,9)
    outline(badge)
    badge.Visible=false
    local function cancel()
        if capture then capture:Refresh() capture=nil end
        drag=nil
    end
    function win:Toggle()
        root.Visible=not root.Visible
        badge.Visible=not root.Visible
        cancel()
        local focused=UIS:GetFocusedTextBox()
        if focused and focused:IsDescendantOf(root) then focused:ReleaseFocus() end
    end
    local mini=button(top,"",dim(1,-78,0,7),px(34,34),base,function() win:Toggle() end)
    line(mini,11,17,12,2,muted)
    mini.BackgroundTransparency=1
    local close=button(top,"",dim(1,-42,0,7),px(34,34),base,function() win:Destroy() end)
    close.BackgroundTransparency=1
    for _,a in ipairs({45,-45}) do line(close,10,16,14,2,muted).Rotation=a end
    local status=label(side,"",px(19,0),px(140,32),13,muted)
    local hint=label(side,hotkey.Name.."   ·   Меню",dim(0,18,1,-106),px(151,30),13,muted)
    function win:Status(text,short) status.Text=short or text end
    local zoom=opts.Zoom or 1
    local function fit()
        local v=gui.AbsoluteSize
        if v.X<1 or v.Y<1 then return end
        compact=v.X<790 and v.Y>v.X*.8
        width=if compact then 422 else 980
        local preferred=math.clamp(v.X/2200,.70,1)*zoom
        local cap=compact and 1 or preferred
        scale.Scale=math.max(.1,math.min(cap,(v.X-16)/width,math.max(.62,(v.Y-22)/664),(v.Y-12)/330))
        height=math.clamp(math.floor((v.Y-12)/scale.Scale),330,compact and 900 or 664)
        root.Size=px(width,height)
        root.Position=dim(.5,0,.5,0)
        side.Visible=not compact
        quick.Visible=height>=470 and win.ThemePage~=nil
        hint.Visible=height>=510
        status.Visible=height>=560
        status.Position=dim(0,18,1,quick.Visible and -138 or -68)
        hint.Position=dim(0,18,1,quick.Visible and -106 or -36)
        brand.Position=if compact then px(0,0) else dim(.5,-55,0,0)
        local searchX=compact and 146 or 12
        search.Position=px(searchX,9)
        lens.Position=px(searchX+8,17)
        handle.Position=px(searchX+16,27)
        side.Size=px(176,height-48)
        nav.ScrollingDirection=compact and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y
        nav.Position=if compact then px(16,48) else px(9,59)
        nav.Size=if compact then px(390,61) else px(160,height-64-(quick.Visible and 70 or 0)-(hint.Visible and 36 or 0)-(status.Visible and 32 or 0))
        nav.CanvasPosition=Vector2.zero
        for _,t in ipairs(tabs) do t:Arrange() t:Layout() end
    end
    function win:Zoom(k)
        zoom=math.clamp(k,.85,1.4)
        fit()
    end
    function win:Palette(page)
        self.ThemePage=page
        fit()
    end
    watch(gui:GetPropertyChangedSignal("AbsoluteSize"),fit)
    fit()
    local function draggable(obj,start)
        obj.Active=true
        obj.InputBegan:Connect(function(i)
            local t=i.UserInputType
            if t==Enum.UserInputType.MouseButton1 or t==Enum.UserInputType.Touch then
                local update=start(i.Position)
                drag={input=i,update=update}
                update(i.Position)
            end
        end)
    end
    local function move(origin)
        local p=root.Position
        return function(pos)
            local v=gui.AbsoluteSize
            local x,y=math.max(0,v.X/2-width*.5*scale.Scale),math.max(0,v.Y/2-height*.5*scale.Scale)
            root.Position=dim(.5,math.clamp(p.X.Offset+pos.X-origin.X,-x,x),.5,math.clamp(p.Y.Offset+pos.Y-origin.Y,-y,y))
        end
    end
    function win:Draggable(obj,start) draggable(obj,start) end
    draggable(brand,move)
    local grip=make("Frame",top,{Position=px(164,0),Size=dim(1,-255,1,0)})
    grip.Visible=not compact
    watch(gui:GetPropertyChangedSignal("AbsoluteSize"),function() grip.Visible=not compact end)
    draggable(grip,move)
    watch(UIS.InputChanged,function(i)
        if drag and (i==drag.input or (drag.input.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)) then drag.update(i.Position) end
    end)
    watch(UIS.InputEnded,function(i)
        if drag and i==drag.input then drag=nil end
    end)
    watch(UIS.InputBegan,function(i,processed)
        if i.UserInputType~=Enum.UserInputType.Keyboard or UIS:GetFocusedTextBox() then return end
        local key=i.KeyCode
        if capture then
            local c=capture
            capture=nil
            if key~=Enum.KeyCode.Escape and key~=hotkey and key~=Enum.KeyCode.Unknown then c:Set(key.Name) else c:Refresh() end
        elseif not processed then
            if key==Enum.KeyCode.Escape and active and active.Open then active:Collapse() return end
            if key==hotkey then win:Toggle() return end
            for _,c in pairs(win.Controls) do
                if c.Kind=="Key" and c:Get()==key.Name then fire(c.Action,key) end
            end
        end
    end)
    local toast=box(gui,dim(1,-316,1,-88),px(300,72),rail,12)
    toast.Visible=false
    outline(toast)
    toast.ZIndex=8
    local title=label(toast,"",px(16,6),px(270,24),15,accent,true)
    local msg=label(toast,"",px(16,29),px(270,36),13)
    msg.TextWrapped=true
    tint(function(c) title.TextColor3=c:Lerp(ink,.25) end)
    local serial=0
    function win:Notify(name,body,seconds)
        if dead then return end
        serial+=1
        toast.Position=dim(1,-316,1,-72)
        animate(toast,{Position=dim(1,-316,1,-88)})
        local n=serial
        title.Text,msg.Text,toast.Visible=name,body or "",true
        task.delay(seconds or 3,function() if not dead and serial==n then toast.Visible=false end end)
    end

    -- Layout uses logical pixels, independent of UIScale and scroll position.
    local function matches(str,q)
        return string.find(str,q,1,true)~=nil
    end
    search:GetPropertyChangedSignal("Text"):Connect(function()
        if active then
            active:Collapse()
            active.Page.CanvasPosition=Vector2.zero
            active:Layout()
        end
    end)
    function win:Tab(name)
        local index=#tabs
        local tab={Groups={},Page=scrolling(root,px(0,61),px(824,447))}
        local empty=label(tab.Page,"Ничего не найдено",px(22,24),px(350,30),15,muted)
        table.insert(tabs,tab)
        tab.Page.Visible=false
        local b=button(nav,"",px(0,0),px(140,40),field,function() tab:Select() end)
        local caption=label(b,name,px(37,0),px(101,40),14,ink,true)
        local mark=box(b,px(0,10),px(3,20),accent,2)
        local icon=make("Frame",b,{Position=px(12,12),Size=px(16,16)})
        local parts={}
        local function stroke(x,y,w,h)
            table.insert(parts,box(icon,px(x,y),px(w,h),ink,1))
        end
        if index%6==0 then
            for _,x in ipairs({0,9}) do for _,y in ipairs({0,9}) do stroke(x,y,6,6) end end
        elseif index%6==1 then
            stroke(0,1,16,2) stroke(0,1,2,11) stroke(14,1,2,11)
            stroke(0,10,16,2) stroke(7,12,2,3) stroke(4,14,8,2)
        elseif index%6==2 then
            stroke(1,2,15,2) stroke(1,3,2,10) stroke(14,3,2,10)
            stroke(1,11,15,2) stroke(4,12,2,4) stroke(5,6,7,2)
        elseif index%6==3 then
            stroke(0,3,17,2) stroke(0,5,2,9) stroke(15,5,2,9) stroke(1,13,15,2)
            for j=0,2 do stroke(4+j*4,6,2,2) end
            stroke(5,10,7,1)
        elseif index%6==4 then
            for j=0,2 do stroke(0,2+j*5,16,1) stroke(j==1 and 9 or 3,j*5,3,5) end
        else
            stroke(0,3,16,2) stroke(0,4,2,10) stroke(14,4,2,10)
            stroke(0,13,16,2) stroke(0,1,7,2)
        end
        function tab:Arrange()
            local span=#tabs>=4 and 97 or 128
            local y=index*43
            for n,section in ipairs(sections) do
                section.label.Visible=not compact
                section.label.Position=px(8,section.before*43+(n-1)*41+6)
                if section.before<=index then y+=41 end
            end
            nav.CanvasSize=if compact then px(#tabs*span,0) else px(0,#tabs*43+#sections*41)
            nav.ScrollBarThickness=(compact and #tabs>4 or not compact and #tabs*43+#sections*41>nav.Size.Y.Offset) and 2 or 0
            b.Position=if compact then px(index*span,5) else px(0,y)
            b.Size=if compact then px(span-3,48) else px(155,40)
            caption.TextSize=compact and 12 or 15
            caption.Font=Enum.Font.Gotham
            icon.Visible=not compact
            caption.Position=px(compact and 0 or 38,0)
            caption.Size=dim(1,compact and 0 or -40,1,0)
            caption.TextXAlignment=compact and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
            mark.Visible=compact and active==self
            mark.Position=if compact then px(14,46) else px(0,10)
            mark.Size=if compact then px(span-31,2) else px(3,20)
        end
        function tab:Style(c)
            local selected=active==self
            mark.Visible=selected and compact
            mark.BackgroundColor3=c
            animate(b,{BackgroundColor3=base:Lerp(c,.15),BackgroundTransparency=selected and .35 or 1})
            caption.TextColor3=selected and ink or muted
            for _,part in ipairs(parts) do part.BackgroundColor3=selected and c:Lerp(ink,.15) or muted end
        end
        for _,t in ipairs(tabs) do t:Arrange() end
        tint(function(c) tab:Style(c) end)
        function tab:Collapse()
            if self.Open then
                local current=self.Open
                self.Open=nil
                current(false)
            end
        end
        function tab:Layout()
            local y=compact and 109 or 48
            self.Page.Position=px(compact and 0 or 176,y)
            self.Page.Size=px(compact and width or width-176,height-y)
            local q=active==self and lower(search.Text) or ""
            local cursor={14,14}
            for _,g in ipairs(self.Groups) do
                local column=compact and 1 or g.column
                local all=q=="" or matches(g.title,q)
                local h=g.header
                local visible=0
                for rowIndex,item in ipairs(g.rows) do
                    local show=(all or matches(item.text,q)) and (rowIndex==1 or not g.folded or q~="")
                    item.frame.Visible=show
                    if show then
                        item.frame.Position=px(0,h)
                        item.rule.Visible=visible>0
                        h+=item.frame.Size.Y.Offset
                        visible+=1
                    end
                end
                g.frame.Visible=visible>0
                if visible>0 then
                    if not g.folded or q~="" then h+=g.pad end
                    g.frame.Position=px((compact and 20 or 14)+(column-1)*394,cursor[column])
                    g.frame.Size=px(382,h)
                    cursor[column]+=h+9
                end
            end
            local bottom=math.max(cursor[1],cursor[2])
            self.Page.CanvasSize=px(0,bottom)
            empty.Visible=bottom==14 and q~=""
        end
        function tab:Select()
            cancel()
            if active then active:Collapse() active.Page.Visible=false end
            active=self
            self.Page.Visible=true
            search.Text=""
            self:Layout()
            for _,t in ipairs(tabs) do t:Style(accent) end
            nav.CanvasPosition=if compact then Vector2.new(math.max(0,b.Position.X.Offset+b.Size.X.Offset-390)*scale.Scale,0)
                else Vector2.new(0,math.max(0,b.Position.Y.Offset+40-nav.Size.Y.Offset)*scale.Scale)
        end
        if not active then tab:Select() end
        local group
        local function newGroup(text,column,custom)
            local f=box(tab.Page,px(0,0),px(382,0),card,7)
            local g={frame=f,title=lower(text),column=column=="right" and 2 or 1,
                rows={},header=text~="" and 46 or 0,pad=custom and 0 or 6}
            table.insert(tab.Groups,g)
            group=g
            f.BackgroundTransparency=custom and .19 or .20
            outline(f,ink).Transparency=.968
            if text~="" then
                local titleLabel=label(f,text,px(18,0),px(344,46),15,ink,true)
                line(f,18,45,346,1,ink).BackgroundTransparency=.94
                return titleLabel
            end
        end
        function tab:Section(text,column)
            return newGroup(text,column)
        end
        local function row(text,h,w)
            if not group then newGroup("") end
            local f=make("Frame",group.frame,{Size=px(382,h)})
            local rule=line(f,18,0,346,1,edge)
            rule.BackgroundTransparency=.97
            table.insert(group.rows,{frame=f,text=lower(text),rule=rule})
            tab:Layout()
            if w then return f,label(f,text,px(18,0),px(w,math.min(44,h)),15,ink) end
            return f
        end
        function tab:Panel(name,h,column)
            newGroup("",column,true)
            local f=row(name,h)
            group=nil
            return f
        end
        function tab:Text(text)
            local f=row(text,60)
            local l=label(f,text,px(18,0),px(346,60),13,muted)
            l.TextWrapped=true
            return l
        end
        function tab:Button(o)
            local f=row(o.Name,48,188)
            local b=button(f,o.Label or "Запустить",px(216,8),px(148,32),field,function() fire(o.Callback) end)
            if o.Primary~=false then
                tint(function(c) b.BackgroundColor3=c b.TextColor3=foreground(c) end)
            else b.BackgroundTransparency=.5 outline(b).Transparency=.5 end
            return b
        end
        local function bind(kind,o,f,default,normalize,render)
            local key=o.Id or o.Name
            assert(key and not win.Controls[key],"Duplicate or missing ID: "..tostring(key))
            local c={Kind=kind,Frame=f,Action=o.Action,Save=o.Save~=false}
            local value
            function c:Get() return value end
            function c:Refresh() render(value) end
            function c:Set(v,silent)
                v=normalize(v)
                local changed=value~=v
                value=v
                render(v)
                if changed and not silent then fire(o.Callback,v) end
            end
            c.Normalize=normalize
            c:Set(default,true)
            win.Controls[key]=c
            return c
        end

        function tab:Toggle(o)
            local feature=o.Description~=nil
            if feature then newGroup("",o.Column,true) end
            local h=feature and 68 or 44
            local f,l=row(o.Name,h,290)
            if feature then
                l.Font=bold
                l.TextSize=16
                l.Position=px(16,11)
                l.Size=px(286,20)
                label(f,o.Description,px(16,32),px(271,22),14,muted)
                if o.Continue then
                    group.pad=7
                    group.title=lower(o.Name.." "..o.Description)
                else group=nil end
            end
            local c
            local check=not feature and o.Switch~=true
            local track=box(f,px(check and 348 or 332,h/2-9),px(check and 18 or 34,18),edge,check and 4 or 9)
            local shine=make("UIGradient",track)
            tint(function(v)
                local hue,sat,val=v:ToHSV()
                shine.Color=ColorSequence.new({
                    ColorSequenceKeypoint.new(0,Color3.fromHSV((hue-.056)%1,math.min(sat+.18,1),val)),
                    ColorSequenceKeypoint.new(1,Color3.fromHSV((hue+.082)%1,sat,val))})
            end)
            local glow=outline(track,accent)
            glow.Thickness=3
            local dot=box(track,px(3,3),px(12,12),ink,6)
            local tick
            if check then
                dot.Visible=false
                tick=make("Frame",track,{Size=px(18,18)})
                line(tick,3,10,6,2,ink).Rotation=45
                line(tick,6,8,10,2,ink).Rotation=-48
            end
            local hit=button(f,"",px(0,0),px(382,h),card,function() c:Set(not c:Get()) end)
            hit.BackgroundTransparency=1
            if feature and o.Continue then
                local target=group
                local toggle=button(f,"",px(290,17),px(34,34),base,function()
                    tab:Collapse()
                    target.folded=not target.folded
                    tab:Layout()
                end)
                toggle.BackgroundTransparency=1
                toggle.ZIndex=2
                local arrow=make("Frame",toggle,{Size=px(16,16),Position=px(9,9)})
                line(arrow,2,7,8,2,muted).Rotation=40
                line(arrow,7,7,8,2,muted).Rotation=-40
                toggle.Activated:Connect(function()
                    animate(arrow,{Rotation=target.folded and -90 or 0})
                end)
            end
            c=bind("Toggle",o,f,o.Default or false,function(v) assert(type(v)=="boolean") return v end,function(v)
                shine.Enabled=v
                glow.Color=accent
                glow.Transparency=v and .86 or 1
                animate(track,{BackgroundColor3=v and rgb(255,255,255) or edge})
                if tick then
                    tick.Visible=v
                else
                    animate(dot,{Position=px(v and 19 or 3,3),BackgroundColor3=v and ink or muted})
                end
            end)
            tint(function() c:Refresh() end)
            return c
        end
        local function ratio(obj,pos)
            local size,origin=obj.AbsoluteSize,obj.AbsolutePosition
            return math.clamp((pos.X-origin.X)/math.max(1,size.X),0,1),
                math.clamp((pos.Y-origin.Y)/math.max(1,size.Y),0,1)
        end
        function tab:Slider(o)
            local lo,hi,step=o.Min or 0,o.Max or 100,o.Step or 1
            assert(hi>lo and step>0)
            local f=row(o.Name,44,174)
            local edit=input(f,"",px(306,6),px(64,22))
            edit.BackgroundTransparency=1
            edit.TextSize=15
            edit.Font=Enum.Font.Code
            local hit=make("Frame",f,{Position=px(205,14),Size=px(155,26)})
            local lane=box(hit,px(0,11),px(155,4),edge,2)
            local fill=box(lane,px(0,0),px(0,4),accent,2)
            local gradient=make("UIGradient",fill)
            tint(function(v)
                local hue,sat,val=v:ToHSV()
                gradient.Color=ColorSequence.new({
                    ColorSequenceKeypoint.new(0,Color3.fromHSV((hue-.055)%1,sat,val)),
                    ColorSequenceKeypoint.new(1,Color3.fromHSV((hue+.093)%1,sat,val))})
            end)
            local dot=box(lane,px(0,-3),px(10,10),ink,6)
            local c
            draggable(hit,function()
                return function(p)
                    local t=ratio(hit,p)
                    c:Set(lo+t*(hi-lo))
                end
            end)
            c=bind("Slider",o,f,o.Default or lo,function(v)
                assert(type(v)=="number" and v==v)
                if v>=hi then return hi end
                return math.clamp(lo+math.round((v-lo)/step)*step,lo,hi)
            end,function(v)
                edit.Text=string.format("%.7g",v)..(o.Suffix or "")
                local t=(v-lo)/(hi-lo)
                fill.Size=dim(t,0,1,0)
                fill.BackgroundColor3=rgb(255,255,255)
                dot.Position=dim(t,-5,0,-3)
            end)
            edit.Focused:Connect(function() edit.Text=tostring(c:Get()) end)
            edit.FocusLost:Connect(function() c:Set(tonumber((edit.Text:gsub(",","."))) or c:Get()) end)
            tint(function() c:Refresh() end)
            return c
        end
        function tab:Input(o)
            local f=row(o.Name,44,150)
            local edit=input(f,o.Placeholder or "Введите текст",px(174,7),px(190,30))
            local c=bind("Input",o,f,o.Default or "",function(v) assert(type(v)=="string") return v end,function(v) edit.Text=v end)
            edit.FocusLost:Connect(function() c:Set(edit.Text) end)
            return c
        end
        local function expandable(f,panel,h)
            panel.Visible=false
            local function expand(open)
                panel.Visible=open
                f.Size=px(382,open and h or 44)
                tab:Layout()
                if open then
                    local bottom=f.Parent.Position.Y.Offset+f.Position.Y.Offset+h+8
                    local needed=(bottom-tab.Page.Size.Y.Offset)*scale.Scale
                    if needed>tab.Page.CanvasPosition.Y then tab.Page.CanvasPosition=Vector2.new(0,needed) end
                end
            end
            return function()
                local opened=panel.Visible
                tab:Collapse()
                if not opened then tab.Open=expand expand(true) end
            end
        end
        function tab:Dropdown(o)
            assert(#o.Options>0)
            local f=row(o.Name,44,150)
            local h=math.min(5,#o.Options)*34
            local list=scrolling(f,px(18,46),px(346,h))
            list.CanvasSize=px(0,#o.Options*34)
            local b=button(f,"",px(174,7),px(190,30),field,expandable(f,list,h+54))
            b.BackgroundTransparency=.83
            local caption=label(b,"",px(12,0),px(148,30),14,ink)
            line(b,168,15,6,1,muted).Rotation=45
            line(b,172,15,6,1,muted).Rotation=-45
            local choices={}
            local c=bind("Dropdown",o,f,o.Default or o.Options[1],function(v)
                assert(table.find(o.Options,v),"Invalid option") return v
            end,function(v)
                caption.Text=v
                for name,item in pairs(choices) do
                    item.TextColor3=name==v and ink or muted
                    item.BackgroundColor3=name==v and field or card
                end
            end)
            for i,v in ipairs(o.Options) do
                choices[v]=button(list,v,px(0,(i-1)*34),px(340,32),card,function()
                    tab:Collapse()
                    c:Set(v)
                end)
            end
            c:Refresh()
            return c
        end
        function tab:Keybind(o)
            local f=row(o.Name,44,180)
            local c
            local b=button(f,"",px(204,7),px(160,30),field,function()
                if capture then capture:Refresh() end
                capture=c
                b.Text="Клавиша или Esc"
            end)
            b.BackgroundTransparency=.79
            c=bind("Key",o,f,o.Default or "F",function(v)
                assert(type(v)=="string" and Enum.KeyCode[v] and v~=hotkey.Name and v~="Unknown" and v~="Escape")
                return v
            end,function(v) b.Text=v end)
            return c
        end
        function tab:ColorPicker(o)
            local f=row(o.Name,44,178)
            local hex=input(f,"#RRGGBB",px(216,7),px(94,30))
            hex.Font=Enum.Font.Code
            local panel=make("Frame",f,{Position=px(18,46),Size=px(346,150)})
            local chip
            if o.Inline then
                chip=box(f,px(318,7),px(46,30),accent,6)
                f.Size=px(382,202)
                tab:Layout()
            else
                chip=button(f,"",px(318,7),px(46,30),accent,expandable(f,panel,202))
            end
            outline(chip)
            local white,black=rgb(255,255,255),rgb(0,0,0)
            local square=box(panel,px(0,0),px(346,112),accent,5)
            local function shade(color,rotation,a,b)
                local layer=box(square,px(0,0),px(346,112),color,5)
                make("UIGradient",layer,{Rotation=rotation,Transparency=NumberSequence.new(a,b)})
            end
            shade(white,0,0,1)
            shade(black,90,1,0)
            local hueBar=box(panel,px(0,128),px(346,12),white,6)
            local stops={}
            for i=0,6 do stops[i+1]=ColorSequenceKeypoint.new(i/6,Color3.fromHSV(i/6,1,1)) end
            make("UIGradient",hueBar,{Color=ColorSequence.new(stops)})
            local cursor=box(square,px(0,0),px(10,10),ink,5)
            outline(cursor,dark)
            local pin=box(hueBar,px(0,0),px(6,18),white,3)
            outline(pin,dark)
            local hue,sat,val=0,1,1
            local c=bind("Color",o,f,o.Default or accent,function(v)
                assert(typeof(v)=="Color3") return v
            end,function(v)
                local h,s,l=v:ToHSV()
                if s>0 and not (h==0 and hue==1) then hue=h end
                if l>0 then sat=s end
                val=l
                chip.BackgroundColor3=v
                square.BackgroundColor3=Color3.fromHSV(hue,1,1)
                hex.Text="#"..v:ToHex():upper()
                cursor.Position=dim(sat,-5,1-val,-5)
                pin.Position=dim(hue,-3,0,-3)
            end)
            if o.Accent then
                win.AccentControl=c
                win:SetAccent(c:Get())
            end
            draggable(square,function()
                return function(pos)
                    local x,y=ratio(square,pos)
                    sat,val=x,1-y
                    c:Set(Color3.fromHSV(hue,sat,val))
                end
            end)
            draggable(hueBar,function()
                return function(pos)
                    hue=ratio(hueBar,pos)
                    c:Set(Color3.fromHSV(hue,sat,val))
                end
            end)
            hex.FocusLost:Connect(function()
                if hex.Text:match("^#?%x%x%x%x%x%x$") then c:Set(Color3.fromHex(hex.Text)) else c:Refresh() end
            end)
            return c
        end
        return tab
    end
    -- Normalized coordinates for draggable widgets participate in profile I/O.
    function win:Value(key,initial)
        assert(not self.Controls[key],"Duplicate ID")
        local value
        local c={Kind="Value",Save=true}
        function c.Normalize(v)
            assert(type(v)=="number" and v==v)
            return math.clamp(v,0,1)
        end
        function c:Get() return value end
        function c:Set(v) value=self.Normalize(v) end
        c:Set(initial)
        self.Controls[key]=c
        return c
    end
    function win:Export()
        local data={}
        for id,c in pairs(self.Controls) do
            if c.Save then data[id]=if c.Kind=="Color" then c:Get():ToHex() else c:Get() end
        end
        return JSON:JSONEncode(data)
    end
    function win:Import(str,silent)
        local data=JSON:JSONDecode(str)
        assert(type(data)=="table","Invalid profile")
        local changes={}
        for id,v in pairs(data) do
            local c=self.Controls[id]
            if c and c.Save then
                if c.Kind=="Color" then v=Color3.fromHex(v) end
                table.insert(changes,{c,c.Normalize(v)})
            end
        end
        for _,pair in ipairs(changes) do
            if pair[1].Kind=="Value" then pair[1]:Set(pair[2]) end
        end
        for _,pair in ipairs(changes) do
            if pair[1].Kind~="Value" then pair[1]:Set(pair[2],silent) end
        end
        if not silent then fire(self.AfterImport) end
    end
    local function profile(name)
        assert(name:match("^[%w_-]+$"),"Use A-Z, 0-9, _ or -")
        return "Astra_"..name..".json"
    end
    function win:Save(name)
        return pcall(function()
            assert(type(writefile)=="function","writefile недоступен")
            writefile(profile(name),self:Export())
        end)
    end
    function win:Load(name)
        return pcall(function()
            assert(type(readfile)=="function","readfile недоступен")
            self:Import(readfile(profile(name)))
        end)
    end
    return win
end
-- Append after Astra.lua (without its return statement), or provide local Astra.
local ui=Astra.new({Title="Astra",Id="Demo"})
ui:Category("ИНТЕРФЕЙС")
local main=ui:Tab("Виджеты")
local editor=ui:Tab("Редактор")
local notifications=ui:Tab("Уведомления")
ui:Category("НАСТРОЙКИ")
local keys=ui:Tab("Клавиши")
local style=ui:Tab("Оформление")
local settings=ui:Tab("Профили")
ui:Palette(style)
local px,dim,rgb=UDim2.fromOffset,UDim2.new,Color3.fromRGB
local function rect(parent,x,y,w,h,color,r)
    local f=Instance.new("Frame")
    f.BorderSizePixel=0
    f.BackgroundColor3=color
    f.Position=px(x,y)
    f.Size=px(w,h)
    if r then
        local corner=Instance.new("UICorner")
        corner.CornerRadius=UDim.new(0,r)
        corner.Parent=f
    end
    f.Parent=parent
    return f
end
local function text(parent,x,y,w,h,caption,color,size)
    local l=Instance.new("TextLabel")
    l.BackgroundTransparency=1
    l.Size=px(w,h)
    l.Position=px(x,y)
    l.Text=caption
    l.TextColor3=color
    l.Font=Enum.Font.GothamBold
    l.TextSize=size
    l.Parent=parent
    return l
end

-- The same widget can be positioned in the preview or on the game screen.
local scene=editor:Panel("Предпросмотр",220,"right")
local fallback=rect(scene,0,0,382,220,rgb(255,255,255),10)
local grad=Instance.new("UIGradient")
grad.Rotation=60
grad.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,rgb(78,58,112)),
    ColorSequenceKeypoint.new(.55,rgb(37,33,58)),ColorSequenceKeypoint.new(1,rgb(94,75,134))})
grad.Parent=fallback
ui:Artwork(scene,"lake")
local previewTag=rect(scene,12,182,156,26,rgb(17,15,26),5)
previewTag.BackgroundTransparency=.18
text(previewTag,0,0,156,26,"Перетащите панель",rgb(233,232,239),12)
local function hud(parent)
    local frame=rect(parent,0,0,200,34,rgb(14,15,19),7)
    local scale=Instance.new("UIScale")
    scale.Parent=frame
    local bars={}
    for i,h in ipairs({6,11,16}) do
        bars[i]=rect(frame,7+i*5,25-h,3,h,rgb(255,133,87),1)
    end
    ui:OnAccent(function(c)
        for _,bar in ipairs(bars) do bar.BackgroundColor3=c end
    end)
    local fields={}
    for i=1,3 do fields[i]=text(frame,0,0,72,34,"",rgb(248,248,250),13) end
    return {frame=frame,scale=scale,fields=fields,bars=bars}
end
local preview=hud(scene)
local overlay=hud(ui.Gui)
overlay.frame.ZIndex=0
local corners={"Слева вверху","Справа вверху","Слева внизу","Справа внизу","Свободно"}
local posX=ui:Value("hudX",.5)
local posY=ui:Value("hudY",.5)
local function refresh()
    local controls=ui.Controls
    local enabled=controls.enabled:Get()
    local index=table.find(corners,controls.corner:Get())-1
    local x,y=index%2,math.floor(index/2)
    if index==4 then x,y=posX:Get(),posY:Get() end
    local showBars=controls.bars:Get()
    local flags={controls.fps:Get(),controls.clock:Get(),controls.session:Get()}
    for _,item in ipairs({preview,overlay}) do
        local gap=controls.gap:Get()
        local w=showBars and 32 or 6
        for _,bar in ipairs(item.bars) do bar.Visible=showBars end
        for i,field in ipairs(item.fields) do
            field.Visible=flags[i]
            if flags[i] then
                field.Position=px(w,0)
                w+=72+gap
            end
        end
        item.frame.Size=px(w+6,34)
        item.frame.AnchorPoint=Vector2.new(x,y)
        item.frame.Position=dim(x,14-28*x,y,14-28*y)
        item.frame.BackgroundTransparency=1-controls.opacity:Get()/100
        local available=item==preview and 382 or math.max(1,ui.Gui.AbsoluteSize.X)
        item.scale.Scale=math.min(controls.size:Get()/100,math.max(.1,(available-28)/(w+6)))
    end
    local populated=showBars or flags[1] or flags[2] or flags[3]
    preview.frame.Visible=populated
    overlay.frame.Visible=enabled and populated and not ui.Menu.Visible
    previewTag.Visible=populated and y<.65
    if not populated then ui:Status("Выберите хотя бы один показатель","Панель пуста") return end
    ui:Status(enabled and "HUD появится после сворачивания меню" or "HUD выключен",
        enabled and "HUD включён" or "HUD выключен")
end

local function attach(item)
    ui:Draggable(item.frame,function(origin)
        local frame=item.frame
        local parent=frame.Parent
        local factor=if item==preview then parent.AbsoluteSize.X/382 else 1
        local margin=14*factor
        local offset=Vector2.new(origin.X,origin.Y)-frame.AbsolutePosition
        local moved=false
        return function(p)
            if not moved and math.abs(p.X-origin.X)+math.abs(p.Y-origin.Y)<3 then return end
            moved=true
            local room=parent.AbsoluteSize-frame.AbsoluteSize
            local tx=(p.X-offset.X-parent.AbsolutePosition.X-margin)/math.max(1,room.X-2*margin)
            local ty=(p.Y-offset.Y-parent.AbsolutePosition.Y-margin)/math.max(1,room.Y-2*margin)
            posX:Set(tx)
            posY:Set(ty)
            ui.Controls.corner:Set("Свободно",true)
            refresh()
        end
    end)
end
attach(preview)
attach(overlay)
local start=os.clock()
local enabled=main:Toggle({Name="Панель HUD",Description="Показ в игре при свёрнутом меню",Continue=true,Id="enabled",Default=true,Callback=refresh})
main:Dropdown({Name="Позиция",Id="corner",Options=corners,Callback=refresh})
main:Slider({Name="Масштаб",Id="size",Min=75,Max=135,Default=100,Suffix="%",Callback=refresh})
main:Slider({Name="Непрозрачность",Id="opacity",Min=0,Max=100,Default=85,Suffix="%",Callback=refresh})
main:Slider({Name="Интервал",Id="gap",Min=0,Max=18,Default=4,Suffix=" px",Callback=refresh})

main:Toggle({Name="Индикатор",Description="Цветная метка перед показателями",Continue=true,Id="bars",Default=true,Callback=refresh})
local function paintBars()
    local custom=ui.Controls.barColor:Get()
    for _,item in ipairs({preview,overlay}) do
        for _,bar in ipairs(item.bars) do
            bar.BackgroundColor3=ui.Controls.follow:Get() and ui.Controls.accent:Get() or custom
        end
    end
end
main:Toggle({Name="Цвет меню",Id="follow",Default=true,Callback=paintBars})
main:ColorPicker({Name="Цвет без привязки",Id="barColor",Default=rgb(248,112,177),Callback=function()
    paintBars()
end})
main:Section("Быстрый доступ")
local function flip()
    enabled:Set(not enabled:Get())
end
main:Keybind({Name="Показать HUD",Id="key",Default="F",Action=flip})
main:Button({Name="Положение",Label="Редактор",Primary=false,Callback=function() editor:Select() end})

main:Toggle({Name="Частота кадров",Description="Счётчик производительности",Column="right",Continue=true,Id="fps",Default=true,Callback=refresh})
local interval=main:Slider({Name="Обновление",Min=.1,Max=2,Default=.5,Step=.1,Suffix=" с",Id="interval"})
local units=main:Toggle({Name="Подпись FPS",Id="units",Default=true})
local precision=main:Dropdown({Name="Точность",Id="digits",Options={"Целое","До десятых"}})
main:Toggle({Name="Часы",Description="Местное время устройства",Column="right",Continue=true,Id="clock",Default=true,Callback=refresh})
local timeFormat=main:Dropdown({Name="Формат",Id="timeFormat",Options={"24 часа","12 часов"}})
local secondsOn=main:Toggle({Name="Секунды",Id="seconds"})
main:Toggle({Name="Секундомер",Description="Отсчёт с момента запуска Astra",Column="right",Continue=true,Id="session",Callback=refresh})
local hours=main:Toggle({Name="Часы в таймере",Id="hours"})
local function resetTimer()
    start=os.clock()
    ui:Notify("Секундомер","Начат новый отсчёт")
end
main:Button({Name="Новый отсчёт",Label="Сбросить",Primary=false,Callback=resetTimer})

keys:Section("Сочетания клавиш")
keys:Text("RightShift сворачивает окно. Для смены клавиши нажмите на её название, затем нажмите новую клавишу.")
keys:Button({Name="Клавиша HUD",Label="К виджетам",Primary=false,Callback=function() main:Select() end})
keys:Section("Действия","right")
keys:Keybind({Name="Редактор HUD",Id="editKey",Default="F6",Action=function()
    if not ui.Menu.Visible then ui:Toggle() end
    editor:Select()
end})
keys:Keybind({Name="Сбросить таймер",Id="timerKey",Default="F7",Action=resetTimer})
keys:Keybind({Name="Профили",Id="profileKey",Default="F8",Action=function()
    if not ui.Menu.Visible then ui:Toggle() end
    settings:Select()
end})
editor:Section("Позиция виджета")
editor:Text("Перетащите панель по изображению. Её положение сохранится в профиле. В игре панель тоже можно двигать.")
editor:Button({Name="По центру",Label="Выровнять",Callback=function()
    posX:Set(.5)
    posY:Set(.5)
    ui.Controls.corner:Set("Свободно",true)
    refresh()
end})
editor:Button({Name="Посмотреть в игре",Label="Свернуть меню",Primary=false,Callback=function() ui:Toggle() end})
editor:Section("Видимость")
editor:Text("Включите нужные показатели во вкладке «Виджеты». Клавиша RightShift возвращает меню.")
editor:Button({Name="Параметры HUD",Label="К виджетам",Primary=false,Callback=function() main:Select() end})
local elapsed,frames=0,0
local function update(rate)
    local seconds=math.floor(os.clock()-start)
    local now=DateTime.now():ToLocalTime()
    local half=timeFormat:Get()=="12 часов"
    local hour=half and (now.Hour+11)%12+1 or now.Hour
    local clock=string.format("%02d:%02d",hour,now.Minute)
    if secondsOn:Get() then clock..=string.format(":%02d",now.Second) end
    if half then clock..=now.Hour>=12 and "p" or "a" end
    local timer=string.format("%02d:%02d",math.floor(seconds/60),seconds%60)
    if hours:Get() then timer=string.format("%02d:%02d:%02d",math.floor(seconds/3600),math.floor(seconds/60)%60,seconds%60) end
    for _,item in ipairs({preview,overlay}) do
        item.fields[1].Text=rate..(units:Get() and " FPS" or "")
        item.fields[2].Text=clock
        item.fields[3].Text=timer
    end
end
update("–")
refresh()
ui:Connect(ui.Menu:GetPropertyChangedSignal("Visible"),refresh)
ui:Connect(ui.Gui:GetPropertyChangedSignal("AbsoluteSize"),refresh)
ui:Connect(game:GetService("RunService").RenderStepped,function(dt)
    elapsed+=dt
    frames+=1
    if elapsed>=interval:Get() then
        update(string.format(precision:Get()=="Целое" and "%.0f" or "%.1f",frames/elapsed))
        elapsed,frames=0,0
    end
end)

style:Section("Цвет интерфейса")
local accent=style:ColorPicker({Name="Акцент",Id="accent",Accent=true,Inline=true,Callback=function(v) ui:SetAccent(v) paintBars() end})
local palette={rgb(164,116,255),rgb(255,118,154),rgb(255,146,86),rgb(114,178,255),rgb(85,211,184),rgb(218,225,131)}
local swatches=style:Panel("Палитра",72)
for i,color in ipairs(palette) do
    local b=Instance.new("TextButton")
    b.BorderSizePixel=0
    b.Text=""
    b.Position=px(18+(i-1)*59,16)
    b.Size=px(51,40)
    b.BackgroundColor3=color
    local corner=Instance.new("UICorner")
    corner.CornerRadius=UDim.new(0,6)
    corner.Parent=b
    b.Parent=swatches
    b.Activated:Connect(function() accent:Set(color) end)
end
style:Section("Материал","right")
style:Toggle({Name="Движение бликов",Id="motion",Default=true,Callback=function(on) ui:Motion(on) end})
style:Slider({Name="Яркость шёлка",Id="silk",Min=0,Max=100,Default=94,Suffix="%",Callback=function(v) ui:Silk(v/100) end})
style:Slider({Name="Размытие игры",Id="blur",Min=0,Max=30,Default=0,Callback=function(v) ui:Blur(v) end})
style:Section("Размер окна","right")
style:Dropdown({Name="Масштаб меню",Id="menuZoom",Options={"100%","90%","115%","130%"},Callback=function(v)
    ui:Zoom(tonumber(v:match("%d+"))/100)
end})
notifications:Section("Уведомления")
local message=notifications:Input({Name="Текст",Id="message",Default="Профиль обновлён"})
local duration=notifications:Slider({Name="Длительность",Id="duration",Min=1,Max=10,Step=.5,Default=3,Suffix=" с"})
notifications:Section("Предпросмотр","right")
notifications:Button({Name="Проверка",Label="Показать",Callback=function() ui:Notify("Astra",message:Get(),duration:Get()) end})

settings:Section("Локальный профиль")
local name=settings:Input({Name="Имя файла",Id="filename",Default="silk",Save=false})
local function report(verb,ok,err)
    if ok then ui:Notify(verb,"Astra_"..name:Get()..".json")
    else ui:Notify("Ошибка",(tostring(err):gsub("^.-:%d+: ",""))) end
end
settings:Button({Name="Текущие настройки",Label="Сохранить",Callback=function() report("Сохранено",ui:Save(name:Get())) end})
settings:Button({Name="Из файла",Label="Загрузить",Primary=false,Callback=function() report("Загружено",ui:Load(name:Get())) end})
settings:Text("Латинские буквы, цифры, дефис и подчёркивание. Сохранение заменит файл с тем же именем.")
settings:Section("Исходные настройки","right")
ui.AfterImport=function() refresh() paintBars() end
local defaults=ui:Export()
settings:Text("Сброс вернёт начальные цвета, клавиши и параметры HUD. Файлы профилей сохранятся.")
settings:Button({Name="Настройки меню",Label="Сбросить",Primary=false,Callback=function()
    ui:Import(defaults)
    ui:Notify("Astra","Настройки сброшены")
end})
