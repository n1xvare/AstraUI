-- Project Exora | Local UI study. Use only the sample code DEMO.
-- No credential service, logging, or persistence of user input.
local UIS=game:GetService("UserInputService")
local GuiService=game:GetService("GuiService")
local Tween=game:GetService("TweenService")
local px,dim,vec,rgb=UDim2.fromOffset,UDim2.new,Vector2.new,Color3.fromRGB
local function make(class,parent,p)
    local obj=Instance.new(class)
    for k,v in pairs(p) do obj[k]=v end
    obj.Parent=parent
    return obj
end
local function surface(class,parent,name,x,y,w,h)
    return make(class,parent,{Name=name,Position=px(x,y),Size=px(w,h),
        BackgroundTransparency=1,BorderSizePixel=0})
end
local function panel(parent,name,x,y,w,h,color,r)
    local f=surface("Frame",parent,name,x,y,w,h)
    if color then f.BackgroundColor3=color f.BackgroundTransparency=0 end
    if r then make("UICorner",f,{CornerRadius=UDim.new(0,r)}) end
    return f
end
-- The loader uses compact title metrics and medium weight at small sizes.
-- Both families ship with Roblox, so the first frame needs no font download.
local arimo=Font.fromEnum(Enum.Font.Arimo).Family
local face={
    heading=Font.new(arimo,Enum.FontWeight.Bold),
    subheading=Font.new(arimo,Enum.FontWeight.SemiBold),
    body=Font.new(arimo,Enum.FontWeight.Regular),
    medium=Font.new(Font.fromEnum(Enum.Font.Roboto).Family,Enum.FontWeight.Medium),
}
local function label(parent,str,x,y,w,h,size,c,style)
    local l=surface("TextLabel",parent,"Caption",x,y,w,h)
    l.Text=str
    l.TextColor3=c
    l.TextSize=size
    if typeof(style)=="Font" then
        l.FontFace=style
    else
        l.Font=style and Enum.Font.GothamBold or Enum.Font.Roboto
    end
    return l
end
local function fade(obj,alpha)
    Tween:Create(obj,TweenInfo.new(.14,Enum.EasingStyle.Quad),{BackgroundTransparency=alpha}):Play()
end

local parent
if type(gethui)=="function" then
    local ok,container=pcall(gethui)
    if ok then parent=container end
