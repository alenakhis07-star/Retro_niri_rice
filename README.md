# Retro Minimal Dark — niri

Тёмное ретро-минималистичное оформление для **niri** (Arch / CachyOS):
острые `0px` углы, двойные пиксельные рамки, жёсткие тени без размытия, шрифт **Terminus (TTF)**,
тёмные дизер-обои и полностью сохранённая логика окон и сочетаний клавиш из `Pinky-rice-kde-niri`.

![Рабочий стол, Waybar, терминал и уведомления](docs/01-desktop-dither-dunst.png)
![Лаунчер Rofi и раскладка RU](docs/02-tiled-launcher-ru.png)
![Буфер обмена](docs/03-clipboard-meadow.png)
![Меню сеанса и CRT-teal обои](docs/04-power-crt-teal.png)

## Что входит

- **niri** (`config/niri/*.kdl`): `0px` углы, чёткая рамка `2px` (`#d6d2c4` активное / `#32353c` неактивное / `#c94c5b` срочное), жёсткая тень `5px`, быстрые анимации, все шорткаты и правила окон (`Alt+Tab`, Steam, диалоги, `eDP-1` + `DP-1`).
- **Waybar** (`config/waybar/`): верхняя панель с двойной пиксельной рамкой, инвертированным блоком активного рабочего стола, текстовыми индикаторами (`c`, `m`, `t`, `v`, `b`, `w`, `bt`, `caf`, `dnd`) и выделенным ретро-блоком раскладки **`EN` / `RU`** (`niri/language`, клик переключает раскладку).
- **Уведомления — dunst** (`config/dunst/dunstrc`): строгие `0px` карточки, шрифт `Terminus (TTF)`, прямоугольный прогресс-бар OSD громкости/яркости (`retro-osd`), режим «Не беспокоить» в Waybar (`retro-dnd`).
- **Буфер обмена — cliphist + rofi** (`bin/retro-clipboard`): `Super+V` открывает историю в ретро-окне с двойной рамкой, `Super+Shift+V` очищает историю и шлёт уведомление.
- **Терминал — kitty + fastfetch** (`config/kitty/kitty-retro.conf`, `config/fastfetch/config.jsonc`): сплошной тёмный фон `#111214`, `Terminus (TTF)` + fallback на `Symbols Nerd Font`, классический блочный курсор, сдержанная ретро-палитра ANSI.
- **Лаунчер, меню сеанса и блокировка** (`config/rofi/`, `config/swaylock/`, `bin/retro-power`, `bin/retro-lock`): единый строгий стиль, автоматическое переключение на `EN` перед блокировкой.
- **Обои** (`wallpapers/`, `Super+W` для переключения):
  - `01-dither-city-dark.png` — тёмный 1-bit Bayer-дизеринг города и деревьев
  - `02-dither-meadow-dark.png` — тёмный дизер-пейзаж с низким горизонтом
  - `03-crt-teal-dark.png` — глубокий тёмно-бирюзовый CRT-фон (отсылка к Win95)
  - `04-monolith-dots-dark.png` — ультраминималистичная тёмная точечная сетка

## Установка

```bash
git clone git@github.com:alenakhis07-star/Retro_niri_rice.git
cd Retro_niri_rice
./install.sh            # только конфиги, скрипты и обои (без sudo)
./install.sh --packages # если нужно доставить пакеты через pacman
```

Перед установкой текущие конфиги автоматически копируются в `~/.cache/retro-niri-backup-…`.

## Основные сочетания клавиш

| Клавиши | Действие |
|---|---|
| `Super+Enter` / `E` / `B` / `D` | kitty / файлы / Firefox / запуск программ (`rofi`) |
| `Super+V` / `Super+Shift+V` | история буфера обмена / очистить буфер |
| `Super+Space` | смена раскладки `EN` / `RU` |
| `Super+W` | переключить ретро-обои |
| `Super+L` / `Super+P` / `Ctrl+Alt+Del` | блокировка / меню сеанса |
| `Super+Q` / `F` / `M` / `C` / `T` | закрыть / fullscreen / maximize / центр / плавающее |
| `Super+O` / `Alt+Tab` | обзор / переключение по всем окнам |
| `Super+←↑↓→` / `Super+Alt+←↑↓→` | фокус / перемещение окон |
| `Super+1…0` / `Super+Shift+1…0` | рабочие столы / перенос окна |
| `Print` / `Ctrl+Print` / `Alt+Print` / `Super+Shift+S` | скриншоты области / экрана / окна |
| `Super+Shift+/` | подсказка всех сочетаний |
