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
local function fit()
    local viewport=gui.AbsoluteSize
    scale.Scale=math.clamp(math.min(viewport.X/410,viewport.Y/385),.1,1)
    root.Position=dim(.5,0,.5,0)
    drag=nil
end
connect(gui:GetPropertyChangedSignal("AbsoluteSize"),fit)
fit()

-- The forest is the only bitmap. The UI is built from Roblox controls.
local window=panel(root,"Window",3,16,404,361,rgb(19,20,26),16)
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
local title=label(root,"",55,43,300,26,17,white,true)
title.RichText=true
title.Text='Project <font color="#83A8EC">Exora</font>'
label(root,"Script",55,70,300,16,11,grey,false).Name="Subtitle"
local card=panel(root,"Authentication",55,109,300,174,rgb(10,10,15),14)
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

local input=surface("TextBox",root,"LicenseKey",72,184,266,38)
input.Text=""
input.ClearTextOnFocus=false
input.TextSize=14
input.TextColor3=white
input.TextTransparency=1
input.MultiLine=false
input.ClipsDescendants=true
make("UICorner",input,{CornerRadius=UDim.new(0,8)})
local border=make("UIStroke",input,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=blue,Transparency=1})
local mask=label(root,"",82,184,246,38,14,white,false)
mask.TextXAlignment=Enum.TextXAlignment.Left
mask.TextTruncate=Enum.TextTruncate.AtEnd
local button=surface("TextButton",root,"Authenticate",77,236,256,34)
button.Text=""
button.AutoButtonColor=false
button.BackgroundColor3=rgb(117,149,235)
make("UICorner",button,{CornerRadius=UDim.new(0,16)})
local notice=label(root,"",31,288,348,23,11,grey,false)
local focused=false
local function showMask()
    local n=math.min(24,utf8.len(input.Text) or 0)
    mask.Text=string.rep("•",n)..(focused and "│" or "")
end
input:GetPropertyChangedSignal("Text"):Connect(function()
    notice.Text=""
    fade(button,1)
    showMask()
end)
input.Focused:Connect(function()
    focused=true
    border.Transparency=.45
    showMask()
end)
local function submitDemo()
    local valid=input.Text=="DEMO"
    input.Text=""
    showMask()
    notice.TextColor3=valid and rgb(116,215,149) or grey
    notice.Text=valid and "Demo accepted" or "Local preview  ·  Enter DEMO"
    if valid then button.BackgroundColor3=rgb(96,194,130) fade(button,.74) end
end
input.FocusLost:Connect(function(enter)
    focused=false
    border.Transparency=1
    showMask()
    if enter then submitDemo() end
end)
button.MouseEnter:Connect(function() button.BackgroundColor3=rgb(117,149,235) fade(button,.83) end)
button.MouseLeave:Connect(function() fade(button,1) end)
button.Activated:Connect(submitDemo)
local header=panel(root,"DragRegion",0,0,410,107)
header.Active=true
header.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
        drag={input=i,origin=i.Position,initial=root.Position}
    end
end)
connect(UIS.InputChanged,function(i)
    if not drag then return end
    if i~=drag.input and not (i.UserInputType==Enum.UserInputType.MouseMovement and drag.input.UserInputType==Enum.UserInputType.MouseButton1) then return end
    local dx=i.Position.X-drag.origin.X
    local dy=i.Position.Y-drag.origin.Y
    local x=math.max(0,(gui.AbsoluteSize.X-410*scale.Scale)/2)
    local y=math.max(0,(gui.AbsoluteSize.Y-385*scale.Scale)/2)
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
