-- Project Exora | Local UI study. Use only the sample code DEMO.
-- No credential service, logging, or persistence of user input.
local UIS=game:GetService("UserInputService")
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
local function label(parent,str,x,y,w,h,size,c,bold)
    local l=surface("TextLabel",parent,"Caption",x,y,w,h)
    l.Text=str
    l.TextColor3=c
    l.TextSize=size
    l.Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham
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
local width,height=410,385
local stage="Login"
local function tween(obj,seconds,props)
    local t=Tween:Create(obj,TweenInfo.new(seconds,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props)
    t:Play()
    return t
end
local resizing
local function fit()
    if resizing then resizing:Cancel() end
    local viewport=gui.AbsoluteSize
    scale.Scale=math.clamp(math.min(viewport.X/width,viewport.Y/height),.1,1)
    local corner=stage=="Menu"
    local x=corner and math.max(0,(viewport.X-width*scale.Scale)/2-12) or 0
    local y=corner and -math.max(0,(viewport.Y-height*scale.Scale)/2-12) or 0
    root.Position=dim(.5,x,.5,y)
    drag=nil
end
connect(gui:GetPropertyChangedSignal("AbsoluteSize"),fit)
fit()

local bg=rgb(17,17,21)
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
local login=page("Login",410,385,true)
local loading=page("Loading",200,200)
local products=page("Products",480,364)
local details=page("Roblox",480,364)
local menu=page("Menu",534,452)
local current=login
login.Visible=true
login.GroupTransparency=1
tween(login,.32,{GroupTransparency=0})
local function switch(nextPage)
    if dead then return end
    drag=nil
    current.Visible=false
    current=nextPage
    stage=current.Name
    gui:SetAttribute("Stage",stage)
    width,height=current.Size.X.Offset,current.Size.Y.Offset
    root.Size=px(width,height)
    if resizing then resizing:Cancel() end
    local viewport=gui.AbsoluteSize
    local k=math.clamp(math.min(viewport.X/width,viewport.Y/height),.1,1)
    local limitX,limitY=math.max(0,(viewport.X-width*k)/2),math.max(0,(viewport.Y-height*k)/2)
    local x=math.clamp(root.Position.X.Offset,-limitX,limitX)
    local y=math.clamp(root.Position.Y.Offset,-limitY,limitY)
    if current==menu then x,y=math.max(0,limitX-12),-math.max(0,limitY-12) end
    root.Position=dim(.5,x,.5,y)
    scale.Scale=k*(current==products and .75 or .94)
    resizing=tween(scale,.32,{Scale=k})
    current.GroupTransparency=1
    current.Visible=true
    tween(current,.23,{GroupTransparency=0})
end
gui:SetAttribute("Stage",stage)

-- Login screen
local window=panel(login,"Window",3,16,404,361,rgb(19,20,26),16)
local photo=surface("ImageLabel",window,"Forest",0,0,404,361)
photo.ScaleType=Enum.ScaleType.Crop
photo.ImageTransparency=.06
make("UICorner",photo,{CornerRadius=UDim.new(0,16)})
local shade=panel(window,"Shade",0,0,404,361,rgb(18,17,22),16)
make("UIGradient",shade,{Rotation=90,Transparency=NumberSequence.new({
    NumberSequenceKeypoint.new(0,.53),NumberSequenceKeypoint.new(.36,.58),
    NumberSequenceKeypoint.new(.59,.36),
    NumberSequenceKeypoint.new(.83,.18),NumberSequenceKeypoint.new(1,.04)})})
make("UIStroke",window,{Color=rgb(133,156,201),Thickness=1,Transparency=.8})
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
local title=label(login,"",55,43,300,26,17,white,true)
title.RichText=true
title.Text='Project <font color="#83A8EC">Exora</font>'
label(login,"Script",55,70,300,16,11,grey,false).Name="Subtitle"
local card=panel(login,"Authentication",55,109,300,174,rgb(10,10,15),14)
card.BackgroundTransparency=.65
make("UIStroke",card,{Thickness=1,Color=rgb(209,220,255),Transparency=.949})
local bar=panel(card,"Header",1,1,298,42,rgb(255,255,255),12)
bar.BackgroundTransparency=.969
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
key(card,18,15,blue)
label(card,"Authentication",38,11,147,21,11,white,true).TextXAlignment=Enum.TextXAlignment.Left
local green=rgb(116,224,143)
local badge=panel(card,"Badge",223,13,61,17,rgb(38,105,54),9)
badge.BackgroundTransparency=.63
local shield=panel(badge,"Shield",8,3,11,12)
segment(shield,0,1,6,2,-20,green)
segment(shield,5,1,6,2,20,green)
segment(shield,0,2,2,6,0,green)
segment(shield,9,2,2,6,0,green)
segment(shield,0,8,7,2,37,green)
segment(shield,4,8,7,2,-37,green)
label(badge,"Secure",20,0,37,17,9,green,true)
key(card,21,56,grey)
label(card,"License Key",40,53,140,19,10,grey,false).TextXAlignment=Enum.TextXAlignment.Left
-- Layered translucent edges let the trees remain visible through the field.
for i=6,0,-1 do
    local edge=i*2
    local mist=panel(card,"Mist",17-edge,75-i,266+2*edge,38+2*i,rgb(29,53,76),9+i)
    mist.BackgroundTransparency=.927
    make("UIGradient",mist,{Transparency=NumberSequence.new({
        NumberSequenceKeypoint.new(0,.18),NumberSequenceKeypoint.new(.38,.58),
        NumberSequenceKeypoint.new(.65,.59),NumberSequenceKeypoint.new(1,.2)})})
end
local submit=panel(card,"Submit",22,127,256,34,rgb(54,68,108),17)
submit.BackgroundTransparency=.5
make("UIStroke",submit,{Color=blue,Transparency=.91})
local rng=Random.new(819)
for i=1,68 do
    local x=i<=49 and rng:NextInteger(46,145) or rng:NextInteger(15,285)
    local y=rng:NextInteger(116,155)
    if x<115 or x>185 or y<137 then
        local d=i%5==0 and 2 or 1
        local dust=panel(card,"Dust",x,y,d,d,rgb(163,194,249),1)
        local opacity=rng:NextNumber(.64,.91)
        dust.BackgroundTransparency=opacity
        Tween:Create(dust,TweenInfo.new(rng:NextNumber(1.6,3.8),Enum.EasingStyle.Sine,
            Enum.EasingDirection.InOut,-1,true),{
            Position=px(x+2,y-rng:NextInteger(3,8)),BackgroundTransparency=.97}):Play()
    end
end
label(submit,"Authenticate",0,0,256,34,11,rgb(188,198,219),true)

local input=surface("TextBox",login,"LicenseKey",72,184,266,38)
input.Text=""
input.ClearTextOnFocus=false
input.TextSize=14
input.TextColor3=white
input.TextTransparency=1
input.MultiLine=false
input.ClipsDescendants=true
make("UICorner",input,{CornerRadius=UDim.new(0,8)})
local border=make("UIStroke",input,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=blue,Transparency=1})
local mask=label(login,"",82,184,246,38,14,white,false)
mask.TextXAlignment=Enum.TextXAlignment.Left
mask.TextTruncate=Enum.TextTruncate.AtEnd
local button=surface("TextButton",login,"Authenticate",77,236,256,34)
button.Text=""
button.AutoButtonColor=false
button.BackgroundColor3=rgb(117,149,235)
make("UICorner",button,{CornerRadius=UDim.new(0,16)})
local notice=panel(login,"Notice",77,315,256,34,rgb(28,78,45),8)
notice.Visible=false
local stripe=panel(notice,"Stripe",0,4,3,26,green,2)
local noticeLabel=label(notice,"",14,0,236,34,11,white,true)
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
local ring=panel(loading,"Spinner",83,83,34,34,nil,17)
local stroke=rim(ring,white,0)
stroke.Thickness=3
make("UIGradient",stroke,{Color=ColorSequence.new({
    ColorSequenceKeypoint.new(0,rgb(32,34,44)),
    ColorSequenceKeypoint.new(.54,rgb(52,74,124)),
    ColorSequenceKeypoint.new(1,rgb(125,166,255))})})
