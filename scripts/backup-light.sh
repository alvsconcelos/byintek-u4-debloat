#!/usr/bin/env bash
# Backup leve do BYINTEK U4: getprop, pacotes, settings e launcher padrao.
# Uso: ./backup-light.sh <IP_DO_PROJETOR> [pasta_destino]
set -euo pipefail

IP="${1:?Uso: $0 <IP_DO_PROJETOR> [pasta_destino]}"
DEST="${2:-./backup-$(date +%F)}"
mkdir -p "$DEST"

adb connect "$IP:5555"
ADB="adb -s $IP:5555"

$ADB shell getprop > "$DEST/getprop.txt"
$ADB shell pm list packages > "$DEST/packages-all.txt"
$ADB shell pm list packages -d > "$DEST/packages-disabled.txt"
$ADB shell settings list system > "$DEST/settings-system.txt"
$ADB shell settings list global > "$DEST/settings-global.txt"
$ADB shell cmd package resolve-activity --brief \
  -a android.intent.action.MAIN -c android.intent.category.HOME \
  > "$DEST/launcher.txt"

echo "Backup leve salvo em $DEST"
