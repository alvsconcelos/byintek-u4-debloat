#!/usr/bin/env bash
# Reverte o debloat do BYINTEK U4: reativa os 21 pacotes, mostra o servico
# Zeasn de novo e volta o HOME para o launcher original.
# Uso: ./revert.sh <IP_DO_PROJETOR>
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
com.zeasn.whale.saas
me.efesser.flauncher
"

for pkg in $PACKAGES; do
  echo "== enable $pkg"
  $ADB shell pm enable "$pkg" || true
done

echo "== unhide servico Zeasn (root)"
$ADB shell pm unhide com.zeasn.deviceportal.asdprovider.skyworth_hisi352 || true

echo "== HOME de volta ao launcher original"
$ADB shell cmd package set-home-activity \
  com.zeasn.whale.saas/com.zeasn.whale.open.launcher.technical.ui.WelComeActivity
$ADB shell am start -a android.intent.action.MAIN -c android.intent.category.HOME

echo "Revertido."
