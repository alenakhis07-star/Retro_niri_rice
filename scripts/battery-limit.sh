#!/usr/bin/env bash
# Ограничение заряда батареи ноутбука (MSI через msi-ec или любой ноутбук с charge_control_end_threshold).
# Использование:
#   sudo bash scripts/battery-limit.sh       — ограничить заряд до 40% (и сохранить автоприменение при загрузке/после сна)
#   sudo bash scripts/battery-limit.sh 60    — задать другой порог (например, 60%)
#   sudo bash scripts/battery-limit.sh --off — снять ограничение (вернуть 100% и удалить сервис)
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  exec sudo bash "$0" "$@"
fi

if [ "${1:-}" = "--off" ]; then
  systemctl disable --now retro-battery-limit.service 2>/dev/null || true
  rm -f /etc/systemd/system/retro-battery-limit.service
  systemctl daemon-reload
  for f in /sys/class/power_supply/BAT*/charge_control_end_threshold; do
    [ -e "$f" ] && echo 100 > "$f" || true
  done
  echo "Ограничение заряда снято (100%)."
  exit 0
fi

LIMIT="${1:-40}"
START=$(( LIMIT > 10 ? LIMIT - 5 : 0 ))

# Подгружаем msi-ec для ноутбуков MSI, если доступен в ядре
if modinfo msi-ec >/dev/null 2>&1; then
  modprobe msi-ec 2>/dev/null || true
  printf 'msi-ec\n' > /etc/modules-load.d/msi-ec.conf
fi

# Ищем интерфейс управления порогом заряда
END_FILE=""
START_FILE=""
for bat in /sys/class/power_supply/BAT*; do
  if [ -e "$bat/charge_control_end_threshold" ]; then
    END_FILE="$bat/charge_control_end_threshold"
    [ -e "$bat/charge_control_start_threshold" ] && START_FILE="$bat/charge_control_start_threshold"
    break
  fi
done

if [ -z "$END_FILE" ]; then
  echo "Не найден /sys/class/power_supply/BAT*/charge_control_end_threshold." >&2
  echo "Проверь, поддерживается ли EC этого ноутбука модулем msi-ec (dmesg | grep -i msi)." >&2
  exit 1
fi

apply_now() {
  if [ -n "$START_FILE" ]; then
    echo "$START" > "$START_FILE" 2>/dev/null || true
  fi
  echo "$LIMIT" > "$END_FILE"
}

apply_now
ACTUAL=$(cat "$END_FILE")
echo "Порог заряда установлен: ${ACTUAL}% ($END_FILE)"

# Создаём systemd-сервис, чтобы лимит восстанавливался при каждой загрузке и после выхода из сна
cat > /etc/systemd/system/retro-battery-limit.service <<EOF
[Unit]
Description=Set laptop battery charge limit to ${LIMIT}%
After=multi-user.target suspend.target hibernate.target hybrid-sleep.target suspend-then-hibernate.target

[Service]
Type=oneshot
ExecStart=/bin/sh -c 'modprobe msi-ec 2>/dev/null || true; for b in /sys/class/power_supply/BAT*; do [ -e "\$b/charge_control_start_threshold" ] && echo ${START} > "\$b/charge_control_start_threshold" 2>/dev/null || true; [ -e "\$b/charge_control_end_threshold" ] && echo ${LIMIT} > "\$b/charge_control_end_threshold"; done'

[Install]
WantedBy=multi-user.target suspend.target hibernate.target hybrid-sleep.target suspend-then-hibernate.target
EOF

systemctl daemon-reload
systemctl enable retro-battery-limit.service
echo "Автоприменение при загрузке и после сна включено (retro-battery-limit.service)."
