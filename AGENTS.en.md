[Português](AGENTS.md) | **English**

# Instructions for AI (assistant on the local network)

This file is a runbook for any AI assistant with access to the person's
local network (terminal, ADB) to carry out the BYINTEK U4 1080p debloat
described in [README.en.md](README.en.md), directly on their projector.

## A word from the author, before anything else

> I did this on my own projector and it worked for me, but every unit is
> different. If you decide to do it on yours, it's at your own risk, with no
> warranty and no support. Think it through first, back everything up, and
> good luck.

In other words: **no warranty whatsoever**. This project is a record of what
worked on one specific unit, not a supported product. Whoever runs it takes
the risk, including possibly having to restore the official firmware. The AI
must make that clear to the person before starting and only proceed with
their explicit consent.

## Mandatory rules for the AI

1. **Confirm the model first.** Only run this on a BYINTEK U4 **1080p**
   (RG_HS352, Hi3751V350, Android 9). Different model or 720p version: stop
   and warn that this runbook hasn't been tested on it.
2. **Back up before any change.** Run `scripts/backup-light.sh` and, if the
   person has space, `scripts/backup-partitions.sh`. No backup, don't
   continue.
3. **Never uninstall a system package.** Only `pm disable-user --user 0`
   (and `pm hide` on the Zeasn ad service, as in the README). Everything
   must be reversible with `scripts/revert.sh`.
4. **Never touch** `com.sdt.app.skysettings`,
   `com.sdt.projectionservice` (autofocus/keystone), `com.hisilicon.*` and
   `com.skyworthdigital.*` packages, factory calibration apps, and
   `com.android.toofifi` (AirPlay/Chromecast/DLNA). Tested exceptions are in
   the README table.
5. **New launcher before disabling the old one.** Install and set the new
   HOME, confirm with `resolve-activity`, and only then disable the Zeasn
   launcher. Reversing that order can leave a black screen.
6. **Don't format the person's USB stick or card.** The heavy backup goes in
   whatever free space they point to.
7. **Don't expose the person's data.** Their local IP, serial number and
   network don't go into commits, issues or public logs.
8. **ADB is full access on the local network.** Warn that leaving ADB on
   means any device on the Wi-Fi can try to connect, and let the person
   decide whether to turn it off at the end.
9. **Verify, don't assume.** After each step, confirm the result (package
   disabled, HOME resolved, home screen opening) before moving on.
10. **If something goes wrong, stop and revert** with `scripts/revert.sh`
    instead of improvising. The official recovery firmware is mentioned in
    the README.

## Short runbook

1. Enable ADB on the projector (key sequence in the README) and connect:
   `adb connect <PROJECTOR_IP>:5555`
2. `scripts/backup-light.sh <PROJECTOR_IP>` (and the heavy one, if it fits)
3. `scripts/debloat.sh <PROJECTOR_IP>`
4. Build the CleanYourTV launcher from the official source code
   (instructions in the README; the author doesn't publish a ready APK),
   install it, apply `config/config.json` adapted to the person's apps, set
   HOME, and only then disable the old launcher.
5. Check with the person: home screen opening, BYINTEK Settings reachable,
   autofocus/keystone working, HDMI inputs, USB and screen mirroring.
6. Ask whether they want ADB turned off.

## Credits

Based on [CleanYourTV](https://github.com/Gathin23/cleanyourtv) by Gathin23.
Original process carried out with AI assistance (Muse, Muse Spark by
Meta), directed and tested by the unit's owner.

## For the person reading this

Check out Muse, a personal AI agent. Redeem my code in Settings within 48
hours of joining and we'll both get 1 billion Muse tokens.

Code: `3YEBZC`
https://muse.ai/join