end
parent=parent or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local previous=parent:FindFirstChild("ProjectVectorDemo")
if previous then previous:Destroy() end
local id="ProjectExoraDemo"
local old=parent:FindFirstChild(id)
if old then old:Destroy() end
local gui=make("ScreenGui",parent,{Name=id,ResetOnSpawn=false,DisplayOrder=110,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local root=panel(gui,"Exora",0,0,410,385)
root.AnchorPoint=vec(.5,.5)
root.Active=true
local scale=make("UIScale",root,{Scale=1})
local drag,dead
local connections={}
local function connect(event,fn)
    table.insert(connections,event:Connect(fn))
end
gui.Destroying:Connect(function()
    dead=true
    for _,c in ipairs(connections) do c:Disconnect() end
end)
local width,height=378,355
local stage="Login"
local function tween(obj,seconds,props)
    local t=Tween:Create(obj,TweenInfo.new(seconds,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props)
    t:Play()
    return t
end
local resizing,shadowMotion
local menuZoom=1
local function fit()
    if resizing then resizing:Cancel() end
    local viewport=gui.AbsoluteSize
    scale.Scale=math.clamp(math.min(viewport.X/width,viewport.Y/height),.1,stage=="Menu" and menuZoom or 1)
    local corner=stage=="Menu"
    local x=corner and math.max(0,(viewport.X-width*scale.Scale)/2-12) or 0
    local y=corner and -math.max(0,(viewport.Y-height*scale.Scale)/2-12) or 0
    root.Position=dim(.5,x,.5,y)
    drag=nil
end
connect(gui:GetPropertyChangedSignal("AbsoluteSize"),fit)
fit()

local bg=rgb(18,17,22)
local function page(name,w,h,clear)
    local p=surface("CanvasGroup",root,name,0,0,w,h)
    p.AnchorPoint=vec(.5,.5)
    p.Position=dim(.5,0,.5,0)
    p.Visible=false
    if not clear then
        p.BackgroundTransparency=0
        p.BackgroundColor3=bg
        make("UICorner",p,{CornerRadius=UDim.new(0,16)})
    end
    return p
end
-- One shared silhouette keeps the window edge continuous through size changes.
local shadow=panel(root,"Silhouette",0,0,372,333)
shadow.AnchorPoint=vec(.5,.5)
shadow.Position=dim(.5,0,.5,4)
for i=1,10 do
    local edge=panel(shadow,"Falloff",0,0,0,0,rgb(1,2,7),16+i*2)
    edge.Position=px(-i*2,-i*2)
    edge.Size=dim(1,i*4,1,i*4)
    edge.BackgroundTransparency=1-.074*(1-i/11)^1.4
end
local login=page("Login",410,385,true)
make("UIScale",login,{Scale=372/404})
root.Size=px(378,355)
local loading=panel(root,"Loading",0,0,200,200,bg,16)
loading.AnchorPoint=vec(.5,.5)
loading.Position=dim(.5,0,.5,0)
loading.Visible=false
local products=page("Products",480,364)
local details=page("Roblox",480,364)
local menu=page("Menu",534,452)
local current=login
login.Visible=true
login.GroupTransparency=1
tween(login,.32,{GroupTransparency=0})
local function switch(nextPage,continuous)
    if dead then return end
    if shadowMotion then
        shadowMotion:Cancel()
        shadowMotion=nil
    end
    drag=nil
    current.Visible=false
    current=nextPage
    stage=current.Name
    gui:SetAttribute("Stage",stage)
    width,height=current.Size.X.Offset,current.Size.Y.Offset
    root.Size=px(width,height)
    if resizing then resizing:Cancel() end
    local viewport=gui.AbsoluteSize
    local k=math.clamp(math.min(viewport.X/width,viewport.Y/height),.1,stage=="Menu" and menuZoom or 1)
    local limitX,limitY=math.max(0,(viewport.X-width*k)/2),math.max(0,(viewport.Y-height*k)/2)
    local x=math.clamp(root.Position.X.Offset,-limitX,limitX)
    local y=math.clamp(root.Position.Y.Offset,-limitY,limitY)
    if current==menu then x,y=math.max(0,limitX-12),-math.max(0,limitY-12) end
    root.Position=dim(.5,x,.5,y)
    shadow.Visible=current~=menu
    scale.Scale=k
    if current~=loading then shadow.Size=px(width,height) end
    current.Visible=true
    if current~=loading then
        current.GroupTransparency=continuous and 0 or 1
        if not continuous then tween(current,.19,{GroupTransparency=0}) end
    end
end
gui:SetAttribute("Stage",stage)

-- Login screen
local window=panel(login,"Window",3,16,404,361,rgb(19,20,26),16)
local photo=surface("ImageLabel",window,"Forest",0,0,404,361)
photo.ScaleType=Enum.ScaleType.Crop
photo.ImageTransparency=.17
make("UICorner",photo,{CornerRadius=UDim.new(0,16)})
local shade=panel(window,"Shade",0,0,404,361,rgb(18,17,22),16)
make("UIGradient",shade,{Rotation=90,Transparency=NumberSequence.new({
    NumberSequenceKeypoint.new(0,.51),NumberSequenceKeypoint.new(.36,.68),
    NumberSequenceKeypoint.new(.59,.27),
    NumberSequenceKeypoint.new(.83,.18),NumberSequenceKeypoint.new(1,.04)})})
make("UIStroke",window,{Color=rgb(133,156,201),Thickness=1,Transparency=.92})
local function loadForest()
    local register=getcustomasset or getsynasset
    if type(register)~="function" or type(writefile)~="function" then return end
    local path="Exora_pines_v2.png"
    local cached=type(isfile)=="function" and isfile(path)
    if cached and type(readfile)=="function" then
        local ok,bytes=pcall(readfile,path)
        cached=ok and #bytes==2112672
    end
    if not cached then
        local bytes=game:HttpGet("https://raw.githubusercontent.com/n1xvare/AstraUI/main/assets/exora-pines.png")
        assert(#bytes==2112672 and bytes:sub(1,8)=="\137PNG\r\n\26\n","Forest download incomplete")
        writefile(path,bytes)
    end
    if not dead then photo.Image=register(path) end
end
task.spawn(function()
    local ok,err=pcall(loadForest)
    if not ok then warn("[Exora] "..tostring(err)) end
end)
local white,blue,grey=rgb(244,245,250),rgb(130,168,236),rgb(187,192,204)
local title=label(login,"",55,43,300,26,18.5,white,face.heading)
title.RichText=true
title.Text='Project <font color="#748CCB">Exora</font>'
label(login,"Script",55,69,300,16,11,rgb(202,201,207),face.body).Name="Subtitle"
local card=panel(login,"Authentication",60,110,290,160,rgb(10,10,15),14)
card.BackgroundTransparency=.65
make("UIStroke",card,{Thickness=1,Color=rgb(209,220,255),Transparency=.949})
local bar=panel(card,"Header",1,1,288,40,rgb(255,255,255),12)
bar.BackgroundTransparency=.958
make("UIGradient",bar,{Transparency=NumberSequence.new({
    NumberSequenceKeypoint.new(0,.1),NumberSequenceKeypoint.new(.52,.54),NumberSequenceKeypoint.new(1,.21)})})
local function segment(container,x,y,w,h,angle,c)
    local f=panel(container,"Line",x,y,w,h,c,1)
    f.Rotation=angle
end
local function key(container,x,y,c)
    local icon=panel(container,"KeyIcon",x,y,13,13)
    local ring=panel(icon,"Ring",6,1,6,6,nil,3)
    make("UIStroke",ring,{Color=c,Thickness=2})
    segment(icon,0,8,9,2,-45,c)
    segment(icon,1,10,4,2,45,c)
    segment(icon,4,8,3,2,45,c)
end
key(card,17,14,blue)
label(card,"Authentication",36,10,145,21,11,rgb(230,230,236),face.subheading).TextXAlignment=Enum.TextXAlignment.Left
local green=rgb(116,224,143)
local badge=panel(card,"Badge",216,12,60,17,rgb(38,105,54),9)
badge.BackgroundTransparency=.63
local shield=panel(badge,"Shield",8,3,11,12)
segment(shield,0,1,6,2,-20,green)
segment(shield,5,1,6,2,20,green)
segment(shield,0,2,2,6,0,green)
segment(shield,9,2,2,6,0,green)
segment(shield,0,8,7,2,37,green)
segment(shield,4,8,7,2,-37,green)
label(badge,"Secure",20,0,37,17,8.5,green,face.medium)
key(card,21,55,grey)
label(card,"License Key",40,50,140,19,8.7,grey,face.medium).TextXAlignment=Enum.TextXAlignment.Left
-- Layered translucent edges let the trees remain visible through the field.
for i=6,0,-1 do
    local edge=i*2
    local mist=panel(card,"Mist",12-edge,72-i,266+2*edge,40+2*i,rgb(29,53,76),9+i)
    mist.BackgroundTransparency=.888
    make("UIGradient",mist,{Transparency=NumberSequence.new({
        NumberSequenceKeypoint.new(0,.18),NumberSequenceKeypoint.new(.38,.45),
        NumberSequenceKeypoint.new(.65,.44),NumberSequenceKeypoint.new(1,.2)})})
end
local function bloom(parent,x,y,w,h)
    local glow=panel(parent,"Bloom",x,y,w,h)
    for j=1,9 do
        local p=panel(glow,"Halo",-j*6,-j*4,w+j*12,h+j*8,rgb(87,131,235),12+j*4)
        p.BackgroundTransparency=.974+j*.002
    end
    return glow
end
local halo=bloom(card,18,120,254,33)
local function illuminate(glow,strength)
    for j,layer in ipairs(glow:GetChildren()) do
        tween(layer,.2,{BackgroundTransparency=1-(.026-j*.002)*strength})
    end
end
illuminate(halo,.05)
local submit=panel(card,"Submit",18,120,254,33,rgb(54,68,108),17)
submit.BackgroundTransparency=.5
make("UIStroke",submit,{Color=blue,Transparency=.91})
-- A single emitter runs only on the visible page. Each mote has an independent
-- birth time and velocity; pointer motion changes where new motes appear.
local rng=Random.new(819)
local function emitter(parent,x,y,w,h,count)
    local layer=panel(parent,"Dust",x,y,w,h)
    local particles={}
    for i=1,count do
        local d=i%7==0 and 2 or 1
        local dot=panel(layer,"Mote",0,0,d,d,rgb(165,192,246),1)
        dot.BackgroundTransparency=1
        particles[i]={dot=dot,life=0,age=0}
    end
    local e={active=false,x=w*.36,heat=0}
    function e:step(dt,now)
        local size=layer.AbsoluteSize
        if size.X<=0 then return end
        local cursor=UIS:GetMouseLocation()-GuiService:GetGuiInset()
        local target=self.active and math.clamp((cursor.X-layer.AbsolutePosition.X)/size.X,0,1)
            or .43+.16*math.sin(now*1.7)
        self.x+=(target*w-self.x)*(1-math.exp(-dt*16))
        self.heat+=((self.active and 1 or 0)-self.heat)*(1-math.exp(-dt*7))
        for i,p in ipairs(particles) do
            p.age+=dt
            if p.age>=p.life then
                local fresh=p.life==0
                p.life=rng:NextNumber(.46,1.28)
                p.age=fresh and rng:NextNumber(0,p.life) or 0
                p.x=i%4==0 and rng:NextNumber(-14,w+14) or self.x+rng:NextNumber(-30,30)
                p.y=rng:NextNumber(1,h*.95)
                p.dx=rng:NextNumber(-37,37)
                p.dy=rng:NextNumber(9,34)+self.heat*15
                p.brightness=rng:NextNumber(.23,.78)
            end
            local t=p.age/p.life
            local alpha=math.sin(t*math.pi)*p.brightness*(.48+self.heat*.52)
            p.dot.Position=px(math.round(p.x+p.dx*t),math.round(p.y-p.dy*t*(1.55-.55*t)))
            p.dot.BackgroundTransparency=1-alpha
        end
    end
    return e
end
local authDust=emitter(card,18,120,254,33,90)

local input=surface("TextBox",login,"LicenseKey",72,182,266,40)
input.Text=""
input.ClearTextOnFocus=false
input.TextSize=14
input.TextColor3=white
input.TextTransparency=1
input.MultiLine=false
input.ClipsDescendants=true
make("UICorner",input,{CornerRadius=UDim.new(0,8)})
local border=make("UIStroke",input,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=blue,Transparency=1})
local mask=label(login,"",82,182,246,40,14,white,false)
mask.TextXAlignment=Enum.TextXAlignment.Left
mask.TextTruncate=Enum.TextTruncate.AtEnd
local button=surface("TextButton",login,"Authenticate",78,230,254,33)
button.Text="Authenticate"
button.FontFace=face.medium
button.TextSize=11
button.TextColor3=rgb(232,237,249)
button.AutoButtonColor=false
button.BackgroundColor3=rgb(117,149,235)
make("UICorner",button,{CornerRadius=UDim.new(0,16)})
local notice=panel(login,"Notice",77,324,256,33,rgb(28,78,45),8)
notice.Visible=false
local stripe=panel(notice,"Stripe",0,4,3,26,green,2)
local statusDot=panel(notice,"Result",13,11,12,12,green,6)
segment(statusDot,2,6,4,2,45,rgb(21,75,40))
segment(statusDot,4,5,7,2,-44,rgb(21,75,40))
local noticeLabel=label(notice,"",32,0,217,34,9,white,face.medium)
noticeLabel.TextXAlignment=Enum.TextXAlignment.Left
local function action(parent,name,x,y,w,h,caption,color)
    local b=surface("TextButton",parent,name,x,y,w,h)
    b.AutoButtonColor=false
    b.Text=caption
    b.Font=Enum.Font.GothamBold
    b.TextSize=11
    b.TextColor3=white
    if color then b.BackgroundColor3=color b.BackgroundTransparency=0 end
    make("UICorner",b,{CornerRadius=UDim.new(0,math.min(15,h/2))})
    return b
end
local function rim(obj,color,alpha)
    return make("UIStroke",obj,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=color,Transparency=alpha,Thickness=1})
end

-- Annular highlight and changing stage caption, shared by both transitions.
local forestFade=surface("ImageLabel",loading,"ForestFade",0,0,0,0)
forestFade.Size=dim(1,0,1,0)
forestFade.ScaleType=Enum.ScaleType.Crop
make("UICorner",forestFade,{CornerRadius=UDim.new(0,16)})
local ring=panel(loading,"Spinner",0,0,34,34,nil,17)
ring.Position=dim(.5,-17,.5,-17)
local soft=rim(panel(ring,"Halo",0,0,34,34,nil,17),rgb(79,126,244),.948)
soft.Thickness=5
local stroke=rim(ring,white,0)
stroke.Thickness=3
local sweep=make("UIGradient",stroke,{Color=ColorSequence.new({
    ColorSequenceKeypoint.new(0,rgb(31,34,44)),
    ColorSequenceKeypoint.new(.54,rgb(52,71,111)),
    ColorSequenceKeypoint.new(1,rgb(132,173,255))})})
local spin=Tween:Create(sweep,TweenInfo.new(.89,Enum.EasingStyle.Linear,Enum.EasingDirection.Out,-1),{Rotation=360})
local message=label(loading,"",0,0,192,20,10,rgb(208,207,216),face.medium)
message.Position=dim(.5,-96,.5,30)
local function delay(seconds)
    task.wait(seconds)
    return not dead and gui.Parent~=nil
end
-- Timed visual states only. DEMO is local and never sent anywhere.
local function sequence(steps,finish)
    local fromLogin=current==login
    local startSize=fromLogin and px(372,333) or px(480,364)
    loading.Size=startSize
    forestFade.Image=fromLogin and photo.Image or ""
    forestFade.ImageTransparency=.55
    message.TextTransparency=1
    stroke.Transparency=0
    soft.Transparency=.948
    switch(loading)
    spin:Play()
    tween(forestFade,.82,{ImageTransparency=1})
    local function resize(size,seconds)
        local t=TweenInfo.new(seconds,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
        Tween:Create(loading,t,{Size=size}):Play()
        shadowMotion=Tween:Create(shadow,t,{Size=size})
        shadowMotion:Play()
    end
    resize(px(200,200),.72)
    if not delay(fromLogin and .18 or .06) then return end
    for _,step in ipairs(steps) do
        message.Text=step[1]
        message.TextTransparency=1
        tween(message,.17,{TextTransparency=0})
        if not delay(step[2]-.16) then return end
        tween(message,.16,{TextTransparency=1})
        if not delay(.16) then return end
    end
    tween(stroke,.26,{Transparency=1})
    tween(soft,.24,{Transparency=1})
    if not delay(.28) then return end
    spin:Pause()
    if fromLogin then
        if not delay(.26) then return end
        local screen=gui.AbsoluteSize
        local k=math.clamp(math.min(screen.X/480,screen.Y/364),.1,1)
        local dest=px(480*k/scale.Scale,364*k/scale.Scale)
        resize(dest,.47)
        if not delay(.24) then return end
    else
        tween(loading,.15,{BackgroundTransparency=1})
        shadow.Visible=false
        if not delay(.16) then return end
        loading.BackgroundTransparency=0
    end
    finish()
end
local title2=label(products,"",0,22,480,28,17,white,face.heading)
title2.RichText=true
title2.Text=title.Text
local subtitle=label(products,"Select a product to get started",0,48,480,16,10.4,rgb(188,186,194),face.body)
local catalog=panel(products,"Catalog",10,82,460,230,rgb(18,18,23),12)
rim(catalog,white,.95)
local catalogBar=panel(catalog,"Bar",0,0,460,36,rgb(24,24,30),9)
make("UIGradient",catalogBar,{Color=ColorSequence.new(rgb(254,254,255),rgb(228,228,239))})
label(catalogBar,"Products",32,0,120,36,10,rgb(228,227,235),face.subheading).TextXAlignment=Enum.TextXAlignment.Left
local gamepad=panel(catalogBar,"Gamepad",13,14,12,7,blue,3)
segment(gamepad,2,3,4,1,0,bg)
segment(gamepad,3,2,1,3,0,bg)
panel(gamepad,"Dot",8,2,2,2,bg,1)
segment(gamepad,0,4,3,5,16,blue)
segment(gamepad,9,4,3,5,-16,blue)
panel(catalogBar,"Status",398,11,50,14,rgb(32,40,62),7)
label(catalogBar,"1 available",398,11,50,14,8,blue,face.medium)
local covers={}
local function cover(parent,index,x,y,w,h,r)
    local image=surface("ImageLabel",parent,"Cover",x,y,w,h)
    image.BackgroundTransparency=0
    image.BackgroundColor3=rgb(31,35,47)
    -- Executors may downsample large textures before Roblox exposes them.
    local function recrop()
        local ok,size=pcall(function() return image.ContentImageSize end)
        local w,h=1024,455
        if ok and size.X>0 and size.Y>0 then w,h=size.X,size.Y end
        local first=math.ceil((index-1)*w/3)
        local cropWidth=math.floor(index*w/3)-first
        local cropHeight=math.min(math.floor(h),math.floor(cropWidth*image.Size.Y.Offset/image.Size.X.Offset))
        image.ImageRectOffset=vec(first,math.floor((h-cropHeight)/2))
        image.ImageRectSize=vec(cropWidth,cropHeight)
    end
    recrop()
    image:GetPropertyChangedSignal("IsLoaded"):Connect(recrop)
    image.ScaleType=Enum.ScaleType.Stretch
    make("UICorner",image,{CornerRadius=UDim.new(0,r)})
    table.insert(covers,image)
    return image
end
local function populate()
    local register=getcustomasset or getsynasset
    if type(register)~="function" or type(writefile)~="function" then return end
    local path="Exora_products_v1.png"
    local cached=type(isfile)=="function" and isfile(path)
    if cached and type(readfile)=="function" then cached=#readfile(path)==2393633 end
    if not cached then
        local bytes=game:HttpGet("https://raw.githubusercontent.com/n1xvare/AstraUI/main/assets/exora-products.png")
        assert(#bytes==2393633 and bytes:sub(1,8)=="\137PNG\r\n\26\n","Incomplete artwork")
        writefile(path,bytes)
    end
    local url=register(path)
    if not dead then for _,image in ipairs(covers) do image.Image=url end end
end
local roblox
local entries={}
for i,name in ipairs({"Roblox","Rust","Fortnite"}) do
    local x=69+(i-1)*107
    local tile=panel(catalog,"Tile"..i,x,48,100,174)
    entries[i]={frame=tile,x=x}
    local img=cover(tile,i,0,0,100,132,6)
    local shade=panel(img,"Shade",0,0,100,132,rgb(6,6,11),6)
    make("UIGradient",shade,{Rotation=90,Transparency=NumberSequence.new({
        NumberSequenceKeypoint.new(0,.22),NumberSequenceKeypoint.new(.41,.88),
        NumberSequenceKeypoint.new(.72,.96),NumberSequenceKeypoint.new(1,.45)})})
    local word=label(img,string.upper(name),0,i==2 and 102 or 6,100,24,i==1 and 17 or 18,white,true)
    word.Font=Enum.Font.GothamBlack
    word.TextStrokeTransparency=.64
    if i==1 then
        word.Rotation=4
        word.TextSize=18
    elseif i==2 then
        word.TextXAlignment=Enum.TextXAlignment.Left
        word.Position=px(35,101)
        word.Size=px(65,24)
        panel(img,"Stamp",15,106,15,15,rgb(199,63,40),1)
        segment(img,17,112,11,2,45,bg)
        segment(img,17,112,11,2,-45,bg)
    else
        word.Font=Enum.Font.GothamBlack
        word.TextSize=16
    end
    local tint=panel(img,"Tint",0,0,100,132,rgb(6,6,11),6)
    tint.BackgroundTransparency=i==1 and .91 or .31
    label(tile,name,4,134,95,18,10,i==1 and white or grey,i==1 and face.subheading or face.body).TextXAlignment=Enum.TextXAlignment.Left
    local tag=panel(tile,"Tag",3,154,i==1 and 61 or 42,16,i==1 and rgb(28,34,52) or rgb(24,24,30),6)
    label(tag,i==1 and "Demo" or "Locked",0,0,i==1 and 61 or 42,16,9,i==1 and blue or grey,face.medium)
    if i==1 then
        roblox=action(tile,"SelectRoblox",0,0,100,171,"")
        local play=label(img,"▶",30,43,40,46,16,white,true)
        shade.Size=dim(1,0,1,0)
        tint.Size=dim(1,0,1,0)
        play.Position=dim(.5,-20,.5,-23)
        play.TextTransparency=1
        local function highlight(active)
            fade(tint,active and .25 or .91)
            tween(img,.17,{Position=px(active and -2 or 0,active and -3 or 0),Size=px(active and 104 or 100,active and 136 or 132)})
            tween(play,.15,{TextTransparency=active and 0 or 1})
        end
        roblox.MouseEnter:Connect(function() highlight(true) end)
        roblox.MouseLeave:Connect(function() highlight(false) end)
        entries[i].reset=function() highlight(false) end
    else
        rim(panel(img,"Loop",45,59,10,12,nil,5),grey,.12).Thickness=2
        panel(img,"Lock",43,65,14,10,grey,2)
        panel(img,"Hole",49,68,2,4,bg,1)
    end
end
local back=action(details,"Back",8,9,64,30,"‹  Back")
back.TextColor3=grey
back.FontFace=face.medium
back.TextSize=10
local identity=panel(details,"Identity",0,0,480,132)
local avatar=cover(identity,1,216,24,48,48,24)
rim(avatar,blue,.37)
local logo=label(avatar,"ROBLOX",0,3,48,13,9,white,true)
logo.Rotation=5
logo.TextStrokeTransparency=.5
label(identity,"Roblox",0,83,480,24,17,white,face.heading)
panel(identity,"Access",212,109,56,15,rgb(25,30,45),6)
label(identity,"Demo",0,109,480,15,8,blue,face.medium)
local stats={}
local function stat(x,name,value,c)
    local item=panel(details,name,x,140,156,58,rgb(15,15,19),6)
    make("UIGradient",item,{Transparency=NumberSequence.new(0,.76)})
    table.insert(stats,{frame=item,x=x})
    panel(item,"Line",0,6,2,46,c,1)
    if name=="Last Launch" then
        local cal=panel(item,"Calendar",12,12,10,9,nil,2)
        rim(cal,grey,.17)
        segment(cal,0,2,10,1,0,grey)
        segment(cal,2,-2,1,4,0,grey)
        segment(cal,7,-2,1,4,0,grey)
    end
    label(item,name,name=="Last Launch" and 28 or 12,5,126,22,11,rgb(207,206,214),face.subheading).TextXAlignment=Enum.TextXAlignment.Left
    local l=label(item,value,10,25,140,22,10,c,face.medium)
    l.TextXAlignment=Enum.TextXAlignment.Left
    return l
end
stat(41,"▶  Status","Ready",green)
local last=stat(309,"Last Launch","—",blue)
last.TextColor3=grey
local launchGlow=bloom(details,122,230,236,26)
local launch=action(details,"Launch",122,230,236,26,"▶   Launch",rgb(83,120,199))
local launchDust=emitter(details,122,230,236,26,150)
local function lightLaunch(on)
    launchDust.active=on
    illuminate(launchGlow,on and 1.4 or .66)
    tween(launch,.14,{BackgroundColor3=on and rgb(98,139,223) or rgb(83,120,199)})
end
launch.MouseEnter:Connect(function() lightLaunch(true) end)
launch.MouseLeave:Connect(function() lightLaunch(false) end)
launch.TextSize=10
launch.FontFace=face.medium
local accum=0
local run=game:GetService("RunService")
connect(run.RenderStepped,function(dt)
    if dead or not root.Visible then return end
    if current==login or current==details then
        accum+=dt
        if accum>=1/48 then
            local cloud=current==login and authDust or launchDust
            cloud:step(math.min(.07,accum),os.clock())
            accum=0
        end
    end
end)
task.spawn(function()
    local ok,err=pcall(populate)
    if not ok then warn("[Exora] "..tostring(err)) end
end)

-- Local dashboard; no external program is launched.
local cyan=rgb(111,197,206)
menu.BackgroundColor3=rgb(12,12,13)
menu:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(0,5)
local brand=label(menu,"Project Exora",12,0,170,27,10,white,false)
brand.TextXAlignment=Enum.TextXAlignment.Left
local returnBtn=action(menu,"Return",431,2,91,25,"‹  Products")
returnBtn.TextColor3=grey
returnBtn.TextSize=10
returnBtn.Font=Enum.Font.Roboto
panel(menu,"Rule",0,26,534,1,rgb(23,23,25))
panel(menu,"Rule",0,53,534,1,rgb(23,23,25))
local tabs={}
local flags={FPS=true,Clock=true}
local sessionStart=os.clock()
local hud=panel(gui,"Overlay",18,18,226,31,rgb(13,15,18),5)
hud.Visible=false
local hudText=label(hud,"",0,0,226,31,12,cyan,true)
local elapsed,frames=0,0
connect(game:GetService("RunService").RenderStepped,function(dt)
    elapsed+=dt
    frames+=1
    if elapsed<.5 then return end
    local parts={}
    if flags.FPS then table.insert(parts,math.round(frames/elapsed).." FPS") end
    if flags.Clock then
        local now=DateTime.now():ToLocalTime()
        table.insert(parts,string.format(flags.Seconds and "%02d:%02d:%02d" or "%02d:%02d",now.Hour,now.Minute,now.Second))
    end
    if flags.Timer then
        local secs=math.floor(os.clock()-sessionStart)
        table.insert(parts,string.format("%02d:%02d",math.floor(secs/60),secs%60))
    end
    elapsed,frames=0,0
    hudText.Text=table.concat(parts,"    ")
    hud.Visible=stage=="Menu" and flags.HUD==true and #parts>0
end)
local shortcuts=panel(gui,"Shortcuts",0,5,90,32,rgb(13,13,15),5)
shortcuts.AnchorPoint=vec(.5,0)
shortcuts.Position=dim(.5,0,0,4)
shortcuts.Visible=false
local function syncShortcuts()
    shortcuts.Visible=stage=="Menu" and root.Visible and gui.AbsoluteSize.X>1220
end
connect(gui:GetAttributeChangedSignal("Stage"),syncShortcuts)
connect(root:GetPropertyChangedSignal("Visible"),syncShortcuts)
connect(gui:GetPropertyChangedSignal("AbsoluteSize"),syncShortcuts)
local function selectTab(index)
    for i,t in ipairs(tabs) do
        local on=i==index
        t.page.Visible=on
        t.bar.Visible=on
        local color=on and cyan or rgb(101,101,105)
        t.caption.TextColor3=color
        for _,part in ipairs(t.icon) do part.BackgroundColor3=color end
    end
end
local names={"Hud","Visuals","Clock","Session","Layout","Settings"}
local function glyph(button,index)
    local items={}
    local function line(x,y,w,h,a)
        local p=panel(button,"Stroke",x+12,y+8,w,h,grey,1)
        p.Rotation=a or 0
        table.insert(items,p)
    end
    if index==1 or index==3 or index==6 then
        for j=0,9 do
            local a=j*math.pi/5
            line(4+math.cos(a)*4,5+math.sin(a)*4,3,1,90+j*36)
        end
        if index==3 then line(5,2,1,4) line(5,5,3,1,30)
        elseif index==6 then line(4,4,3,3)
        else line(5,0,1,3) line(0,5,3,1) line(8,5,3,1) line(5,8,1,3) end
    elseif index==2 then
        line(0,3,6,1,-35) line(5,3,6,1,35)
        line(0,7,6,1,35) line(5,7,6,1,-35) line(4,4,3,3)
    elseif index==4 then
        line(1,5,2,5) line(5,1,2,9) line(9,3,2,7)
    else
        line(0,1,11,1) line(0,9,11,1) line(0,1,1,9) line(10,1,1,9)
        line(4,1,1,8) line(4,5,7,1)
    end
    return items
end
for index,name in ipairs(names) do
    local x=5+(index-1)*83
    local b=action(menu,name,x,27,82,26,"")
    local caption=label(b,name:upper(),28,0,54,26,9,grey,true)
    caption.TextXAlignment=Enum.TextXAlignment.Left
    local bar=panel(menu,"Marker",x,26,82,1,cyan)
    local pane=panel(menu,name.."Page",9,59,516,383,rgb(11,11,12),3)
    rim(pane,white,.96)
    local section=panel(pane,"Section",6,6,504,19,rgb(16,25,26),2)
    make("UIGradient",section,{Transparency=NumberSequence.new({
        NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.66,1),NumberSequenceKeypoint.new(1,1)})})
    panel(section,"Stripe",0,1,1,17,cyan)
    label(section,index==1 and "HUD" or name,8,0,230,19,10,cyan,false).TextXAlignment=Enum.TextXAlignment.Left
    tabs[index]={page=pane,bar=bar,caption=caption,icon=glyph(b,index)}
    b.Activated:Connect(function() selectTab(index) end)
end
for i,target in ipairs({1,4,6}) do
    local jump=action(shortcuts,"Go"..target,1+(i-1)*29,3,29,26,"")
    local parts=glyph(jump,target)
    for _,part in ipairs(parts) do
        part.Position=px(part.Position.X.Offset-3,part.Position.Y.Offset)
        part.BackgroundColor3=rgb(129,131,138)
    end
    jump.Activated:Connect(function() selectTab(target) end)
    jump.MouseEnter:Connect(function()
        for _,part in ipairs(parts) do part.BackgroundColor3=cyan end
    end)
    jump.MouseLeave:Connect(function()
        for _,part in ipairs(parts) do part.BackgroundColor3=rgb(129,131,138) end
    end)
end
local function option(index,row,key,text,change)
    local box=action(tabs[index].page,key,9,28+row*23,498,21,"")
    local check=panel(box,"Check",0,6,10,10,rgb(25,25,27),2)
    rim(check,white,.94)
    local mark=panel(check,"Mark",2,2,6,6,cyan,1)
    mark.Visible=flags[key]==true
    label(box,text,16,0,410,21,10,rgb(160,160,166),false).TextXAlignment=Enum.TextXAlignment.Left
    local function flip()
        flags[key]=not flags[key]
        mark.Visible=flags[key]
        if change then change(flags[key]) end
    end
    box.Activated:Connect(flip)
    return flip
end
local toggleHUD=option(1,0,"HUD","Enable HUD")
local shortcut=panel(tabs[1].page,"Shortcut",489,31,17,15,rgb(21,21,24),3)
label(shortcut,"H",0,0,17,15,9,grey,false)
option(2,0,"Light","White text",function(on) hudText.TextColor3=on and white or cyan end)
option(2,1,"Clear","Transparent panel",function(on) hud.BackgroundTransparency=on and 1 or 0 end)
option(3,0,"Clock","Show local time")
option(3,1,"Seconds","Include seconds")
option(4,0,"FPS","Show frame rate")
option(4,1,"Timer","Show session time")
option(5,0,"Right","Align HUD right",function(on) hud.Position=on and dim(1,-244,0,18) or px(18,18) end)
option(6,0,"Compact","Compact menu",function(on)
    menuZoom=on and .85 or 1
    fit()
end)
label(tabs[6].page,"H   HUD      RightShift   Toggle menu       End   Close Exora",9,55,435,20,10,grey,false).TextXAlignment=Enum.TextXAlignment.Left
selectTab(1)

local busy=false
local function showProducts()
    switch(products,current==loading or current==details)
    title2.Position=px(0,-27)
    subtitle.Position=px(0,-2)
    tween(title2,.4,{Position=px(0,22)})
    tween(subtitle,.4,{Position=px(0,48)})
    catalog.Position=px(10,303)
    catalogBar.Rotation=-13
    tween(catalog,.48,{Position=px(10,82)})
    tween(catalogBar,.56,{Rotation=0})
    for i,entry in ipairs(entries) do
        if entry.reset then entry.reset() end
        entry.frame.Position=px(entry.x,48+12*i)
        tween(entry.frame,.43+.038*i,{Position=px(entry.x,48)})
    end
    busy=false
end
local function chooseRoblox()
    if stage~="Products" or busy then return end
    switch(details,true)
    lightLaunch(false)
    launch.BackgroundTransparency=.68
    fade(launch,0)
    identity.Position=px(0,-72)
    tween(identity,.4,{Position=px(0,0)})
    for i,stat in ipairs(stats) do
        stat.frame.Position=px(stat.x+(i==1 and -230 or 230),140)
        task.delay(.12,function()
            if not dead and current==details then tween(stat.frame,.55,{Position=px(stat.x,140)}) end
        end)
    end
end
local function goBack()
    if busy then return end
    hud.Visible=false
    root.Position=dim(.5,0,.5,0)
    showProducts()
end
local function startLaunch()
    if busy or stage~="Roblox" then return end
    busy=true
    local now=DateTime.now():ToLocalTime()
    last.Text=string.format("%02d.%02d.%04d",now.Day,now.Month,now.Year)
    sequence({{"Preparing Interface...",1.2},{"Waiting for Game to Load...",1.45},{"Processing...",1.24}},function()
        switch(menu)
        busy=false
    end)
end
roblox.Activated:Connect(chooseRoblox)
back.Activated:Connect(goBack)
returnBtn.Activated:Connect(goBack)
launch.Activated:Connect(startLaunch)
local focused=false
local function showMask()
    local n=math.min(24,utf8.len(input.Text) or 0)
    mask.Text=string.rep("•",n)..(focused and "│" or "")
end
input:GetPropertyChangedSignal("Text"):Connect(function()
    if busy then return end
    notice.Visible=false
    showMask()
    illuminate(halo,input.Text~="" and .77 or .05)
    fade(button,input.Text~="" and .61 or 1)
end)
input.Focused:Connect(function()
    focused=true
    border.Transparency=.45
    showMask()
end)
local function submitDemo()
    if busy or stage~="Login" then return end
    local valid=input.Text=="DEMO"
    busy=true
    input.Text=""
    showMask()
    statusDot.Visible=valid
    stripe.BackgroundColor3=valid and green or rgb(247,133,115)
    notice.BackgroundColor3=valid and rgb(26,72,39) or rgb(81,40,44)
    noticeLabel.Text=valid and "Authentication successful" or "Local preview  ·  Enter DEMO"
    notice.Position=px(77,324)
    notice.Visible=true
    tween(notice,.2,{Position=px(77,315)})
    if not valid then busy=false fade(button,1) return end
    input.TextEditable=false
    illuminate(halo,.05)
    fade(button,1)
    if not delay(1.12) then return end

    sequence({{"Connecting To Server...",1.45},{"Checking Credentials...",1.44},
        {"Authentication Complete",.62},{"",.35}},showProducts)
end
input.FocusLost:Connect(function(enter)
    focused=false
    border.Transparency=1
    showMask()
    if enter then submitDemo() end
end)
button.MouseEnter:Connect(function()
    authDust.active=true
    illuminate(halo,1.32)
    fade(button,.56)
end)
button.MouseLeave:Connect(function()
    authDust.active=false
    illuminate(halo,input.Text~="" and .77 or .05)
    fade(button,input.Text~="" and .61 or 1)
end)
button.Activated:Connect(submitDemo)
local function draggable(parent,x,w,h)
    local header=panel(parent,"DragRegion",x,0,w,h)
    header.Active=true
    header.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
            drag={input=i,origin=i.Position,initial=root.Position}
        end
    end)
end
draggable(login,0,410,107)
draggable(products,0,480,74)
draggable(details,80,400,130)
draggable(menu,0,422,27)
connect(UIS.InputChanged,function(i)
    if not drag then return end
    if i~=drag.input and not (i.UserInputType==Enum.UserInputType.MouseMovement and drag.input.UserInputType==Enum.UserInputType.MouseButton1) then return end
    local dx=i.Position.X-drag.origin.X
    local dy=i.Position.Y-drag.origin.Y
    local x=math.max(0,(gui.AbsoluteSize.X-width*scale.Scale)/2)
    local y=math.max(0,(gui.AbsoluteSize.Y-height*scale.Scale)/2)
    root.Position=dim(.5,math.clamp(drag.initial.X.Offset+dx,-x,x),.5,math.clamp(drag.initial.Y.Offset+dy,-y,y))
end)
connect(UIS.InputEnded,function(i) if drag and drag.input==i then drag=nil end end)
connect(UIS.InputBegan,function(i,processed)
    if processed or UIS:GetFocusedTextBox() then return end
    if i.KeyCode==Enum.KeyCode.H and stage=="Menu" then
        toggleHUD()
    elseif i.KeyCode==Enum.KeyCode.RightShift then
        drag=nil
        root.Visible=not root.Visible
    elseif i.KeyCode==Enum.KeyCode.End then
        gui:Destroy()
    end
end)
return gui
