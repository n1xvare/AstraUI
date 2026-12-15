-- Astra UI | Roblox client | no external assets
local UIS = game:GetService("UserInputService")
local Tween = game:GetService("TweenService")
local JSON = game:GetService("HttpService")
local rgb, px, dim = Color3.fromRGB, UDim2.fromOffset, UDim2.new
local ink, muted = rgb(241,243,252), rgb(161,167,191)
local base, rail, card, field = rgb(16,18,27), rgb(22,24,36), rgb(30,33,47), rgb(43,47,65)
local dark = rgb(12,15,23)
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
    make("UICorner",obj,{CornerRadius=UDim.new(0,r or 9)})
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
        TextColor3=ink,Font=bold,AutoButtonColor=false,BackgroundTransparency=0,BackgroundColor3=color}))
    local glow = round(make("Frame",b,{Size=dim(1,0,1,0),BackgroundColor3=ink}))
    b.MouseEnter:Connect(function() animate(glow,{BackgroundTransparency=.93}) end)
    b.MouseLeave:Connect(function() animate(glow,{BackgroundTransparency=1}) end)
    b.Activated:Connect(fn)
    return b
end
local function stack(parent,pos,size,gap)
    local s=make("ScrollingFrame",parent,{Position=pos,Size=size,CanvasSize=px(0,0),
        AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=3,ScrollBarImageColor3=muted,
        ScrollingDirection=Enum.ScrollingDirection.Y})
    make("UIListLayout",s,{Padding=UDim.new(0,gap),SortOrder=Enum.SortOrder.LayoutOrder})
    return s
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
local Astra={Version="1.0"}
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
    local active,capture,drag,dead
    local accent=opts.Accent or rgb(115,230,202)
    local hotkey=opts.Key or Enum.KeyCode.RightShift
    local function watch(signal,fn)
        table.insert(connections,signal:Connect(fn))
    end
    local function cleanup()
        dead=true
        for _,c in ipairs(connections) do c:Disconnect() end
        drag,capture=nil,nil
    end
    gui.Destroying:Connect(cleanup)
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
    local root=box(gui,dim(.5,0,.5,0),px(760,492),base,16)
    root.AnchorPoint=Vector2.new(.5,.5)
    local scale=make("UIScale",root)
    make("UIStroke",root,{Color=field,Thickness=1.5})
    local function fit()
        local v=gui.AbsoluteSize
        scale.Scale=math.max(.1,math.min(1.15,(v.X-16)/760,(v.Y-16)/492))
        root.Position=dim(.5,0,.5,0)
    end
    watch(gui:GetPropertyChangedSignal("AbsoluteSize"),fit)
    fit()
    local side=box(root,px(8,8),px(182,476),rail,12)
    local logo=label(side,"✦",px(15,10),px(36,42),31,accent,true)
    label(side,opts.Title or "ASTRA",px(55,12),px(120,36),19,ink,true)
    label(side,"МЕНЮ",px(19,70),px(145,20),11,muted,true)
    local nav=stack(side,px(10,100),px(165,314),6)
    box(side,px(16,422),px(150,1),field)
    label(side,hotkey.Name.."  ·  Скрыть",px(16,430),px(158,36),12,muted)
    local header=label(root,"",px(214,18),px(216,44),23,ink,true)
    local search=input(root,"Поиск по вкладке",px(438,22),px(192,36))
    local badge=button(gui,"✦",dim(0,14,.5,-22),px(44,44),accent,function() win:Toggle() end)
    badge.TextSize=25
    badge.TextColor3=dark
    badge.Visible=false
    tint(function(c) logo.TextColor3=c badge.BackgroundColor3=c end)
    function win:Toggle()
        root.Visible=not root.Visible
        badge.Visible=not root.Visible
        drag=nil
        if capture then capture:Refresh() capture=nil end
        if search:IsFocused() then search:ReleaseFocus() end
    end
    button(root,"—",px(648,22),px(38,36),card,function() win:Toggle() end)
    button(root,"×",px(694,22),px(38,36),card,function() win:Destroy() end).TextSize=21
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
    draggable(header,function(origin)
        local p=root.Position
        return function(pos)
            local v=gui.AbsoluteSize
            local x,y=math.max(0,v.X/2-380*scale.Scale),math.max(0,v.Y/2-246*scale.Scale)
            root.Position=dim(.5,math.clamp(p.X.Offset+pos.X-origin.X,-x,x),.5,math.clamp(p.Y.Offset+pos.Y-origin.Y,-y,y))
        end
    end)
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
            if key==hotkey then win:Toggle() return end
            for _,c in pairs(win.Controls) do
                if c.Kind=="Key" and c:Get()==key.Name then fire(c.Action,key) end
            end
        end
    end)
    local toast=box(gui,dim(1,-316,1,-88),px(300,72),rail,12)
    toast.Visible=false
    local title=label(toast,"",px(16,6),px(270,24),15,accent,true)
    local msg=label(toast,"",px(16,29),px(270,36),13)
    msg.TextWrapped=true
    tint(function(c) title.TextColor3=c end)
    local serial=0
    function win:Notify(name,body,seconds)
        serial+=1
        local n=serial
        title.Text,msg.Text,toast.Visible=name,body or "",true
        task.delay(seconds or 3,function() if not dead and serial==n then toast.Visible=false end end)
    end
    local function filter()
        if not active then return end
        local q=lower(search.Text)
        for _,row in ipairs(active.Rows) do
            row.frame.Visible=q=="" or string.find(row.text,q,1,true)~=nil
        end
        active.Page.CanvasPosition=Vector2.zero
    end
    search:GetPropertyChangedSignal("Text"):Connect(filter)
    function win:Tab(name)
        local tab={Rows={},Page=stack(root,px(214,80),px(526,390),9)}
        table.insert(tabs,tab)
        tab.Page.Visible=false
        local b=button(nav,"    "..name,px(0,0),px(158,40),rail,function() tab:Select() end)
        b.TextXAlignment=Enum.TextXAlignment.Left
        local mark=box(b,px(0,9),px(3,22),accent,2)
        function tab:Style(c)
            local selected=active==self
            mark.Visible=selected
            mark.BackgroundColor3=c
            b.TextColor3=selected and c or muted
            b.BackgroundColor3=selected and rail:Lerp(c,.13) or rail
        end
        tint(function(c) tab:Style(c) end)
        function tab:Select()
            if active then active.Page.Visible=false end
            active=self
            header.Text=name
            self.Page.Visible=true
            search.Text=""
            filter()
            for _,t in ipairs(tabs) do t:Style(accent) end
        end
        if not active then tab:Select() end
        local function row(text,h,w)
            local f=box(tab.Page,px(0,0),px(518,h or 54),card,10)
            f.LayoutOrder=#tab.Rows+1
            local l=label(f,text,px(16,0),px(w or 280,math.min(h or 54,54)),14,ink,true)
            table.insert(tab.Rows,{frame=f,text=lower(text)})
            return f,l
        end
        local function bind(kind,o,f,default,normalize,render)
            local key=o.Id or o.Name
            assert(key and not win.Controls[key],"Duplicate or missing ID: "..tostring(key))
            local c={Kind=kind,Frame=f,Action=o.Action}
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
        function tab:Section(text)
            local f,l=row(text,29,480)
            f.BackgroundTransparency=1
            l.Position=px(3,0)
            l.TextSize=12
            tint(function(c) l.TextColor3=c end)
            return l
        end
        function tab:Text(text)
            local f,l=row(text,66,486)
            l.Size=px(486,66)
            l.TextWrapped=true
            l.TextColor3=muted
            l.Font=Enum.Font.Gotham
            return l
        end
        function tab:Button(o)
            local f=row(o.Name,54,340)
            local b=button(f,o.Label or "Запустить",px(366,10),px(138,34),accent,function() fire(o.Callback) end)
            b.TextColor3=dark
            tint(function(c) b.BackgroundColor3=c end)
            return b
        end
        function tab:Toggle(o)
            local f=row(o.Name,54,420)
            local c
            local track=box(f,px(454,14),px(48,26),field,14)
            local dot=box(track,px(4,4),px(18,18),ink,10)
            button(f,"",px(0,0),px(518,54),card,function() c:Set(not c:Get()) end).BackgroundTransparency=1
            c=bind("Toggle",o,f,o.Default or false,function(v) assert(type(v)=="boolean") return v end,function(v)
                animate(track,{BackgroundColor3=v and accent or field})
                animate(dot,{Position=px(v and 26 or 4,4),BackgroundColor3=v and dark or ink})
            end)
            tint(function() c:Refresh() end)
            return c
        end
        local function bar(f,y,change)
            local hit=make("Frame",f,{Position=px(18,y),Size=px(482,26)})
            local lane=box(hit,px(0,10),px(482,6),field,3)
            local fill=box(lane,px(0,0),px(0,6),accent,3)
            local dot=box(lane,px(0,-4),px(14,14),ink,7)
            draggable(hit,function()
                return function(p)
                    change(math.clamp((p.X-hit.AbsolutePosition.X)/math.max(1,hit.AbsoluteSize.X),0,1))
                end
            end)
            return function(t,color)
                fill.Size=dim(t,0,1,0)
                fill.BackgroundColor3=color
                dot.Position=dim(t,-7,0,-4)
            end
        end
        function tab:Slider(o)
            local lo,hi,step=o.Min or 0,o.Max or 100,o.Step or 1
            assert(hi>lo and step>0)
            local f,l=row(o.Name,72,350)
            l.Size=px(350,42)
            local read=label(f,"",px(372,0),px(128,42),14,accent,true)
            read.TextXAlignment=Enum.TextXAlignment.Right
            local c
            local draw=bar(f,37,function(t) c:Set(lo+t*(hi-lo)) end)
            c=bind("Slider",o,f,o.Default or lo,function(v)
                assert(type(v)=="number" and v==v)
                if v>=hi then return hi end
                return math.clamp(lo+math.round((v-lo)/step)*step,lo,hi)
            end,function(v)
                read.Text=string.format("%.7g",v)..(o.Suffix or "")
                read.TextColor3=accent
                draw((v-lo)/(hi-lo),accent)
            end)
            tint(function() c:Refresh() end)
            return c
        end
        function tab:Input(o)
            local f=row(o.Name,54,220)
            local edit=input(f,o.Placeholder or "Введите текст",px(248,10),px(254,34))
            local c=bind("Input",o,f,o.Default or "",function(v) assert(type(v)=="string") return v end,function(v) edit.Text=v end)
            edit.FocusLost:Connect(function() c:Set(edit.Text) end)
            return c
        end
        function tab:Dropdown(o)
            assert(#o.Options>0)
            local f=row(o.Name,54,230)
            local list=stack(f,px(12,54),px(494,math.min(4,#o.Options)*38),4)
            list.Visible=false
            local function expand(open)
                list.Visible=open
                f.Size=px(518,open and 62+list.Size.Y.Offset or 54)
            end
            local b=button(f,"",px(256,10),px(246,34),field,function() expand(not list.Visible) end)
            local c=bind("Dropdown",o,f,o.Default or o.Options[1],function(v)
                assert(table.find(o.Options,v),"Invalid option") return v
            end,function(v) b.Text=v.."   ▾" expand(false) end)
            for _,v in ipairs(o.Options) do
                button(list,v,px(0,0),px(486,34),field,function() c:Set(v) end)
            end
            return c
        end
        function tab:Keybind(o)
            local f=row(o.Name,54,300)
            local c
            local b=button(f,"",px(326,10),px(176,34),field,function()
                if capture then capture:Refresh() end
                capture=c
                b.Text="Нажмите клавишу"
            end)
            c=bind("Key",o,f,o.Default or "F",function(v)
                assert(type(v)=="string" and Enum.KeyCode[v] and v~=hotkey.Name and v~="Unknown" and v~="Escape")
                return v
            end,function(v) b.Text=v end)
            return c
        end
        function tab:ColorPicker(o)
            local f=row(o.Name,148,324)
            local chip=box(f,px(456,12),px(46,30),ink,8)
            local hex=label(f,"",px(350,0),px(100,54),14,muted,true)
            local c
            local channels={0,0,0}
            local draws={}
            local colors={rgb(255,116,128),rgb(111,229,161),rgb(112,164,255)}
            for i=1,3 do
                draws[i]=bar(f,48+(i-1)*30,function(t)
                    channels[i]=math.round(t*255)
                    c:Set(rgb(table.unpack(channels)))
                end)
            end
            c=bind("Color",o,f,o.Default or accent,function(v)
                assert(typeof(v)=="Color3") return v
            end,function(v)
                chip.BackgroundColor3=v
                hex.Text="#"..v:ToHex():upper()
                for i,x in ipairs({v.R,v.G,v.B}) do
                    channels[i]=math.round(x*255)
                    draws[i](x,colors[i])
                end
            end)
            return c
        end
        return tab
    end
    function win:Export()
        local data={}
        for id,c in pairs(self.Controls) do
            data[id]=if c.Kind=="Color" then c:Get():ToHex() else c:Get()
        end
        return JSON:JSONEncode(data)
    end
    function win:Import(str,silent)
        local data=JSON:JSONDecode(str)
        assert(type(data)=="table","Invalid profile")
        local changes={}
        for id,v in pairs(data) do
            local c=self.Controls[id]
            if c then
                if c.Kind=="Color" then v=Color3.fromHex(v) end
                table.insert(changes,{c,c.Normalize(v)})
            end
        end
        for _,pair in ipairs(changes) do pair[1]:Set(pair[2],silent) end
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
local ui=Astra.new({Title="ASTRA",Id="Demo"})
local main=ui:Tab("Главная")
local style=ui:Tab("Оформление")
local settings=ui:Tab("Профили")
main:Section("01    /    ДОБРО ПОЖАЛОВАТЬ")
main:Text("Потяните за заголовок вкладки, чтобы переместить окно. RightShift скрывает меню. Вернуть его можно также кнопкой со звездой.")
local enabled=main:Toggle({Name="Уведомления",Default=true})
local duration=main:Slider({Name="Время показа",Min=1,Max=10,Step=.5,Default=3,Suffix=" с"})
local message=main:Input({Name="Сообщение",Default="Привет от Astra!"})
local function show()
    if enabled:Get() then ui:Notify("Astra UI",message:Get(),duration:Get()) end
end
main:Button({Name="Проверить уведомление",Label="Показать",Callback=show})
main:Keybind({Name="Быстрый показ",Default="F",Action=show})
style:Section("02    /    ПАЛИТРА")
local palette={["Мята"]=Color3.fromRGB(115,230,202),["Сирень"]=Color3.fromRGB(187,161,255),["Манго"]=Color3.fromRGB(255,188,106),["Лёд"]=Color3.fromRGB(114,198,255)}
local color=style:ColorPicker({Name="Акцент",Callback=function(v) ui:SetAccent(v) end})
style:Text("Ползунки регулируют красный, зелёный и синий каналы. Изменения сразу применяются ко всем вкладкам.")
local preset=style:Dropdown({Name="Готовые цвета",Options={"Мята","Сирень","Манго","Лёд"}})
style:Button({Name="Заменить акцент",Label="Применить",Callback=function() color:Set(palette[preset:Get()]) end})
settings:Section("03    /    ЛОКАЛЬНЫЕ ФАЙЛЫ")
settings:Text("Имя профиля может содержать латинские буквы, цифры, дефис и подчёркивание. Сохранение заменяет файл с тем же именем.")
local profileName=settings:Input({Name="Профиль",Default="demo"})
local function result(ok,err)
    ui:Notify(ok and "Готово" or "Ошибка",ok and ("Astra_"..profileName:Get()..".json") or tostring(err))
end
settings:Button({Name="Записать настройки",Label="Сохранить",Callback=function() result(ui:Save(profileName:Get())) end})
settings:Button({Name="Восстановить настройки",Label="Загрузить",Callback=function() result(ui:Load(profileName:Get())) end})

