-- Project Vector | Local UI study. Use only the sample code DEMO.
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
local id="ProjectVectorDemo"
local old=parent:FindFirstChild(id)
if old then old:Destroy() end
local gui=make("ScreenGui",parent,{Name=id,ResetOnSpawn=false,DisplayOrder=110,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local root=panel(gui,"Vector",0,0,410,385)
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

-- A native fallback keeps the controls usable without executor file APIs.
local fallback=panel(root,"Native",0,0,410,385,rgb(8,34,46),7)
local body=panel(fallback,"Window",3,16,404,361,rgb(255,255,255),16)
make("UIGradient",body,{Rotation=90,Color=ColorSequence.new({
    ColorSequenceKeypoint.new(0,rgb(39,39,43)),
    ColorSequenceKeypoint.new(.48,rgb(17,17,21)),
    ColorSequenceKeypoint.new(1,rgb(19,18,23))})})
local white,blue,grey=rgb(239,240,245),rgb(113,143,202),rgb(172,174,183)
label(fallback,"Project",145,45,62,22,16,white,true)
label(fallback,"Vector",206,45,56,22,16,blue,true)
label(fallback,"External Software Solutions",64,68,282,17,10,grey,false)
local card=panel(fallback,"Card",59,110,290,160,rgb(19,19,23),14)
make("UIStroke",card,{Thickness=1,Color=rgb(34,34,41)})
panel(card,"Header",1,1,288,40,rgb(29,29,33),12)
local function key(parent,x,y,color)
    local ring=panel(parent,"Ring",x+4,y,6,6,nil,3)
    make("UIStroke",ring,{Color=color,Thickness=2})
    panel(parent,"Stem",x,y+6,7,2,color,1).Rotation=-45
    panel(parent,"Bit",x+1,y+8,3,2,color,1)
end
key(card,18,16,blue)
label(card,"Authentication",34,11,76,19,10,white,true)
panel(card,"Badge",216,13,60,15,rgb(24,49,35),8)
label(card,"Secure",216,13,60,15,8,rgb(109,223,135),true)
key(card,21,57,grey)
label(card,"License Key",34,53,48,14,8,grey,false)
panel(card,"Input",11,68,268,39,rgb(22,32,42),7)
panel(card,"Submit",19,121,253,33,rgb(35,42,64),16)
label(card,"Authenticate",19,121,253,33,10,grey,true)

-- Render the supplied artwork at native pixel coordinates, split at control boundaries.
local art=panel(root,"Artwork",0,0,410,385)
art.Visible=false
local function sprite(parent,name,x,y,w,h,url,sx,sy)
    local image=surface("ImageLabel",parent,name,x,y,w,h)
    image.ImageRectOffset=vec(sx or x,sy or y)
    image.ImageRectSize=vec(w,h)
    image.Image=url
    return image
end
local function loadArt()
    local register=getcustomasset or getsynasset
    if type(register)~="function" or type(writefile)~="function" then return end
    local path="AstraUI_vector410_v1.png"
    if type(isfile)~="function" or not isfile(path) then
        local data=game:HttpGet("https://raw.githubusercontent.com/n1xvare/AstraUI/main/assets/vector-410.png")
        assert(#data==92973 and data:sub(1,8)=="\137PNG\r\n\26\n")
        writefile(path,data)
    end
    local url=register(path)
    if dead or not url then return end
    local banner=sprite(art,"Brand",0,0,410,110,url)
    sprite(art,"Left",0,110,59,160,url)
    sprite(art,"Right",349,110,61,160,url)
    sprite(art,"Base",0,270,410,115,url)
    sprite(art,"Authentication",59,110,290,42,url)
    sprite(art,"License",59,152,290,69,url)
    local submit=panel(art,"ButtonArt",59,221,290,49)
    sprite(submit,"Button",0,0,290,49,url,59,221)
    -- Replace the captured mouse crosshair with the adjacent blank part of the button.
    sprite(submit,"CleanEdge",136,1,20,19,url,216,222)
    local function ready()
        if not dead and banner.IsLoaded then
            art.Visible=true
            fallback.Visible=false
        end
    end
    banner:GetPropertyChangedSignal("IsLoaded"):Connect(ready)
    ready()
end
task.spawn(function() pcall(loadArt) end)

local input=surface("TextBox",root,"LicenseKey",70,177,268,42)
input.Text=""
input.ClearTextOnFocus=false
input.TextSize=14
input.TextColor3=white
input.TextTransparency=1
input.MultiLine=false
input.ClipsDescendants=true
make("UICorner",input,{CornerRadius=UDim.new(0,8)})
local border=make("UIStroke",input,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=blue,Transparency=1})
local mask=label(root,"",81,179,246,38,14,white,false)
mask.TextXAlignment=Enum.TextXAlignment.Left
mask.TextTruncate=Enum.TextTruncate.AtEnd
local button=surface("TextButton",root,"Authenticate",78,231,253,33)
button.Text=""
button.AutoButtonColor=false
button.BackgroundColor3=rgb(117,149,235)
make("UICorner",button,{CornerRadius=UDim.new(0,16)})
local notice=label(root,"",31,278,348,23,11,grey,false)
local focused=false
local function showMask()
    local n=math.min(24,utf8.len(input.Text) or 0)
    mask.Text=string.rep("•",n)..(focused and "│" or "")
end
input:GetPropertyChangedSignal("Text"):Connect(function()
    notice.Text=""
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
