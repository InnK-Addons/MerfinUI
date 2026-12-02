local _, MerfinPlus = ...

MerfinPlus.L = {}
local L = MerfinPlus.L

local locale = GAME_LOCALE or GetLocale()

-- ruRU
if locale == "ruRU" then
  L["A reload of the interface is required for this change to take effect.\n\nReload now?"] =
    "Для применения этого изменения требуется перезагрузка интерфейса.\n\nПерезагрузить сейчас?"
  L["Author: "] = "Автор: "
  L["Version:"] = "Версия:"
  L["Media"] = "Медиа"
  L["MerfinPlus provides custom fonts, textures, and utilities that enhance or support WeakAuras and other Merfin UI components."] =
    "MerfinPlus предоставляет пользовательские шрифты, текстуры и утилиты для улучшения или поддержки WeakAuras и других компонентов интерфейса Merfin."
  L["Change primary fonts and status bar textures used by Merfin features. A UI reload is required."] =
    "Измените основные шрифты и текстуры полос состояния. Требуется перезагрузка интерфейса."
  L["Select font for element "] = "Выберите шрифт для элемента "
  L["Select status bar texture for element "] =
    "Выберите текстуру полосы состояния для элемента "
  L["Profiles"] = "Профили"
end

-- Make missing translations available
setmetatable(MerfinPlus.L, {
  __index = function(self, key)
    self[key] = key or ""
    return key
  end,
})
