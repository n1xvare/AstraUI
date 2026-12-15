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

