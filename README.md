<p align="center">
  <img src="https://raw.githubusercontent.com/InnK-Addons/.github/main/banners/MerfinUI.webp" alt="MerfinUI" width="100%">
</p>

<p align="center">
  <a href="https://github.com/InnK-Addons/MerfinUI/releases/latest"><img src="https://img.shields.io/github/v/release/InnK-Addons/MerfinUI?style=for-the-badge&label=%D0%B2%D0%B5%D1%80%D1%81%D0%B8%D1%8F&color=ffb31a&labelColor=0a0d1c" alt="Версия"></a>
  <a href="https://discord.gg/innk"><img src="https://img.shields.io/badge/Discord-InnK_Addons-b46bff?style=for-the-badge&logo=discord&logoColor=white&labelColor=0a0d1c" alt="Discord"></a>
</p>

<p align="center"><b>Готовая сборка интерфейса от Merfin</b></p>

### Установка

Нужны интерфейс DF UI, [ElvUI](https://github.com/InnK-Addons/ElvUI-for-Sirus) версии 9 или новее и [WeakAuras](https://github.com/InnK-Addons/WeakAuras-Sirus.su). Без WeakAuras не загрузится MerfinPlus, а без него в сборке не будет шрифтов и текстур Merfin.

Папки `MerfinUI`, `MerfinPlus` и `xCT+` из архива [последней версии](https://github.com/InnK-Addons/MerfinUI/releases/latest) положите в `Interface\AddOns`. Папка `xCT+` нужна для боевого текста xCT+: в установщике он на выбор, а быстрая установка ставит его всегда.

Установщик настроит и эти аддоны, если они установлены и включены: [Details](https://github.com/InnK-Addons/Details_Sirus), [DBM](https://github.com/InnK-Addons/DBM_For_Sirus), [ElvUI_AddOnSkins](https://github.com/InnK-Addons/ElvUI_AddOnSkins), [ElvUI_WindTools](https://github.com/InnK-Addons/ElvUI_WindTools) и Cell. Если нужного аддона нет, установщик напишет об этом в чат.

Перед установкой сохраните копию папки `WTF`. Установщик откроется сам на каждом персонаже, где его ещё не проходили. На последнем шаге нажмите «Готово»: интерфейс перезагрузится. Открыть установщик снова — `/mui`, быстрая установка — `/mui qinstall`, настройки — `/mui config` или кнопка MerfinUI в меню Esc.

### Возможности

- Установщик проводит по шагам: игровые настройки, вкладки чата, профиль ElvUI, рейд-фреймы, Details, панели команд, боевой текст, DBM, цветовая тема и оформление WindTools. Каждый шаг применяется своей кнопкой, ненужный можно пропустить. Быстрая установка делает всё сразу: выберите роль и тему, в конце интерфейс перезагрузится.
- Профили ElvUI под роль: «DPS/Tank», «Healer-H» с горизонтальными рамками группы и «Healer-V» с вертикальными. Раскладка под Full HD или Quad HD подбирается по ширине экрана. Чтобы при установке профиля остались ваши позиции рамок и панели команд, отметьте их в настройках: «Общие» → «Игнорировать модули».
- Рейд-фреймы на выбор: Cell с раскладками для группы, рейда на 10–25 и на 40 человек или рамки ElvUI. С Cell установщик выключает Clique, с рамками ElvUI выключает Cell и включает Clique.
- Боевой текст на выбор: стандартный или xCT+ с профилями для DPS/Tank и лекаря.
- В настройках: тёмная или классовая тема; классические или современные индикаторы здоровья; панели команд всегда на экране или при наведении; портреты, питомцы и полосы заклинаний; любой профиль ставится отдельно. При смене темы рамки и Cell перекрашиваются, а профиль Details ставится заново в цветах темы. «Быстрое удаление» само вписывает слово подтверждения, когда удаляете ценный предмет.
- MerfinPlus добавляет шрифты, текстуры полос и звуки Merfin в списки выбора ElvUI, WeakAuras и других аддонов. Его настройки — `/mp`.

### Ошибки и предложения

Пишите в [Discord](https://discord.gg/innk).

Полная история изменений: [CHANGELOG](CHANGELOG.md).
