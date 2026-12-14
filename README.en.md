[Português](README.md) | **English**

# BYINTEK U4 1080p: how to debloat the projector, enable ADB/root and replace the launcher

A practical guide, tested on a **BYINTEK Love U4 1080p** sold in Brazil, to
**remove the Zeasn ads**, disable useless factory apps (debloat), set the
system language to **Portuguese (pt-BR)** and replace the stock launcher with
a clean, lightweight one, **without losing autofocus, keystone correction,
HDMI or AirPlay**.

Keywords: BYINTEK U4, BYINTEK Love U4, BYINTEK projector, RG_HS352,
Hi3751V350, Android 9, projector debloat, remove Zeasn ads, CleanYourTV
launcher, ADB cheap Chinese projector, temporary userdebug root, budget
projector Brazil.

## Summary: how this works

The BYINTEK U4 runs Android 9, the same system used in phones and TV boxes,
with 1 GB of RAM. From the factory it comes with the Zeasn home screen serving
ads, a pile of apps nobody uses, and the system in English. Because it is
Android, you can connect to it over ADB, Android's official command tool, and
the firmware even unlocks temporary root, so everything can be cleaned up
without opening the unit and without flashing anything permanent.

The process is: full backup first, disable the useless apps and the ad
service without uninstalling anything, install a clean, lightweight launcher
in place of the stock one, and set the system language, keyboard, and clock
correctly. Autofocus, keystone correction, HDMI, USB, and AirPlay keep
working, because the apps responsible for them are not touched. If anything
does not please you, everything goes back to stock in minutes, because nothing
was deleted.

> ## ⚠️ NO WARRANTY WHATSOEVER — DO IT AT YOUR OWN RISK
>
> This guide documents what worked **on one specific unit**, with one
> specific firmware. **There is no guarantee it will work on yours**, that it
> won't break anything, or support of any kind. Budget projectors change
> boards and firmware without notice. If something goes wrong, that's on you.
>
> **Back up before making any change** (section 3) and never uninstall
> system packages: here everything is only **disabled**
> (`pm disable-user`), which is reversible.
>
> In the author's words: *"I did this on my own projector and it worked for
> me, but every unit is different. If you decide to do it on yours, it's at
> your own risk, with no warranty and no support. Think it through first,
> back everything up, and good luck."*

> 🤖 **Going to ask an AI to do this for you?** Point it to
> [AGENTS.en.md](AGENTS.en.md): it's a runbook made for any assistant with
> access to your local network to execute directly on your projector, with
> the safety rules and the right order of steps.

## The tested unit

| Item | Value |
| --- | --- |
| Model | BYINTEK Love U4 **1080p** (there is a 720p version, untested) |
| Board / platform | Skyworth **RG_HS352**, HiSilicon **Hi3751V350** |
| Android | 9 (SDK 28), `armeabi-v7a`, 1 GB of RAM |
| Firmware | **1.01.08**, `userdebug` build (`ro.debuggable=1`, SELinux permissive) |
| Stock launcher | Zeasn (`com.zeasn.whale.saas`), with an ad service |

Check yours before going any further: the firmware needs to be `userdebug`
for the temporary root to work. On a regular `user` firmware, parts of this
guide don't apply.

## 1. Enable the hidden ADB

Android Developer options are blocked on this firmware (the screen closes
when opened). ADB is hidden inside the BYINTEK Settings app:

1. Open the **BYINTEK Settings** app (the full-screen category list:
   Network Settings, Projector Settings, Image and Sound...). It is **not**
   the launcher's SETTINGS tab with the USB/CORRECTION/OPTIONS/HDMI tiles —
   the sequence does nothing there. Go in through the **SETTINGS** tile
   (gear icon).