local spin=Tween:Create(ring,TweenInfo.new(.87,Enum.EasingStyle.Linear,Enum.EasingDirection.Out,-1),{Rotation=360})
local message=label(loading,"",5,129,190,21,10,grey,false)
local function delay(seconds)
    task.wait(seconds)
    return not dead and gui.Parent~=nil
end
-- Timed visual states only. DEMO is local and never sent anywhere.
local function sequence(steps,finish)
    switch(loading)
    spin:Play()
    for _,step in ipairs(steps) do
        message.Text=step[1]
        message.TextTransparency=1
        tween(message,.14,{TextTransparency=0})
        if not delay(step[2]-.15) then return end
        tween(message,.15,{TextTransparency=1})
        if not delay(.15) then return end
    end
    tween(loading,.2,{GroupTransparency=1})
    if not delay(.23) then return end
    spin:Pause()
    finish()
end
local title2=label(products,"",0,22,480,28,17,white,true)
title2.RichText=true
title2.Text=title.Text
label(products,"Select a product to get started",0,48,480,16,10,grey,false)
local catalog=panel(products,"Catalog",10,82,460,230,rgb(18,18,23),12)
rim(catalog,white,.95)
local catalogBar=panel(catalog,"Bar",0,0,460,36,rgb(24,24,30),9)
label(catalogBar,"Products",16,0,120,36,11,white,true).TextXAlignment=Enum.TextXAlignment.Left
panel(catalogBar,"Status",379,10,69,16,rgb(32,40,62),7)
label(catalogBar,"1 available",379,10,69,16,9,blue,true)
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
for i,name in ipairs({"Roblox","Rust","Fortnite"}) do
    local x=69+(i-1)*111
    local img=cover(catalog,i,x,48,100,132,7)
    local tint=panel(img,"Tint",0,0,100,132,rgb(5,6,11),7)
    tint.BackgroundTransparency=i==1 and .92 or .37
    label(img,string.upper(name),0,7,100,22,15,i==1 and white or grey,true)
    label(catalog,name,x+3,182,95,18,10,i==1 and white or grey,true).TextXAlignment=Enum.TextXAlignment.Left
    local tag=panel(catalog,"Tag",x+3,201,61,16,i==1 and rgb(30,38,59) or rgb(24,24,30),6)
    label(tag,i==1 and "Demo" or "Locked",0,0,61,16,9,i==1 and blue or grey,true)
    if i==1 then
        roblox=action(catalog,"SelectRoblox",x,48,100,170,"")
        local hover=rim(img,blue,.92)
        roblox.MouseEnter:Connect(function() tween(hover,.14,{Transparency=.08}) fade(tint,.65) end)
        roblox.MouseLeave:Connect(function() tween(hover,.14,{Transparency=.92}) fade(tint,.92) end)
        label(img,"▶",30,43,40,46,19,white,true)
    else
        rim(panel(img,"Loop",45,59,10,12,nil,5),grey,.12).Thickness=2
        panel(img,"Lock",43,65,14,10,grey,2)
        panel(img,"Hole",49,68,2,4,bg,1)
    end
