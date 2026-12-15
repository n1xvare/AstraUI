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
