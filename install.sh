#!/usr/bin/env bash
# Retro Minimal Dark — установщик оформления для niri, nvim, yazi, SDDM и macOS (терминал).
#   ./install.sh                 — установить пользовательские конфиги, nvim, yazi, скрипты и обои (без sudo; на macOS автозапуск --macos)
#   ./install.sh --macos         — установить терминальную сборку на macOS: fish, kitty, nvim, yazi, fastfetch (+ пакеты через brew)
#   ./install.sh --packages      — дополнительно поставить недостающие пакеты (включая yazi) через pacman (нужен sudo)
#   ./install.sh --sddm          — установить ретро-тему экрана входа SDDM (нужен sudo)
#   ./install.sh --battery-limit — ограничить заряд батареи ноутбука до 40% (нужен sudo)
set -euo pipefail
R="$(cd "$(dirname "$0")" && pwd)"
chmod +x "$R"/bin/* "$R"/scripts/*

if [ "${1:-}" = "--macos" ] || [ "$(uname -s)" = "Darwin" ]; then
  echo "==> Retro Minimal Dark — установка терминальной сборки для macOS (fish, kitty, nvim, yazi, fastfetch)"
  if command -v brew >/dev/null 2>&1; then
    echo "==> Установка пакетов через Homebrew..."
    brew install fish neovim yazi fastfetch eza bat fd ripgrep fzf zoxide btop jq 7zip poppler ffmpeg imagemagick || true
    brew install --cask kitty font-jetbrains-mono-nerd-font font-terminus || true
  else
    echo "   Homebrew не найден — пропускаю установку пакетов (https://brew.sh)"
  fi

  BK="$HOME/.cache/retro-macos-backup-$(date +%F-%H%M%S)"
  mkdir -p "$BK"
  echo "==> Резервная копия текущих конфигов: $BK"
  for d in fish kitty nvim yazi fastfetch; do
    [ -e "$HOME/.config/$d" ] && cp -R "$HOME/.config/$d" "$BK/" || true
  done

  echo "==> Конфиги fish, fastfetch, yazi"
  for d in fish fastfetch yazi; do
    mkdir -p "$HOME/.config/$d"
    cp -R "$R/config/$d/." "$HOME/.config/$d/"
  done

  echo "==> Терминал kitty (kitty-retro.conf)"
  mkdir -p "$HOME/.config/kitty"
  cp "$R/config/kitty/kitty-retro.conf" "$HOME/.config/kitty/kitty-retro.conf"
  touch "$HOME/.config/kitty/kitty.conf"
  grep -q '^include kitty-retro\.conf$' "$HOME/.config/kitty/kitty.conf" || printf '\ninclude kitty-retro.conf\n' >>"$HOME/.config/kitty/kitty.conf"

  echo "==> Neovim (LazyVim в стиле Retro Minimal Dark)"
  rm -rf "$HOME/.config/nvim"
  mkdir -p "$HOME/.config/nvim"
  cp -R "$R/config/nvim/." "$HOME/.config/nvim/"

  echo
  echo "Готово! Терминальная сборка Retro Minimal Dark для macOS установлена."
  echo "Резервная копия прошлых настроек: $BK"
  FISH_BIN="$(command -v fish || true)"
  if [ -n "$FISH_BIN" ] && [ "${SHELL:-}" != "$FISH_BIN" ]; then
    echo "Чтобы сделать fish оболочкой по умолчанию, выполните:"
    echo "  echo '$FISH_BIN' | sudo tee -a /etc/shells && chsh -s '$FISH_BIN'"
  fi
  exit 0
fi

if [ "${1:-}" = "--battery-limit" ]; then
  exec sudo bash "$R/scripts/battery-limit.sh" "${2:-40}"
fi

if [ "${1:-}" = "--sddm" ]; then
  echo "==> Установка темы экрана входа SDDM: retro-minimal-dark"
  sudo pacman -S --needed sddm qt6-svg
  if ! fc-list | grep -qi "Terminus (TTF)"; then
    echo "   подсказка: шрифт 'Terminus (TTF)' ставится из AUR (paru -S terminus-font-ttf)"
  fi
  sudo rm -rf /usr/share/sddm/themes/retro-minimal-dark
  sudo cp -a "$R/sddm/retro-minimal-dark" /usr/share/sddm/themes/retro-minimal-dark
  sudo mkdir -p /etc/sddm.conf.d
  sudo rm -f /etc/sddm.conf.d/10-pinky.conf
  sudo tee /etc/sddm.conf.d/10-retro.conf >/dev/null <<'EOF'
[General]
DisplayServer=wayland
GreeterEnvironment=QT_WAYLAND_SHELL_INTEGRATION=layer-shell
InputMethod=

[Wayland]
CompositorCommand=kwin_wayland --drm --no-lockscreen --no-global-shortcuts --locale1

[Theme]
Current=retro-minimal-dark
CursorTheme=Bibata-Original-Classic
CursorSize=24
EOF
  sudo systemctl enable sddm.service
  echo "Готово! Тема SDDM retro-minimal-dark установлена."
  exit 0
fi

if [ "${1:-}" = "--packages" ]; then
  echo "==> Установка пакетов для niri, yazi, nvim и ретро-шрифта Terminus"
  sudo pacman -S --needed \
    niri xwayland-satellite waybar rofi dunst swaylock-effects swayidle awww \
    kitty neovim yazi ffmpeg 7zip jq poppler fd ripgrep fzf zoxide imagemagick \
    python-nbformat jupyter-notebook \
    fastfetch btop playerctl brightnessctl grim slurp cliphist wl-clipboard \
    xdg-desktop-portal-gnome wiremix bluetui libnotify ttf-nerd-fonts-symbols \
    python-gobject
  if ! fc-list | grep -qi "Terminus (TTF)"; then
    if command -v paru >/dev/null; then
      paru -S --needed terminus-font-ttf
    elif command -v yay >/dev/null; then
      yay -S --needed terminus-font-ttf
    else
      echo "   подсказка: поставьте шрифт Terminus (TTF) из AUR: terminus-font-ttf"
    fi
  fi
fi

BK="$HOME/.cache/retro-niri-backup-$(date +%F-%H%M%S)"
mkdir -p "$BK"
echo "==> Резервная копия текущих конфигов: $BK"
for d in niri waybar rofi dunst swaylock kitty fastfetch yazi nvim gtk-3.0 gtk-4.0 wireplumber wiremix bluetui; do
  [ -e "$HOME/.config/$d" ] && cp -a "$HOME/.config/$d" "$BK/" || true
done

echo "==> Обои Retro Minimal Dark"
mkdir -p "$HOME/.local/share/wallpapers/retro-niri"
cp -a "$R/wallpapers/." "$HOME/.local/share/wallpapers/retro-niri/"
echo "$HOME/.local/share/wallpapers/retro-niri/01-dither-city-dark.png" >"$HOME/.config/retro-wallpaper"

echo "==> Конфиги niri, waybar, dunst, rofi, swaylock, fastfetch, yazi, gtk, wireplumber, wiremix, bluetui"
for d in niri waybar rofi dunst swaylock fastfetch yazi gtk-3.0 gtk-4.0 wireplumber wiremix bluetui; do
  mkdir -p "$HOME/.config/$d"
  cp -a --remove-destination "$R/config/$d/." "$HOME/.config/$d/"
done
# Удаляем оставшиеся от старой темы (Breeze/StrawberryNight/Catppuccin) файлы, перебивающие gtk.css
rm -rf "$HOME/.config/gtk-3.0/colors.css" "$HOME/.config/gtk-3.0/window_decorations.css" "$HOME/.config/gtk-3.0/assets"
rm -rf "$HOME/.config/gtk-4.0/colors.css" "$HOME/.config/gtk-4.0/gtk-dark.css" "$HOME/.config/gtk-4.0/window_decorations.css" \
  "$HOME/.config/gtk-4.0/maximized.css" "$HOME/.config/gtk-4.0/tiled.css" "$HOME/.config/gtk-4.0/assets"
rm -f "$HOME/.cache/rofi-drun-desktop.cache"
sed -i "s#@HOME@#$HOME#g" "$HOME/.config/swaylock/config"

echo "==> Neovim (LazyVim в стиле Retro Minimal Dark)"
rm -rf "$HOME/.config/nvim"
mkdir -p "$HOME/.config/nvim"
cp -a "$R/config/nvim/." "$HOME/.config/nvim/"

mkdir -p "$HOME/.config/xdg-desktop-portal"
cp "$R/config/xdg-desktop-portal/niri-portals.conf" "$HOME/.config/xdg-desktop-portal/"

echo "==> Терминал kitty (kitty-retro.conf)"
mkdir -p "$HOME/.config/kitty"
cp "$R/config/kitty/kitty-retro.conf" "$HOME/.config/kitty/kitty-retro.conf"
touch "$HOME/.config/kitty/kitty.conf"
sed -i '/^include kitty-pinky\.conf$/d' "$HOME/.config/kitty/kitty.conf"
grep -q '^include kitty-retro\.conf$' "$HOME/.config/kitty/kitty.conf" || printf '\ninclude kitty-retro.conf\n' >>"$HOME/.config/kitty/kitty.conf"

echo "==> Скрипты ~/.local/bin/retro-*"
mkdir -p "$HOME/.local/bin"
install -m755 "$R"/bin/retro-* "$HOME/.local/bin/"
mkdir -p "$HOME/Изображения/Снимки экрана"

echo "==> Цветовая схема KDE/Qt: RetroMinimalDark"
mkdir -p "$HOME/.local/share/color-schemes"
cp "$R/config/color-schemes/RetroMinimalDark.colors" "$HOME/.local/share/color-schemes/"
command -v plasma-apply-colorscheme >/dev/null && plasma-apply-colorscheme RetroMinimalDark 2>/dev/null || true

echo "==> Иконки Redacted + Tela-circle-dark (для GTK/Qt/rofi)"
mkdir -p "$HOME/.local/share/icons"
if [ ! -d "$HOME/.local/share/icons/Tela-circle-dark" ] && [ ! -d "/usr/share/icons/Tela-circle-dark" ]; then
  echo "   ставлю базовый пак Tela-circle-dark из GitHub..."
  TELA_TMP="$(mktemp -d)"
  if git clone --depth 1 https://github.com/vinceliuice/Tela-circle-icon-theme.git "$TELA_TMP"; then
    bash "$TELA_TMP/install.sh" -d "$HOME/.local/share/icons" -c standard
  else
    echo "   не удалось склонировать Tela-circle-icon-theme (проверьте интернет)"
  fi
  rm -rf "$TELA_TMP"
fi
rm -rf "$HOME/.local/share/icons/Redacted"
tar -xzf "$R/icons/redacted-icons.tar.gz" -C "$HOME/.local/share/icons/"
gtk-update-icon-cache -f "$HOME/.local/share/icons/Tela-circle-dark" 2>/dev/null || true
gtk-update-icon-cache -f "$HOME/.local/share/icons/Redacted" 2>/dev/null || true
command -v kwriteconfig6 >/dev/null && kwriteconfig6 --file kdeglobals --group Icons --key Theme Redacted || true
command -v kbuildsycoca6 >/dev/null && kbuildsycoca6 --noincremental >/dev/null 2>&1 || true

echo "==> Тема Firefox (userChrome.css + userContent.css)"
shopt -s nullglob
ff_applied=0
for ff_base in "$HOME/.mozilla/firefox" "$HOME/.config/mozilla/firefox"; do
  for prof in "$ff_base"/*.default*; do
    [ -d "$prof" ] || continue
    mkdir -p "$BK/firefox/$(basename "$prof")"
    [ -e "$prof/chrome" ] && cp -a "$prof/chrome" "$BK/firefox/$(basename "$prof")/" || true
    [ -e "$prof/user.js" ] && cp -a "$prof/user.js" "$BK/firefox/$(basename "$prof")/" || true
    mkdir -p "$prof/chrome"
    cp -a "$R/config/firefox/chrome/." "$prof/chrome/"
    # Добавляем нужные user_pref, не затирая прочие пользовательские настройки в user.js
    touch "$prof/user.js"
    while IFS= read -r line; do
      [ -z "$line" ] && continue
      case "$line" in //*) continue ;; esac
      key=$(printf '%s' "$line" | sed -n 's/^user_pref("\([^"]*\)".*/\1/p')
      [ -n "$key" ] && sed -i "/user_pref(\"$key\"/d" "$prof/user.js"
      printf '%s\n' "$line" >>"$prof/user.js"
    done <"$R/config/firefox/user.js"
    ff_applied=$((ff_applied + 1))
  done
