# Retro Minimal Dark — niri

Тёмное ретро-минималистичное оформление для **niri** (Arch / CachyOS):
острые `0px` углы, двойные пиксельные рамки, жёсткие тени без размытия, шрифт **Terminus (TTF)**,
тёмные дизер-обои и полностью сохранённая логика окон и сочетаний клавиш из `Pinky-rice-kde-niri`.

![Рабочий стол, Waybar, терминал и уведомления](docs/01-desktop-dither-dunst.png)
![Лаунчер Rofi и раскладка RU](docs/02-tiled-launcher-ru.png)
![Буфер обмена](docs/03-clipboard-meadow.png)
![Меню сеанса и CRT-teal обои](docs/04-power-crt-teal.png)
![Neovim и Yazi](docs/05-nvim-and-yazi.png)
![Экран входа SDDM](docs/06-sddm-login.png)
![Firefox в стиле Retro Minimal Dark](docs/07-firefox.png)

## Что входит

- **niri** (`config/niri/*.kdl`): `0px` углы, чёткая рамка `2px` (`#b5b2a6` активное / `#32353c` неактивное / `#c94c5b` срочное), аккуратная жёсткая тень `3px`, быстрые анимации, все шорткаты и правила окон (`Alt+Tab`, Steam, диалоги, `eDP-1` + `DP-1`).
- **Waybar** (`config/waybar/`): верхняя панель с `2px` рамкой, инвертированным блоком активного рабочего стола, плавным миганием срочных воркспейсов, временем по центру, текстовыми индикаторами (`c`, `m`, `t`, `l` — яркость экрана ноутбука, `v`, `b`, `eth`/`w`, `bt`, `caf`, `dnd`), выделенным блоком раскладки **`EN` / `RU`** и датой формата `21.12.2026` справа.
- **Звук и Bluetooth — wiremix + bluetui + WirePlumber** (`config/wiremix/`, `config/bluetui/`, `config/wireplumber/`): компактные выпадающие TUI-окна под Waybar (`620×540`, закрытие по `Esc`), понятные названия аудиоустройств и автопереключение звука на Bluetooth-наушники при подключении.
- **GTK3 / GTK4, KDE/Qt и иконки** (`config/gtk-3.0/`, `config/gtk-4.0/`, `config/color-schemes/RetroMinimalDark.colors`, `icons/`): тёмная ретро-тема с `0px` углами и шрифтом `Terminus (TTF)` + цветовая схема `RetroMinimalDark` для Dolphin/Qt6 и иконки **`Redacted`** (на базе `Tela-circle-dark`) для GTK/Qt-приложений и `rofi`.
- **Уведомления — dunst** (`config/dunst/dunstrc`): строгие `0px` карточки с `2px` рамкой без цветных иконок (только бесцветные ретро-символы `■`, `·`, `!`, `♪`, `☼`, `●`, `○`), шрифт `Terminus (TTF)`, прямоугольный прогресс-бар OSD (`retro-osd`), режим «Не беспокоить» (`retro-dnd`).
- **Буфер обмена — cliphist + rofi** (`bin/retro-clipboard`): `Super+V` открывает историю в ретро-окне с двойной рамкой, `Super+Shift+V` очищает историю и шлёт уведомление.
- **Терминал — kitty + fastfetch** (`config/kitty/kitty-retro.conf`, `config/fastfetch/`): сплошной тёмный фон `#111214`, `Terminus (TTF)` + ровный моноширинный Брайль (`JetBrainsMono Nerd Font Mono`), классический блочный курсор, короткий `fastfetch` с Braille-котёнком.
- **Neovim (LazyVim)** (`config/nvim/`): вся IDE-начинка из прошлой сборки (`clangd`, `pyright`, `ruff`, `bashls`, `cmake-tools`, `<Space>r`, `<Space>m`, русская раскладка), поддержка **Markdown (`*.md`)** (`render-markdown.nvim`, `marksman` LSP, мягкий перенос, `<Space>mp` — рендер, `<Space>mx` — чекбокс) и встроенная поддержка Jupyter Notebooks **`*.ipynb`** (`<Space>jc` — ячейка, `<Space>ja` — весь ноутбук, `<Space>jb` — открыть в браузере), в тёмном ретро-монохроме с `single`-рамками и плоским `lualine`.
- **Файловый менеджер — yazi** (`config/yazi/`, `Super+E`): заменяет Nautilus; строгий `plain`-стиль с инверсией выделения, интеграция с `nvim` и `org.freedesktop.FileManager1` («показать в папке»).
- **Экран входа — SDDM** (`sddm/retro-minimal-dark/`): лёгкая Qt6 QML-тема с дизер-фоном, верхней ретро-полосой статуса, датой через точку, индикатором раскладки и классическим окном входа `OK / Clear / niri`.
- **Firefox** (`config/firefox/`): `userChrome.css`, `userContent.css` и `user.js` — `0px` углы, тонкие `1px` рамки, инвертированная активная вкладка (`#d6d2c4` / `#111214`), шрифт `Terminus (TTF)` и тёмная стартовая страница `about:newtab`.
- **Obsidian** (`config/obsidian/themes/Retro Minimal Dark/`): тема только для интерфейса (`0px` углы, `2px` рамки, инверсия активных вкладок и пунктов меню, шрифт `Terminus (TTF)` без изменения стилей самих конспектов).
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
./install.sh                 # пользовательские конфиги (niri, nvim, yazi, скрипты, обои — без sudo)
./install.sh --macos         # терминальная сборка для macOS (fish, kitty, nvim, yazi, fastfetch + brew)
./install.sh --packages      # поставить недостающие пакеты (включая yazi) через pacman
./install.sh --sddm          # установить тему экрана входа SDDM (нужен sudo)
./install.sh --battery-limit # ограничить заряд батареи ноутбука до 40% (нужен sudo)
```

Перед установкой текущие конфиги автоматически копируются в `~/.cache/retro-niri-backup-…`.

## Основные сочетания клавиш

| Клавиши | Действие |
|---|---|
| `Super+Enter` / `E` / `B` / `D` | kitty / yazi (файлы) / Firefox / запуск программ (`rofi`) |
| `Super+V` / `Super+Shift+V` | история буфера обмена / очистить буфер |
| `Super+Space` | смена раскладки `EN` / `RU` |
| `Super+W` | переключить ретро-обои |
| `Ctrl+Alt+L` / `Super+P` / `Ctrl+Alt+Del` | блокировка / меню сеанса |
| `Super+Q` / `F` / `M` / `C` / `T` | закрыть / fullscreen / maximize / центр / плавающее |
| `Super+O` / `Alt+Tab` | обзор / переключение по всем окнам |
| `Super+H/J/K/L` / `Super+Alt+H/J/K/L` | фокус / перемещение окон (vim-стиль) |
| `Super+1…0` / `Super+Shift+1…0` | рабочие столы / перенос окна |
| `Print` / `Ctrl+Print` / `Alt+Print` / `Super+Shift+S` | скриншоты области / экрана / окна |
| `Super+Shift+/` | подсказка всех сочетаний |
