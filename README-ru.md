# Astra UI 1.0

Для клиента Roblox с Luau. Скопируйте AstraDemo.lua целиком в редактор исполнителя и запустите. Сетевых загрузок нет. Окно помещается в gethui(), если функция доступна, иначе в PlayerGui. Повторный запуск заменяет окно с тем же Id. Для другого родителя передайте Parent в Astra.new.

RightShift или «—» сворачивает окно, звезда возвращает его. Крестик закрывает окно до следующего запуска. Перетаскивайте за заголовок активной вкладки. Поиск фильтрует названия на текущей вкладке. F показывает сообщение даже при свёрнутом окне. Чтобы изменить клавишу, нажмите на её название и затем на новую клавишу. Escape отменяет выбор.

## Свой интерфейс

В AstraDemo.lua замените всё от строки local ui=Astra.new до конца своим кодом. Либо измените Example.lua и запустите build.ps1 из PowerShell для пересборки демо. Example.lua является фрагментом. Для ModuleScript используйте содержимое Astra.lua и получите Astra через require. Если исполнитель поддерживает readfile и loadstring, можно положить Astra.lua в его рабочую папку и использовать такой скрипт.

```lua
local Astra = assert(loadstring(readfile("Astra.lua")))()
local ui = Astra.new({Title="MY UI", Id="MyPanel", Key=Enum.KeyCode.RightShift})
local page = ui:Tab("Основное")
page:Section("ЗВУК")
local volume = page:Slider({
    Name="Громкость", Id="volume", Min=0, Max=100, Step=5, Default=50,
    Suffix="%", Callback=function(value) print(value) end
})
page:Button({Name="Сброс", Label="Вернуть 50%", Callback=function()
    volume:Set(50)
    ui:Notify("Громкость", tostring(volume:Get()).."%", 2)
end})
```

## Справочник

- Tab(name) создаёт вкладку. tab:Select() открывает её. Section(text) и Text(text) добавляют заголовок и короткую подпись.
- Button принимает Name, Label и Callback. Toggle принимает логическое Default. Slider использует Min, Max, Step, Suffix. Input передаёт текст при потере фокуса. Dropdown принимает непустой массив строк Options. ColorPicker возвращает Color3. Keybind принимает Default в виде имени клавиши, Action(keyCode) при нажатии и Callback(name) при переназначении.
- У каждого элемента со значением должен быть уникальный строковый Id. По умолчанию используется Name. Доступ через ui.Controls[id]. Методы Get(), Set(value), Set(value,true) для установки без Callback. Создание элемента не вызывает Callback. При изменении Callback получает новое значение.
- ui:SetAccent(Color3) меняет цвет. ui:Toggle() управляет видимостью. ui:Destroy() удаляет окно и отключает обработчики ввода.
- ui:Export() возвращает JSON. ui:Import(json,true) восстанавливает значения без вызова Callback. Для применения связанных действий опустите true. Хранятся значения элементов, включая текстовые поля. Не вводите секреты.
- ui:Save("demo") и ui:Load("demo") возвращают успех и возможную ошибку. Используется Astra_demo.json в рабочей папке исполнителя. Сохранение перезаписывает одноимённый файл. Нужны writefile и readfile соответственно. Автозагрузки нет.
- Интерфейс рассчитан на компьютер. На небольшом экране окно уменьшается пропорционально.
