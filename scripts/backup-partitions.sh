#!/usr/bin/env bash
# Backup pesado das particoes do BYINTEK U4 (precisa root via ADB userdebug).
# Uso: ./backup-partitions.sh <IP_DO_PROJETOR> <pasta_destino_com_espaco>
# No aparelho testado: ~2,6 GB no total. Cache e userdata ficam de fora.
# A particao system (~2,1 GB) trava num stream unico: vai em pedacos de 256 MiB.
set -euo pipefail

IP="${1:?Uso: $0 <IP_DO_PROJETOR> <pasta_destino>}"
DEST="${2:?Uso: $0 <IP_DO_PROJETOR> <pasta_destino>}"
mkdir -p "$DEST"

adb connect "$IP:5555"
ADB="adb -s $IP:5555"

# Confere root antes de comecar
$ADB shell id | grep -q 'uid=0' || { echo "Sem root no ADB; abortando."; exit 1; }

PARTITIONS="boot recovery dtbo panelparam tconparam demura deviceinfo \
private securestore trustedcore misc versioninfo atv vendor"

for part in $PARTITIONS; do
  echo "== $part"
  $ADB exec-out "dd if=/dev/block/by-name/$part bs=1M 2>/dev/null" > "$DEST/$part.img"
done

# system em pedacos de 256 MiB
echo "== system (pedacos de 256 MiB)"
CHUNK=268435456
SIZE=$($ADB shell "blockdev --getsize64 /dev/block/by-name/system" | tr -d '\r')
echo "system: $SIZE bytes"
offset=0
i=0
: > "$DEST/system.img"
while [ "$offset" -lt "$SIZE" ]; do
  printf '  pedaco %d (offset %d)\n' "$i" "$offset"
  $ADB exec-out "dd if=/dev/block/by-name/system bs=1M skip=$((offset / 1048576)) count=256 2>/dev/null" >> "$DEST/system.img"
  offset=$((offset + CHUNK))
  i=$((i + 1))
done

# Confere o tamanho final
GOT=$(stat -c %s "$DEST/system.img" 2>/dev/null || stat -f %z "$DEST/system.img")
if [ "$GOT" -ne "$SIZE" ]; then
  echo "ERRO: system.img tem $GOT bytes, esperado $SIZE" >&2
  exit 1
fi

(cd "$DEST" && sha256sum ./*.img > SHA256SUMS.txt)
echo "Backup pesado salvo em $DEST"
