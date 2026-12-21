#!/usr/bin/env bash
# Retro Minimal Dark — установщик оформления для niri.
#   ./install.sh                — установить конфиги, скрипты и обои (без sudo)
#   ./install.sh --packages     — дополнительно поставить недостающие пакеты через pacman (нужен sudo)
#   ./install.sh --battery-limit — ограничить заряд батареи ноутбука до 40% (нужен sudo)
set -euo pipefail
R="$(cd "$(dirname "$0")" && pwd)"
chmod +x "$R"/bin/* "$R"/scripts/*

if [ "${1:-}" = "--battery-limit" ]; then
  exec sudo bash "$R/scripts/battery-limit.sh" "${2:-40}"
fi

if [ "${1:-}" = "--packages" ]; then
  echo "==> Установка пакетов для niri и ретро-шрифта Terminus"
  sudo pacman -S --needed \
    niri xwayland-satellite waybar rofi dunst swaylock-effects swayidle awww \
    kitty fastfetch btop playerctl brightnessctl grim slurp cliphist wl-clipboard \
    xdg-desktop-portal-gnome pavucontrol libnotify terminus-font-ttf ttf-nerd-fonts-symbols
fi

BK="$HOME/.cache/retro-niri-backup-$(date +%F-%H%M%S)"
mkdir -p "$BK"
echo "==> Резервная копия текущих конфигов: $BK"
for d in niri waybar rofi dunst swaylock kitty fastfetch; do
  [ -e "$HOME/.config/$d" ] && cp -a "$HOME/.config/$d" "$BK/" || true
done

echo "==> Обои Retro Minimal Dark"
mkdir -p "$HOME/.local/share/wallpapers/retro-niri"
cp -a "$R/wallpapers/." "$HOME/.local/share/wallpapers/retro-niri/"
echo "$HOME/.local/share/wallpapers/retro-niri/01-dither-city-dark.png" > "$HOME/.config/retro-wallpaper"

echo "==> Конфиги niri, waybar, dunst, rofi, swaylock, fastfetch"
for d in niri waybar rofi dunst swaylock fastfetch; do
  mkdir -p "$HOME/.config/$d"
  cp -a "$R/config/$d/." "$HOME/.config/$d/"
done
sed -i "s#@HOME@#$HOME#g" "$HOME/.config/swaylock/config"

mkdir -p "$HOME/.config/xdg-desktop-portal"
cp "$R/config/xdg-desktop-portal/niri-portals.conf" "$HOME/.config/xdg-desktop-portal/"

echo "==> Терминал kitty (kitty-retro.conf)"
mkdir -p "$HOME/.config/kitty"
cp "$R/config/kitty/kitty-retro.conf" "$HOME/.config/kitty/kitty-retro.conf"
touch "$HOME/.config/kitty/kitty.conf"
# Убираем прошлую тему pinky, если была подключена, и подключаем retro
sed -i '/^include kitty-pinky\.conf$/d' "$HOME/.config/kitty/kitty.conf"
grep -q '^include kitty-retro\.conf$' "$HOME/.config/kitty/kitty.conf" || printf '\ninclude kitty-retro.conf\n' >> "$HOME/.config/kitty/kitty.conf"

echo "==> Скрипты ~/.local/bin/retro-*"
mkdir -p "$HOME/.local/bin"
install -m755 "$R"/bin/retro-* "$HOME/.local/bin/"
mkdir -p "$HOME/Изображения/Снимки экрана"

echo "==> Ретро-иконки Retro98 (поверх SE98C)"
mkdir -p "$HOME/.local/share/icons"
rm -rf "$HOME/.local/share/icons/Retro98"
cp -a "$R/icons/Retro98" "$HOME/.local/share/icons/Retro98"
gtk-update-icon-cache -f "$HOME/.local/share/icons/Retro98" 2>/dev/null || true

echo "==> D-Bus FileManager1, тёмная схема GTK и ретро-иконки Retro98"
mkdir -p "$HOME/.local/share/dbus-1/services"
printf '[D-BUS Service]\nName=org.freedesktop.FileManager1\nExec=%s/.local/bin/retro-filemanager1\n' "$HOME" \
  > "$HOME/.local/share/dbus-1/services/org.freedesktop.FileManager1.service"
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null || true
gsettings set org.gnome.desktop.interface icon-theme 'Retro98' 2>/dev/null || true

# Если запущено внутри активной сессии niri — мягко перезапускаем бар и уведомления
if [ -n "${NIRI_SOCKET:-}" ]; then
  echo "==> Применяю изменения в текущей сессии niri..."
  pkill -x waybar 2>/dev/null || true
  nohup waybar >/dev/null 2>&1 &
  pkill -x dunst 2>/dev/null || true
  nohup dunst >/dev/null 2>&1 &
  awww img "$(cat "$HOME/.config/retro-wallpaper")" --transition-type wipe --transition-duration 0.4 2>/dev/null || true
fi

echo
echo "Готово! Retro Minimal Dark для niri установлен."
echo "Резервная копия прошлых настроек: $BK"