end
local back=action(details,"Back",8,9,64,30,"‹  Back")
back.TextColor3=grey
rim(cover(details,1,214,25,52,52,26),blue,.4)
label(details,"Roblox",0,85,480,24,17,white,true)
label(details,"Demo",0,109,480,16,10,blue,true)
local function stat(x,name,value,c)
    local item=panel(details,name,x,143,177,58,rgb(15,15,19),6)
    panel(item,"Line",0,6,2,46,c,1)
    label(item,name,13,5,152,22,11,grey,true).TextXAlignment=Enum.TextXAlignment.Left
    local l=label(item,value,13,27,152,22,11,c,true)
    l.TextXAlignment=Enum.TextXAlignment.Left
    return l
end
stat(55,"Status","Ready",green)
local last=stat(248,"Last Launch","—",blue)
local launch=action(details,"Launch",122,230,236,28,"▶   Launch",rgb(85,124,210))
launch.MouseEnter:Connect(function() tween(launch,.16,{BackgroundColor3=rgb(111,154,249)}) end)
launch.MouseLeave:Connect(function() tween(launch,.16,{BackgroundColor3=rgb(85,124,210)}) end)
for i=1,42 do
    local x,y=rng:NextInteger(98,244),rng:NextInteger(201,229)
    local dot=panel(details,"Particle",x,y,2,2,blue,1)
    dot.BackgroundTransparency=.55
    Tween:Create(dot,TweenInfo.new(rng:NextNumber(.8,2),Enum.EasingStyle.Sine,
        Enum.EasingDirection.InOut,-1,true),{Position=px(x+7,y-14),BackgroundTransparency=1}):Play()
end
task.spawn(function()
    local ok,err=pcall(populate)
    if not ok then warn("[Exora] "..tostring(err)) end
end)

-- Local dashboard; no external program is launched.
local cyan=rgb(111,197,206)
menu.BackgroundColor3=rgb(12,12,13)
menu:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(0,5)
local brand=label(menu,"Project Exora",16,0,170,28,11,white,true)
brand.TextXAlignment=Enum.TextXAlignment.Left
local returnBtn=action(menu,"Return",431,2,91,25,"‹  Products")
returnBtn.TextColor3=grey
local tabs={}
local flags={FPS=true,Clock=true}
local hud=panel(gui,"Overlay",18,18,163,31,rgb(13,15,18),5)
hud.Visible=false
local hudText=label(hud,"",0,0,163,31,12,cyan,true)
local elapsed,frames=0,0
connect(game:GetService("RunService").RenderStepped,function(dt)
    elapsed+=dt
    frames+=1
    if elapsed<.5 then return end
    local parts={}
    if flags.FPS then table.insert(parts,math.round(frames/elapsed).." FPS") end
    if flags.Clock then
        local now=DateTime.now():ToLocalTime()
        table.insert(parts,string.format("%02d:%02d",now.Hour,now.Minute))
    end
    elapsed,frames=0,0
    hudText.Text=table.concat(parts,"    ")
    hud.Visible=stage=="Menu" and flags.HUD==true and #parts>0
end)
local function selectTab(index)
    for i,t in ipairs(tabs) do
        t.page.Visible=i==index
        t.bar.Visible=i==index
        t.button.TextColor3=i==index and cyan or rgb(123,125,131)
    end
