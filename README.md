# Astra UI

Библиотека интерфейсов для Roblox на Luau. В демо можно настроить уведомления, выбрать цвет интерфейса и сохранить свой профиль.

## Запуск демо

Вставьте строку в исполнитель с поддержкой `game:HttpGet` и `loadstring`.

```lua
assert(loadstring(game:HttpGet("https://raw.githubusercontent.com/n1xvare/AstraUI/main/AstraDemo.lua")))()
```

**RightShift** скрывает и возвращает окно. **F** показывает уведомление. Крестик полностью закрывает демо.

Строка запускает код из текущей ветки `main`. Перед запуском проверьте [исходник демо](AstraDemo.lua). Для запуска фиксированной версии замените `main` в URL полным хешем нужного коммита.

## Подключение библиотеки

```lua
local Astra = assert(loadstring(game:HttpGet("https://raw.githubusercontent.com/n1xvare/AstraUI/main/Astra.lua")))()
local ui = Astra.new({Title="ASTRA", Id="MyMenu"})
local page = ui:Tab("Главная")
page:Button({
    Name="Уведомление",
    Label="Показать",
    Callback=function() ui:Notify("Astra UI", "Меню работает", 3) end
})
```

[Справочник на русском](README-ru.md) · [Пример интерфейса](Example.lua) · [Автономное демо](AstraDemo.lua)
