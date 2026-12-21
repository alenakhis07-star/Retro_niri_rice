#!/usr/bin/env bash
# Ограничение заряда батареи ноутбука до 40% (или заданного порога).
# Поддерживает:
#   1) Стандартный интерфейс ядра /sys/class/power_supply/BAT*/charge_control_end_threshold (msi-ec и др.)
#   2) Новые ноутбуки MSI (например Cyborg 15 MS-15Q3), которых ещё нет в whitelist msi-ec — через ec_sys (регистр 0xD7 / 0xEF).
# Использование:
#   sudo bash scripts/battery-limit.sh       — ограничить заряд до 40% + автоприменение при загрузке и после сна
#   sudo bash scripts/battery-limit.sh 60    — задать другой порог (20..100)
#   sudo bash scripts/battery-limit.sh --off — снять ограничение (вернуть 100% и удалить сервис)
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  exec sudo bash "$0" "$@"
fi

# Проверка стандартного sysfs-интерфейса
find_sysfs_threshold() {
  for bat in /sys/class/power_supply/BAT*; do
    if [ -e "$bat/charge_control_end_threshold" ]; then
      printf '%s\n' "$bat"
      return 0
    fi
  done
  return 1
}

# Запись порога напрямую в MSI Embedded Controller через ec_sys (безопасно: автоопределение регистра 0xD7/0xEF)
apply_msi_ec_sys() {
  local limit="$1"
  modprobe ec_sys write_support=1 2>/dev/null || true
  if [ ! -e /sys/kernel/debug/ec/ec0/io ]; then
    mount -t debugfs none /sys/kernel/debug 2>/dev/null || true
  fi
  if [ ! -w /sys/kernel/debug/ec/ec0/io ]; then
    echo "Не удалось открыть /sys/kernel/debug/ec/ec0/io для записи." >&2
    echo "Попробуй выгрузить и загрузить модуль: rmmod ec_sys; modprobe ec_sys write_support=1" >&2
    return 1
  fi

  python3 - "$limit" <<'PY'
import sys
limit = int(sys.argv[1])
if not (20 <= limit <= 100):
    raise SystemExit("Порог должен быть от 20 до 100%")
target_byte = 0x80 + limit
path = "/sys/kernel/debug/ec/ec0/io"

with open(path, "r+b", buffering=0) as f:
    # Проверяем сначала 0xD7 (современные MSI 11th-14th Gen / Core Ultra / Cyborg 15), затем 0xEF (старые MSI)
    chosen = None
    for reg in (0xD7, 0xEF):
        f.seek(reg)
        val = f.read(1)[0]
        if 0x80 <= val <= 0xE4:
            chosen = (reg, val)
            break
    if chosen is None:
        raise SystemExit("Не найден валидный регистр заряда MSI (0xD7/0xEF вне диапазона 0x80..0xE4).")
    reg, old_val = chosen
    f.seek(reg)
    f.write(bytes([target_byte]))
    f.seek(reg)
    new_val = f.read(1)[0]
    print(f"MSI EC регистр 0x{reg:02X}: {old_val - 0x80}% (0x{old_val:02X}) -> {new_val - 0x80}% (0x{new_val:02X})")
PY
}

if [ "${1:-}" = "--off" ]; then
  systemctl disable --now retro-battery-limit.service 2>/dev/null || true
  rm -f /etc/systemd/system/retro-battery-limit.service
  systemctl daemon-reload
  if bat=$(find_sysfs_threshold); then
    echo 100 > "$bat/charge_control_end_threshold"
  else
    apply_msi_ec_sys 100 || true
  fi
  echo "Ограничение заряда снято (100%)."
  exit 0
fi

if [ "${1:-}" = "--apply-only" ]; then
  LIMIT="${2:-40}"
  if [ -e /sys/module/ec_sys/parameters/write_support ] && [ "$(cat /sys/module/ec_sys/parameters/write_support)" != "Y" ]; then
    rmmod ec_sys 2>/dev/null || true
  fi
  apply_msi_ec_sys "$LIMIT"
  exit 0
fi

LIMIT="${1:-40}"
START=$(( LIMIT > 10 ? LIMIT - 5 : 0 ))

# 1. Пробуем стандартный msi-ec / charge_control_end_threshold
if modinfo msi-ec >/dev/null 2>&1; then
  modprobe msi-ec 2>/dev/null || true
fi

if bat=$(find_sysfs_threshold); then
  [ -e "$bat/charge_control_start_threshold" ] && echo "$START" > "$bat/charge_control_start_threshold" 2>/dev/null || true
  echo "$LIMIT" > "$bat/charge_control_end_threshold"
  printf 'msi-ec\n' > /etc/modules-load.d/msi-ec.conf
  echo "Порог заряда установлен через sysfs: $(cat "$bat/charge_control_end_threshold")% ($bat)"
  EXEC_CMD="/bin/sh -c 'modprobe msi-ec 2>/dev/null || true; for b in /sys/class/power_supply/BAT*; do [ -e \"\$b/charge_control_start_threshold\" ] && echo ${START} > \"\$b/charge_control_start_threshold\" 2>/dev/null || true; [ -e \"\$b/charge_control_end_threshold\" ] && echo ${LIMIT} > \"\$b/charge_control_end_threshold\"; done'"
else
  # 2. Fallback для новых MSI (например MS-15Q3) через встроенный модуль ec_sys
  printf 'options ec_sys write_support=1\n' > /etc/modprobe.d/ec_sys.conf
  printf 'ec_sys\n' > /etc/modules-load.d/ec_sys.conf
  # Если ec_sys был загружен без write_support=1, перезагрузим с write_support=1
  if [ -e /sys/module/ec_sys/parameters/write_support ] && [ "$(cat /sys/module/ec_sys/parameters/write_support)" != "Y" ]; then
    rmmod ec_sys 2>/dev/null || true
  fi
  apply_msi_ec_sys "$LIMIT"
  install -Dm755 "$0" /usr/local/sbin/retro-battery-limit
  EXEC_CMD="/usr/local/sbin/retro-battery-limit --apply-only ${LIMIT}"
fi

cat > /etc/systemd/system/retro-battery-limit.service <<EOF
[Unit]
Description=Set laptop battery charge limit to ${LIMIT}%
After=multi-user.target suspend.target hibernate.target hybrid-sleep.target suspend-then-hibernate.target

[Service]
Type=oneshot
ExecStart=${EXEC_CMD}

[Install]
WantedBy=multi-user.target suspend.target hibernate.target hybrid-sleep.target suspend-then-hibernate.target
EOF

systemctl daemon-reload
systemctl enable retro-battery-limit.service
echo "Автоприменение лимита ${LIMIT}% при загрузке и после сна включено (retro-battery-limit.service)."