end
for index,name in ipairs({"HUD","VISUALS","CLOCK","SETTINGS"}) do
    local x=10+(index-1)*103
    local b=action(menu,name,x,28,99,29,name)
    local bar=panel(menu,"Marker",x,27,98,1,cyan)
    local pane=panel(menu,name.."Page",10,61,514,380,rgb(11,11,12),4)
    rim(pane,white,.95)
    local section=panel(pane,"Section",7,6,500,23,rgb(17,24,26),2)
    make("UIGradient",section,{Transparency=NumberSequence.new(0,1)})
    panel(section,"Stripe",0,2,1,19,cyan)
    label(section,name,10,0,230,23,10,cyan,true).TextXAlignment=Enum.TextXAlignment.Left
    tabs[index]={page=pane,bar=bar,button=b}
    b.Activated:Connect(function() selectTab(index) end)
end
local function option(index,row,key,text,change)
    local box=action(tabs[index].page,key,14,34+row*29,480,26,"")
    local check=panel(box,"Check",0,7,12,12,rgb(33,33,37),2)
    local mark=panel(check,"Mark",2,2,8,8,cyan,1)
    mark.Visible=flags[key]==true
    label(box,text,20,0,410,26,11,grey,false).TextXAlignment=Enum.TextXAlignment.Left
    box.Activated:Connect(function()
        flags[key]=not flags[key]
        mark.Visible=flags[key]
        if change then change(flags[key]) end
    end)
end
option(1,0,"HUD","Enable HUD")
option(1,1,"FPS","Show frame rate")
option(2,0,"Light","White text",function(on) hudText.TextColor3=on and white or cyan end)
option(2,1,"Clear","Transparent panel",function(on) hud.BackgroundTransparency=on and 1 or 0 end)
option(3,0,"Clock","Show local time")
option(4,0,"Right","Align HUD right",function(on) hud.Position=on and dim(1,-181,0,18) or px(18,18) end)
label(tabs[4].page,"RightShift   Toggle menu       End   Close Exora",15,72,435,20,11,grey,false).TextXAlignment=Enum.TextXAlignment.Left
selectTab(1)

local busy=false
local function showProducts()
    switch(products)
    catalog.Rotation=-9
    catalog.Position=px(10,292)
    tween(catalog,.52,{Position=px(10,82),Rotation=0})
    busy=false
end
local function chooseRoblox()
    if stage~="Products" or busy then return end
    switch(details)
end
local function goBack()
    if busy then return end
    hud.Visible=false
    showProducts()
end
local function startLaunch()
    if busy or stage~="Roblox" then return end
    busy=true
    local now=DateTime.now():ToLocalTime()
    last.Text=string.format("%02d.%02d.%04d",now.Day,now.Month,now.Year)
    sequence({{"Preparing interface...",1.2},{"Waiting for game to load...",1.45},{"Processing...",1.24}},function()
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
    fade(button,input.Text~="" and .39 or 1)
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
    stripe.BackgroundColor3=valid and green or rgb(247,133,115)
    notice.BackgroundColor3=valid and rgb(26,72,39) or rgb(81,40,44)
    noticeLabel.Text=valid and "Authentication successful" or "Local preview  ·  Enter DEMO"
    notice.Position=px(77,324)
    notice.Visible=true
    tween(notice,.2,{Position=px(77,315)})
    if not valid then busy=false fade(button,1) return end
    input.TextEditable=false
    fade(button,.24)
    if not delay(1.18) then return end
    tween(login,.22,{GroupTransparency=1})
    if not delay(.23) then return end
    sequence({{"Connecting to server...",1.12},{"Checking credentials...",1.43},
        {"Authentication complete",.75},{"",.58}},showProducts)
end
input.FocusLost:Connect(function(enter)
    focused=false
    border.Transparency=1
    showMask()
    if enter then submitDemo() end
end)
button.MouseEnter:Connect(function() if not busy then fade(button,.56) end end)
button.MouseLeave:Connect(function() if not busy then fade(button,input.Text~="" and .39 or 1) end end)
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
    if i.KeyCode==Enum.KeyCode.RightShift then
        drag=nil
        root.Visible=not root.Visible
    elseif i.KeyCode==Enum.KeyCode.End then
        gui:Destroy()
    end
end)
return gui
