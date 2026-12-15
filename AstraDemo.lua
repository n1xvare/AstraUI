-- Astra UI | Roblox client | optional locally cached artwork
local UIS = game:GetService("UserInputService")
local Tween = game:GetService("TweenService")
local JSON = game:GetService("HttpService")
local rgb, px, dim = Color3.fromRGB, UDim2.fromOffset, UDim2.new
local ink, muted = rgb(241,241,243), rgb(171,173,184)
local base, rail, card, field = rgb(10,9,16), rgb(16,14,24), rgb(12,11,19), rgb(37,34,49)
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
local Astra={Version="2.0"}
-- Artwork is optional. Only the two versioned PNGs are fetched.
local assets={silk="silk-v1.png",lake="lake-v1.png"}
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
    local accent=opts.Accent or rgb(164,116,255)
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
    local root=box(gui,dim(.5,0,.5,0),px(824,562),base,14)
    root.AnchorPoint=Vector2.new(.5,.5)
    root.Active=true
    root.Name="Menu"
    win.Menu=root
    local scale=make("UIScale",root)
    outline(root,rgb(64,65,72))
    local width,height,compact=962,546,false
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
    local silk=win:Artwork(root,"silk",14)
    silk.ScaleType=Enum.ScaleType.Stretch
    silk.ImageTransparency=.16
    local sheen=make("UIGradient",silk,{Rotation=24})
    local wave=Tween:Create(sheen,TweenInfo.new(7,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),
        {Offset=Vector2.new(.46,.06)})
    sheen.Offset=Vector2.new(-.46,-.06)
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
            ColorSequenceKeypoint.new(0,Color3.fromHSV((h-.07)%1,s,v)),
            ColorSequenceKeypoint.new(.4,c:Lerp(ink,.32)),
            ColorSequenceKeypoint.new(.7,secondary),
            ColorSequenceKeypoint.new(1,c)})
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
    local top=box(root,px(0,0),dim(1,0,0,60),base,13)
    top.BackgroundTransparency=.37
    local side=box(root,px(0,61),px(160,400),base)
    side.BackgroundTransparency=.32
    box(side,px(159,0),dim(0,1,1,0),ink).BackgroundTransparency=.91
    label(side,"МЕНЮ",px(20,12),px(108,24),11,muted,true)
    local quick=make("Frame",side,{Position=dim(0,0,1,-94),Size=px(158,94)})
    label(quick,"АКЦЕНТ",px(20,0),px(106,25),11,muted,true)
    for i,c in ipairs({rgb(164,116,255),rgb(70,191,255),rgb(252,104,141),rgb(255,142,74)}) do
        local swatch=button(quick,"",px(20+(i-1)*33,36),px(20,20),c,function()
            if win.AccentControl then win.AccentControl:Set(c) else win:SetAccent(c) end
        end)
        swatch:FindFirstChild("UICorner").CornerRadius=UDim.new(1,0)
        local ring=outline(swatch)
        ring.Thickness=2
        tint(function(v) ring.Color=v:ToHex()==c:ToHex() and ink or base end)
    end
    local divider=box(top,px(0,60),dim(1,0,0,1),edge)
    local brand=make("Frame",top,{Size=px(150,60)})
    local function symbol(on,x,y)
        for i=0,2 do
            local bar=box(on,px(x+i*8,y+4*math.abs(i-1)),px(5,22-8*math.abs(i-1)),accent,2)
            bar.Rotation=24
            tint(function(c) bar.BackgroundColor3=c end)
        end
    end
    symbol(brand,24,19)
    label(brand,opts.Title or "Astra",px(58,0),px(88,60),21,ink,true)
    local nav=scrolling(root,px(8,102),px(146,230))
    divider.BackgroundTransparency=.45
    nav.ScrollBarThickness=0
    local search=input(top,"Поиск",px(15,15),px(133,30))
    search.BackgroundTransparency=.27
    search.TextXAlignment=Enum.TextXAlignment.Left
    search.BackgroundColor3=rail
    make("UIPadding",search,{PaddingLeft=UDim.new(0,32),PaddingRight=UDim.new(0,6)})
    local lens=box(top,px(26,24),px(10,10),rail,5)
    outline(lens,muted)
    local handle=box(top,px(33,34),px(6,1),muted)
    handle.Rotation=45
    local border=outline(search)
    search.Focused:Connect(function() border.Color=accent end)
    search.FocusLost:Connect(function() border.Color=edge end)
    local badge=button(gui,"",dim(0,12,.5,-21),px(42,42),base,function() win:Toggle() end)
    symbol(badge,10,10)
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
    local mini=button(top,"",dim(1,-88,0,13),px(34,34),base,function() win:Toggle() end)
    line(mini,11,17,12,2,muted)
    mini.BackgroundTransparency=1
    local close=button(top,"",dim(1,-50,0,13),px(34,34),base,function() win:Destroy() end)
    close.BackgroundTransparency=1
    for _,a in ipairs({45,-45}) do line(close,10,16,14,2,muted).Rotation=a end
    local foot=box(root,dim(0,0,1,-40),dim(1,0,0,40),base,12)
    foot.BackgroundTransparency=.25
    box(foot,px(0,0),dim(1,0,0,1),edge)
    local led=box(foot,px(22,17),px(7,7),accent,4)
    tint(function(c) led.BackgroundColor3=c end)
    local status=label(foot,opts.Status or "Astra UI  "..Astra.Version,px(39,0),dim(1,-245,1,0),13,muted)
    local fullStatus,shortStatus=status.Text,status.Text
    function win:Status(text,short)
        fullStatus,shortStatus=text,short or text
        status.Text=compact and shortStatus or fullStatus
    end
    local keyLabel=label(foot,hotkey.Name,dim(1,-183,0,10),px(84,21),12,ink,true)
    keyLabel.TextXAlignment=Enum.TextXAlignment.Center
    round(keyLabel,4)
    outline(keyLabel)
    label(foot,"Свернуть",dim(1,-87,0,0),px(80,40),13,muted)
    local function fit()
        local v=gui.AbsoluteSize
        if v.X<1 or v.Y<1 then return end
        compact=v.X<790 and v.Y>v.X*.8
        width=if compact then 422 else 962
        scale.Scale=math.min(1,(v.X-12)/width,math.max(.85,(v.Y-12)/546))
        scale.Scale=math.max(.1,math.min(scale.Scale,(v.Y-12)/300))
        height=math.clamp(math.floor((v.Y-12)/scale.Scale),300,compact and 900 or 546)
        root.Size=px(width,height)
        root.Position=dim(.5,0,.5,0)
        divider.Position=px(0,compact and 116 or 60)
        status.Text=compact and shortStatus or fullStatus
        side.Visible=not compact
        quick.Visible=height>=422
        brand.Position=if compact then px(0,0) else dim(.5,-64,0,0)
        local searchX=if compact then 159 else 15
        search.Position=px(searchX,15)
        lens.Position=px(searchX+11,24)
        handle.Position=px(searchX+18,34)
        side.Size=px(160,height-101)
        nav.ScrollingDirection=compact and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y
        nav.Position=if compact then px(16,56) else px(9,102)
        nav.Size=if compact then px(390,61) else px(146,height-150-(quick.Visible and 94 or 0))
        nav.CanvasPosition=Vector2.zero
        for _,t in ipairs(tabs) do t:Arrange() t:Layout() end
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
    local grip=make("Frame",top,{Position=px(156,0),Size=dim(1,-252,1,0)})
    grip.Visible=not compact
    watch(gui:GetPropertyChangedSignal("AbsoluteSize"),function() grip.Visible=not compact end)
    draggable(grip,move)
    draggable(foot,move)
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
        if index%4==0 then
            for _,x in ipairs({0,9}) do for _,y in ipairs({0,9}) do stroke(x,y,6,6) end end
        elseif index%4==1 then
            stroke(0,1,16,2) stroke(0,1,2,11) stroke(14,1,2,11)
            stroke(0,10,16,2) stroke(7,12,2,3) stroke(4,14,8,2)
        elseif index%4==2 then
            for j=0,2 do stroke(0,2+j*5,16,1) stroke(j==1 and 9 or 3,j*5,3,5) end
        else
            stroke(0,3,16,2) stroke(0,4,2,10) stroke(14,4,2,10)
            stroke(0,13,16,2) stroke(0,1,7,2)
        end
        function tab:Arrange()
            local span=#tabs>=4 and 97 or 128
            nav.CanvasSize=if compact then px(#tabs*span,0) else px(0,#tabs*46)
            nav.ScrollBarThickness=(compact and #tabs>4 or not compact and #tabs*46>nav.Size.Y.Offset) and 2 or 0
            b.Position=if compact then px(index*span,5) else px(0,index*46)
            b.Size=if compact then px(span-3,48) else px(140,40)
            caption.TextSize=compact and 12 or 14
            icon.Visible=not compact
            caption.Position=px(compact and 0 or 38,0)
            caption.Size=dim(1,compact and 0 or -40,1,0)
            caption.TextXAlignment=compact and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
            mark.Position=if compact then px(14,46) else px(0,10)
            mark.Size=if compact then px(span-31,2) else px(3,20)
        end
        function tab:Style(c)
            local selected=active==self
            mark.Visible=selected
            mark.BackgroundColor3=c
            animate(b,{BackgroundColor3=base:Lerp(c,.32),BackgroundTransparency=selected and .34 or 1})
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
            local y=compact and 117 or 61
            self.Page.Position=px(compact and 0 or 160,y)
            self.Page.Size=px(compact and width or width-160,height-y-40)
            local q=active==self and lower(search.Text) or ""
            local cursor={12,12}
            for _,g in ipairs(self.Groups) do
                local column=compact and 1 or g.column
                local all=q=="" or matches(g.title,q)
                local h=g.header
                local visible=0
                for _,item in ipairs(g.rows) do
                    local show=all or matches(item.text,q)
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
                    h+=g.pad
                    g.frame.Position=px((compact and 20 or 13)+(column-1)*394,cursor[column])
                    g.frame.Size=px(382,h)
                    cursor[column]+=h+9
                end
            end
            local bottom=math.max(cursor[1],cursor[2])
            self.Page.CanvasSize=px(0,bottom)
            empty.Visible=bottom==12 and q~=""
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
                else Vector2.new(0,math.max(0,index*46+40-nav.Size.Y.Offset)*scale.Scale)
        end
        if not active then tab:Select() end
        local group
        local function newGroup(text,column,custom)
            local f=box(tab.Page,px(0,0),px(382,0),card,7)
            local g={frame=f,title=lower(text),column=column=="right" and 2 or 1,
                rows={},header=text~="" and 46 or 0,pad=custom and 0 or 6}
            table.insert(tab.Groups,g)
            group=g
            f.BackgroundTransparency=custom and .22 or .29
            outline(f,ink).Transparency=.89
            if text~="" then
                local titleLabel=label(f,text,px(18,0),px(344,46),16,ink,true)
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
            rule.BackgroundTransparency=.87
            table.insert(group.rows,{frame=f,text=lower(text),rule=rule})
            tab:Layout()
            if w then return f,label(f,text,px(18,0),px(w,math.min(44,h)),14,ink) end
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
            else outline(b) end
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
                l.Position=px(16,11)
                l.Size=px(286,20)
                label(f,o.Description,px(16,32),px(292,22),13,muted)
                group=nil
            end
            local c
            local track=box(f,px(332,h/2-9),px(34,18),edge,9)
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
            local hit=button(f,"",px(0,0),px(382,h),card,function() c:Set(not c:Get()) end)
            hit.BackgroundTransparency=1
            c=bind("Toggle",o,f,o.Default or false,function(v) assert(type(v)=="boolean") return v end,function(v)
                shine.Enabled=v
                glow.Color=accent
                glow.Transparency=v and .86 or 1
                animate(track,{BackgroundColor3=v and rgb(255,255,255) or edge})
                animate(dot,{Position=px(v and 19 or 3,3),BackgroundColor3=v and ink or muted})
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
            local edit=input(f,"",px(307,9),px(63,26))
            edit.BackgroundTransparency=.76
            edit.TextSize=13
            edit.Font=Enum.Font.Code
            local hit=make("Frame",f,{Position=px(198,9),Size=px(100,26)})
            local lane=box(hit,px(0,11),px(100,4),edge,2)
            local fill=box(lane,px(0,0),px(0,4),accent,2)
            make("UIGradient",fill,{Transparency=NumberSequence.new(.38,0)})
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
                fill.BackgroundColor3=accent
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
            local caption=label(b,"",px(12,0),px(148,30),13,ink)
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
local main=ui:Tab("Виджеты")
local editor=ui:Tab("Редактор")
local style=ui:Tab("Оформление")
local settings=ui:Tab("Профили")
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
    for i=1,3 do fields[i]=text(frame,0,0,68,34,"",rgb(248,248,250),13) end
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
        local w=showBars and 32 or 6
        for _,bar in ipairs(item.bars) do bar.Visible=showBars end
        for i,field in ipairs(item.fields) do
            field.Visible=flags[i]
            if flags[i] then
                field.Position=px(w,0)
                w+=68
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
ui.AfterImport=refresh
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
local enabled=main:Toggle({Name="Игровая панель",Description="Показывать HUD при свёрнутом меню",Id="enabled",Default=true,Callback=refresh})
main:Section("Вид панели")
main:Dropdown({Name="Расположение",Id="corner",Options=corners,Callback=refresh})
main:Slider({Name="Масштаб",Id="size",Min=75,Max=135,Default=100,Suffix="%",Callback=refresh})
main:Slider({Name="Плотность фона",Id="opacity",Min=0,Max=100,Default=85,Suffix="%",Callback=refresh})
main:Section("Управление")
main:Keybind({Name="Переключить HUD",Id="key",Default="F",Action=function() enabled:Set(not enabled:Get()) end})
main:Button({Name="Свободная позиция",Label="Открыть редактор",Callback=function() editor:Select() end})
main:Toggle({Name="Частота кадров",Description="Средний FPS за интервал измерения",Column="right",Id="fps",Default=true,Callback=refresh})
main:Toggle({Name="Часы",Description="Местное время устройства",Column="right",Id="clock",Default=true,Callback=refresh})
main:Toggle({Name="Секундомер",Description="Время с момента запуска Astra",Column="right",Id="session",Callback=refresh})
main:Section("Формат показателей","right")
local interval=main:Slider({Name="Интервал FPS",Min=.1,Max=2,Default=.5,Step=.1,Suffix=" с",Id="interval"})
local secondsOn=main:Toggle({Name="Секунды на часах",Id="seconds"})
main:Toggle({Name="Цветной индикатор",Id="bars",Default=true,Callback=refresh})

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
local start=os.clock()
local elapsed,frames=0,0
local function update(rate)
    local seconds=math.floor(os.clock()-start)
    local now=DateTime.now():ToLocalTime()
    local clock=string.format("%02d:%02d",now.Hour,now.Minute)
    if secondsOn:Get() then clock..=string.format(":%02d",now.Second) end
    local timer=string.format("%02d:%02d",math.floor(seconds/60),seconds%60)
    for _,item in ipairs({preview,overlay}) do
        item.fields[1].Text=rate.." FPS"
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
        update(tostring(math.round(frames/elapsed)))
        elapsed,frames=0,0
    end
end)

style:Section("Цвет интерфейса")
local accent=style:ColorPicker({Name="Акцент",Id="accent",Accent=true,Inline=true,Callback=function(v) ui:SetAccent(v) end})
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
style:Slider({Name="Яркость шёлка",Id="silk",Min=0,Max=100,Default=84,Suffix="%",Callback=function(v) ui:Silk(v/100) end})
style:Slider({Name="Размытие игры",Id="blur",Min=0,Max=30,Default=0,Callback=function(v) ui:Blur(v) end})
style:Section("Уведомления","right")
local message=style:Input({Name="Текст",Id="message",Default="Профиль обновлён"})
local duration=style:Slider({Name="Длительность",Id="duration",Min=1,Max=10,Step=.5,Default=3,Suffix=" с"})
style:Button({Name="Проверка",Label="Показать",Callback=function() ui:Notify("Astra",message:Get(),duration:Get()) end})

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
local defaults=ui:Export()
settings:Text("Сброс вернёт начальные цвета, клавиши и параметры HUD. Файлы профилей сохранятся.")
settings:Button({Name="Настройки меню",Label="Сбросить",Primary=false,Callback=function()
    ui:Import(defaults)
    ui:Notify("Astra","Настройки сброшены")
end})