done
shopt -u nullglob
[ "$ff_applied" -gt 0 ] && echo "   применено к профилям Firefox: $ff_applied (перезапусти Firefox)" || echo "   профиль Firefox пока не найден — запусти Firefox один раз и повтори ./install.sh"

echo "==> Файловый менеджер yazi по умолчанию в niri, D-Bus FileManager1 и тёмная схема GTK"
mkdir -p "$HOME/.local/share/applications" "$HOME/.local/share/dbus-1/services"
cp "$R/config/applications/yazi-kitty.desktop" "$HOME/.local/share/applications/"
printf '[Default Applications]\ninode/directory=yazi-kitty.desktop\n' >"$HOME/.config/niri-mimeapps.list"
printf '[D-BUS Service]\nName=org.freedesktop.FileManager1\nExec=%s/.local/bin/retro-filemanager1\n' "$HOME" \
  >"$HOME/.local/share/dbus-1/services/org.freedesktop.FileManager1.service"
update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null || true
gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark' 2>/dev/null || true
gsettings set org.gnome.desktop.interface icon-theme 'Redacted' 2>/dev/null || true
gsettings set org.gnome.desktop.interface font-name 'Terminus (TTF) 12' 2>/dev/null || true
gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Original-Classic' 2>/dev/null || true

# Если запущено внутри активной сессии niri — мягко перезапускаем бар и уведомления
if [ -n "${NIRI_SOCKET:-}" ]; then
  echo "==> Применяю изменения в текущей сессии niri..."
  pkill -x waybar 2>/dev/null || true
  nohup waybar >/dev/null 2>&1 &
  pkill -x dunst 2>/dev/null || true
  nohup dunst >/dev/null 2>&1 &
  awww img "$(cat "$HOME/.config/retro-wallpaper")" --transition-type wipe --transition-duration 0.4 2>/dev/null || true
  wpctl clear-default 2>/dev/null || true
  systemctl --user restart wireplumber 2>/dev/null || true
fi

echo
echo "Готово! Retro Minimal Dark (niri + nvim + yazi + firefox) установлен."
echo "Для темы экрана входа SDDM:  ./install.sh --sddm"
echo "Для лимита батареи 40%:      ./install.sh --battery-limit"
echo "Резервная копия прошлых настроек: $BK"
