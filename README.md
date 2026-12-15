# Astra UI 2.1

## Project Exora · отдельное демо

```lua
assert(loadstring(game:HttpGet("https://raw.githubusercontent.com/n1xvare/AstraUI/main/Exora.lua")))()
```

1. Введите `DEMO` и нажмите **Authenticate** или Enter.
2. После анимации выберите **Roblox**. Карточки Rust и Fortnite заблокированы.
3. Нажмите **Launch** для перехода в меню. Включите панель клавишей **H** или галочкой **Enable HUD**. **Products** вернёт вас к выбору продукта.

Вкладка **Visuals** меняет цвет текста и прозрачность панели. В **Clock** можно включить часы и секунды, в **Session** — FPS и таймер сессии. **Layout** переносит панель вправо, а **Settings** уменьшает меню. На широком экране сверху доступны три кнопки для быстрого перехода к HUD, Session и Settings.

За верхнюю часть можно перетащить окно. **RightShift** скрывает меню, **End** закрывает Exora.

Это локальная демонстрация. Этапы подключения и проверки показаны по таймеру. Введённый текст не записывается и не передаётся. Launch открывает встроенный интерфейс, не запускает другие программы. Лесной фон и обложки загружаются с GitHub. Для их отображения нужны writefile и getcustomasset или getsynasset.

## Библиотека Astra

Клиентская библиотека интерфейсов для Roblox на Luau. В демо можно собрать панель с FPS, часами и секундомером, переместить её мышью и сохранить положение в профиле.

## Запуск

```lua
assert(loadstring(game:HttpGet("https://raw.githubusercontent.com/n1xvare/AstraUI/main/AstraDemo.lua")))()
```

**RightShift** сворачивает и возвращает меню. **F** включает и выключает HUD. Нажмите на клавишу в разделе управления для переназначения. Крестик завершает работу интерфейса.

- **Виджеты** управляют содержимым, размером и фоном панели. Нажмите на стрелку у переключателя, чтобы свернуть группу.
- **Редактор** позволяет перетаскивать HUD по превью. Панель можно двигать и после сворачивания меню.
- **Оформление** меняет оттенок шёлка, движение бликов, яркость, размытие игровой сцены и размер меню.
- **Уведомления** позволяют проверить текст и длительность показа.
- **Клавиши** задают быстрый доступ к редактору, сбросу таймера и профилям.
- **Профили** сохраняют настройки локально через `writefile` и `readfile`.

Загрузчик выполняет текущую версию [AstraDemo.lua](AstraDemo.lua) из ветки main. Для закрепления кода укажите полный хеш коммита вместо main в строке запуска. Для текстур нужны `getcustomasset` или `getsynasset`, запись файлов и HTTP. Без этих функций остаётся градиентный фон.

## Собственное окно

```lua
local Astra = assert(loadstring(game:HttpGet("https://raw.githubusercontent.com/n1xvare/AstraUI/main/Astra.lua")))()
local ui = Astra.new({Title="Astra", Id="MyMenu"})
local page = ui:Tab("Основное")

local enabled = page:Toggle({
    Name="Уведомления", Description="Показывать сообщения в углу экрана",
    Id="enabled", Default=true
})
page:Section("Параметры")
local duration = page:Slider({Name="Длительность", Min=1, Max=10, Default=3, Suffix=" с"})
page:Button({Name="Проверка", Label="Показать", Callback=function()
    if enabled:Get() then ui:Notify("Astra", "Меню работает", duration:Get()) end
end})

page:Section("Оформление", "right")
page:ColorPicker({Name="Акцент", Inline=true, Accent=true, Callback=function(c)
    ui:SetAccent(c)
end})
```

[Справочник](README-ru.md) · [Код примера](Example.lua) · [Графика](assets)
