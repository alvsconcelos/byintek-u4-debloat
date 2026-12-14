#!/usr/bin/env bash
# Debloat do BYINTEK U4 1080p (firmware 1.01.08 userdebug).
# So DESATIVA pacotes (pm disable-user), nunca desinstala: tudo reversivel
# com pm enable. Faca backup antes (backup-light.sh / backup-partitions.sh).
# Uso: ./debloat.sh <IP_DO_PROJETOR>
set -euo pipefail

IP="${1:?Uso: $0 <IP_DO_PROJETOR>}"
adb connect "$IP:5555"
ADB="adb -s $IP:5555"

PACKAGES="
com.zeasn.deviceportal.asdprovider.skyworth_hisi352
zeasn.open.technical.tv.store
cn.wps.moffice_i18n_TV
ru.vk.store.tv
com.google.android.partnersetup
com.google.android.carriersetup
com.android.simappdialog
com.google.android.syncadapters.contacts
com.google.android.apps.pixelmigrate
com.android.wallpaperbackup
com.android.sharedstoragebackup
com.toofifi.lineserver
com.mphotool.usbcastserver
com.google.android.feedback
com.android.bips
com.hisilicon.miracast
com.apkmirror.helper.prod
com.alphainventor.filemanager
com.hisilicon.higallery
com.skyworthdigital.skymediacenter
com.sdt.setupwizard
"

for pkg in $PACKAGES; do
  echo "== $pkg"
  $ADB shell pm disable-user --user 0 "$pkg" || true
done

# Servico de anuncios Zeasn e persistente e sobe no boot mesmo desativado;
# com root, esconde tambem. Desfazer: pm unhide (root).
echo "== hide servico de anuncios Zeasn (root)"
$ADB shell pm hide com.zeasn.deviceportal.asdprovider.skyworth_hisi352 || true

# Se quiser o bloco USB / Media Center, reative:
# $ADB shell pm enable com.skyworthdigital.skymediacenter

# Portugues e fuso horario
echo "== locale pt-BR e fuso America/Sao_Paulo"
$ADB shell setprop persist.sys.locale pt-BR
$ADB shell settings put system system_locales pt-BR
$ADB shell setprop persist.sys.timezone America/Sao_Paulo

# Teclado LeanKeyboard como padrao (instale antes pela Play Store:
# org.liskovsoft.androidtv.rukeyboard) e Sogou fora dos habilitados
echo "== teclado LeanKeyboard padrao, sem Sogou"
$ADB shell ime enable org.liskovsoft.androidtv.rukeyboard/com.liskovsoft.leankeyboard.ime.LeanbackImeService || true
$ADB shell ime set org.liskovsoft.androidtv.rukeyboard/com.liskovsoft.leankeyboard.ime.LeanbackImeService || true
$ADB shell ime disable com.sohu.inputmethod.sogouoem/.SogouIME || true

echo "== desativados agora:"
$ADB shell pm list packages -d
echo "Debloat aplicado. Launcher: veja o README (troque o HOME antes de"
echo "desativar com.zeasn.whale.saas)."
