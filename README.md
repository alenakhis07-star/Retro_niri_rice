# Retro Minimal Dark — niri

Тёмное ретро-минималистичное оформление для **niri** (Arch / CachyOS):
острые `0px` углы, двойные пиксельные рамки, жёсткие тени без размытия, шрифт **Terminus (TTF)**,
тёмные дизер-обои и полностью сохранённая логика окон и сочетаний клавиш из `Pinky-rice-kde-niri`.

![Рабочий стол, Waybar, терминал и уведомления](docs/01-desktop-dither-dunst.png)
![Лаунчер Rofi и раскладка RU](docs/02-tiled-launcher-ru.png)
![Буфер обмена](docs/03-clipboard-meadow.png)
![Меню сеанса и CRT-teal обои](docs/04-power-crt-teal.png)

## Что входит

- **niri** (`config/niri/*.kdl`): `0px` углы, тонкая рамка `1px` (`#d6d2c4` активное / `#32353c` неактивное / `#c94c5b` срочное), жёсткая тень `4px`, быстрые анимации, все шорткаты и правила окон (`Alt+Tab`, Steam, диалоги, `eDP-1` + `DP-1`).
- **Waybar** (`config/waybar/`): верхняя панель с двойной пиксельной рамкой, инвертированным блоком активного рабочего стола, текстовыми индикаторами (`c`, `m`, `t`, `v`, `b`, `eth`/`w`, `bt`, `caf`, `dnd`), чистым индикатором раскладки **`EN` / `RU`** без рамки и датой формата `21.12.2026`.
- **Ретро-иконки (`SE98C`)**: классические пиксельные иконки Win98 для лаунчера `rofi`, уведомлений `dunst` и GTK-приложений.
- **Уведомления — dunst** (`config/dunst/dunstrc`): строгие `0px` карточки с тонкой `1px` рамкой, шрифт `Terminus (TTF)`, прямоугольный прогресс-бар OSD громкости/яркости (`retro-osd`), режим «Не беспокоить» в Waybar (`retro-dnd`).
- **Буфер обмена — cliphist + rofi** (`bin/retro-clipboard`): `Super+V` открывает историю в ретро-окне с двойной рамкой, `Super+Shift+V` очищает историю и шлёт уведомление.
- **Терминал — kitty + fastfetch** (`config/kitty/kitty-retro.conf`, `config/fastfetch/`): сплошной тёмный фон `#111214`, `Terminus (TTF)` + ровный моноширинный Брайль (`JetBrainsMono Nerd Font Mono`), классический блочный курсор, короткий `fastfetch` с Braille-котёнком.
- **Ограничение заряда батареи до 40%** (`scripts/battery-limit.sh`): загружает `msi-ec`, ставит `charge_control_end_threshold=40` и включает systemd-сервис для автоприменения при старте и после сна.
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
./install.sh                 # только конфиги, скрипты и обои (без sudo)
./install.sh --packages      # если нужно доставить пакеты через pacman
./install.sh --battery-limit # ограничить заряд батареи ноутбука до 40% (нужен sudo)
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