2. On the remote, press: **Menu, Menu** (very slowly, one at a time — fast
   doesn't register), then **Up, Up, Down, Down, Left, Left, Right, Right**.
   - On the remote, Menu is the **≡** key, to the right of Home. A short
     press seems to do nothing; holding it opens a quick menu (that's not it).
3. A toast *"Developer BackDoor key match! Toggle ON"* appears, along with a
   **Developer** item at the end of the settings list.
4. Open **Developer** and turn **ADB** on. It listens on the Wi-Fi network,
   port **5555**, and stays on after reboot. Turn it off in the same place.

> ⚠️ There are **other key sequences** in that app that open
> calibration/factory menus (keystone, focus, panel). **Don't test them.**
> Only the sequence above was used.

Connect from a computer on the same network:

```bash
adb connect $PROJECTOR_IP:5555
adb shell getprop ro.build.display.id
```

### Temporary root

Since the firmware is `userdebug`, ADB already comes in as root, with no
flashing and nothing to unlock:

```bash
adb shell id   # uid=0(root)
```

Root lasts until reboot. Nothing is written to the boot partition.

> 🔒 **Security:** with ADB on, any device on your Wi-Fi network can try to
> connect to the projector. If you won't use remote access afterwards, turn
> ADB off in the same Developer menu when you're done.

## 2. What NOT to touch

These packages are the projector itself. Don't disable them, don't uninstall
them:

- `com.sdt.app.skysettings` — BYINTEK Settings (keystone correction,
  autofocus correction, HDMI input selector, the Developer menu itself).
- `com.sdt.projectionservice` — projection service (keystone/focus).
- `com.hisilicon.*` and `com.skyworthdigital.*` in general — platform and
  media. (Tested exceptions in the section 4 list: Miracast, the gallery
  and, optionally, the Media Center.)
- `com.android.toofifi` (tranScreen) — **AirPlay**/Chromecast/DLNA. It's
  what lets you mirror an iPhone; keep it.
- Factory test/calibration apps — they're the panel's safety net.

The **CORRECTION, OPTIONS, HDMI and OTA** tiles on the stock screen are not
apps: they're screens inside `skysettings`. Correction lives in Projector
Settings > Display Correction; HDMI is `QuickSourceActivity`; OTA has no app
of its own (firmware updates are done via USB stick, section 3).

## 3. Back up before anything

### Light backup (seconds)

```bash
./scripts/backup-light.sh $PROJECTOR_IP ./backup
```

Saves `getprop`, the package list, disabled packages, settings and the
default launcher. Enough to undo the debloat.

### Heavy partition backup (recommended)

With root, you can copy the important partitions (`boot`, `recovery`,
`dtbo`, `panelparam`, `tconparam`, `demura`, `deviceinfo`, `private`,
`securestore`, `trustedcore`, `misc`, `versioninfo`, `atv`, `vendor`,
`system`). On the tested unit that was ~2.6 GB total; `system` alone is
2,176,843,776 bytes and **stalls if copied in a single stream** — copy it in
256 MiB chunks. Cache and userdata are intentionally left out.

```bash
./scripts/backup-partitions.sh $PROJECTOR_IP /path/with/space
```

### Official safety net

BYINTEK publishes the U4 1080p recovery firmware on the product page:
`usb_update_RG_PAI_RG_HS352_D1E8_SW_B10.bin` (~1.7 GB). Copy it **without
renaming** to the root of a FAT32 USB stick, hold the power button while
plugging in power until a progress bar appears, and **don't interrupt it**.
Always download from the official page for your exact model — firmware for
another version can kill the unit.

## 4. Debloat: 21 packages disabled

Method: **only `pm disable-user --user 0`, never uninstall**. Disabled, the
package disappears and doesn't run, but stays on the unit and comes back
with `pm enable`. Important detail: the manufacturer's boot script
(`/system/bin/sk_install_yingke_apps.sh`) **reinstalls** YouTube, Netflix,
Chrome and RuStore if the package is *missing* — disabling instead of
uninstalling keeps them from coming back on their own.

```bash
./scripts/debloat.sh $PROJECTOR_IP
```

Packages disabled on the tested unit:

| Package | What it is |
| --- | --- |
| `com.zeasn.deviceportal.asdprovider.skyworth_hisi352` | **Zeasn ad/portal service** (the main target) |
| `zeasn.open.technical.tv.store` | Zeasn store |
| `cn.wps.moffice_i18n_TV` | WPS Office TV |
| `ru.vk.store.tv` | VK store (Russian) |
| `com.google.android.partnersetup` | Google partner setup |
| `com.google.android.carriersetup` | Carrier setup (there's no SIM) |
| `com.android.simappdialog` | SIM dialog |
| `com.google.android.syncadapters.contacts` | Contacts sync |
| `com.google.android.apps.pixelmigrate` | Pixel migration |
| `com.android.wallpaperbackup` | Wallpaper backup |
| `com.android.sharedstoragebackup` | Storage backup |
| `com.toofifi.lineserver` | tranScreen helper server |
| `com.mphotool.usbcastserver` | USB cast |
| `com.google.android.feedback` | Google feedback |
| `com.android.bips` | Print service |
| `com.hisilicon.miracast` | Miracast (if you use Android you may want to keep it; iPhone uses AirPlay) |
| `com.apkmirror.helper.prod` | APKMirror Helper (with ADB, you install APKs from the computer) |
| `com.alphainventor.filemanager` | Factory file manager |
| `com.hisilicon.higallery` | HiSilicon gallery |
| `com.skyworthdigital.skymediacenter` | Media Center — **re-enable it if you want the USB tile** (it was re-enabled on the tested unit) |
| `com.sdt.setupwizard` | Initial setup wizard |

### Hide the ad service (root)

The Zeasn service is persistent: it starts at boot even when disabled and
has permission to install apps silently. With root, hide it too:

```bash
adb shell pm hide com.zeasn.deviceportal.asdprovider.skyworth_hisi352
# undo (root): adb shell pm unhide com.zeasn.deviceportal.asdprovider.skyworth_hisi352
```

### Language, keyboard and clock

```bash
# System in pt-BR (may need a reboot to fully apply; adjust to your locale)
adb shell setprop persist.sys.locale pt-BR
adb shell settings put system system_locales pt-BR

# Time zone (the tested unit was on GMT)
adb shell setprop persist.sys.timezone America/Sao_Paulo

# Keyboard: LeanKeyboard (lightweight, open source, made for remotes)
# as default, removing the factory Chinese Sogou keyboard from the enabled list
adb shell ime enable org.liskovsoft.androidtv.rukeyboard/com.liskovsoft.leankeyboard.ime.LeanbackImeService
adb shell ime set org.liskovsoft.androidtv.rukeyboard/com.liskovsoft.leankeyboard.ime.LeanbackImeService
adb shell ime disable com.sohu.inputmethod.sogouoem/.SogouIME
```

LeanKeyboard is on the Play Store (`org.liskovsoft.androidtv.rukeyboard`).

## 5. Clean launcher (no ads, no Apple TV look)

The Zeasn launcher is the face of the ads. Replace it **before** disabling
it: install the new one, set it as HOME, confirm it opens, and only then
disable the old one — otherwise the projector may end up on a black screen.

### Option used: CleanYourTV

[CleanYourTV](https://github.com/Gathin23/cleanyourtv) is a lightweight,
open-source launcher with an example config made for this model
(`examples/byintek-u4`). There's no official ready-made APK: build it
yourself (JDK 17 + Android SDK):

```bash
git clone https://github.com/Gathin23/cleanyourtv
cd cleanyourtv/launcher
./gradlew assembleRelease
adb connect $PROJECTOR_IP:5555
adb install -r app/build/outputs/apk/release/app-release.apk
adb shell cmd package set-home-activity com.gathin.tvhome/.MainActivity
```

Config adapted from the example (file at
[`config/config.json`](config/config.json)), pushed to
`/sdcard/Android/data/com.gathin.tvhome/files/config.json`:

- Example dock: YouTube, Netflix, Globoplay, Chrome. Swap in the apps you use.
- Row below: Play Store, BYINTEK Settings, Media Center (USB),
  tranScreen (AirPlay).
- Top bar **Inputs** opens `QuickSourceActivity` (BYINTEK HDMI/Media
  selector) via `source_panel_service`.
- `locale: pt-BR`, 5 columns, `hidden_apps` to hide unwanted tiles from the
  automatic library (e.g. another launcher, the keyboard app).

Adjust the dock packages to the apps you actually use — a package that
doesn't exist simply doesn't become a tile.

### Ready-made alternative: FLauncher

If you don't want to build anything,
[FLauncher](https://gitlab.com/flauncher/flauncher) (the
`osrosal/flauncher` fork, `armeabi-v7a` variant) has a ready APK, is
lightweight and ad-free. The look is an Apple TV-style icon grid — a matter
of taste. Its shortcuts are per app, so Correction/HDMI/Options/OTA don't
become separate tiles; they stay inside Settings.

### Disable the Zeasn launcher (only after the new HOME is confirmed)

```bash
adb shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME
adb shell pm disable-user --user 0 com.zeasn.whale.saas
```

## 6. Revert everything

```bash
./scripts/revert.sh $PROJECTOR_IP
```

That re-enables the 21 packages, unhides the Zeasn service (`pm unhide`,
root) and sets HOME back to the stock launcher. Manually, the essentials:

```bash
adb shell pm enable com.zeasn.whale.saas
adb shell cmd package set-home-activity com.zeasn.whale.saas/com.zeasn.whale.open.launcher.technical.ui.WelComeActivity
```

## Result on the tested unit

- No Zeasn ads, no Russian store, no WPS, no Chinese keyboard.
- System in pt-BR, correct clock, lightweight launcher in Portuguese with
  shortcuts for Settings, USB, AirPlay and Inputs/HDMI.
- Autofocus and keystone correction still in BYINTEK Settings;
  AirPlay (tranScreen) kept for iPhone mirroring; Miracast removed.
- No package uninstalled: everything reversible in minutes.
- "Spyware" check: no outbound VPN/Tailscale, no miner, no device admin;
  outbound connections only from apps in use and Google services. The most
  suspicious factory item was the Zeasn service itself, now disabled and
  hidden.

## Credits

- Based on the work of [Gathin23/cleanyourtv](https://github.com/Gathin23/cleanyourtv)
  (launcher and `byintek-u4` example); none of their code is redistributed
  here, only instructions and a link.
- Process carried out with AI assistance (Muse, Muse Spark, by Meta),
  directed and tested by the unit's owner.

## License

MIT for the contents of this repository (texts, scripts and example config).
See [LICENSE](LICENSE). **No warranty**, as the license and the notice at the
top say: use at your own risk.

## Want an AI to do this for you?

Check out Muse, a personal AI agent. Redeem my code in Settings within 48
hours of joining and we'll both get 1 billion Muse tokens.

Code: `3YEBZC`
https://muse.ai/join

Then just point your Muse to this repository's [AGENTS.en.md](AGENTS.en.md)
and let it work on your local network.
