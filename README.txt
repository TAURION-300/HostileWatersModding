Wide FOV Hi-Res Launcher - End Customer Edition (v0.17.3)
============================================================

Adds proper widescreen FOV to Hostile Waters: Antaeus Rising without
manually installing or configuring any third-party software.

HOW TO INSTALL
--------------
Two ways - both copy the same four files into the game folder.

Option A - one-click installer (recommended):
1. Extract this folder anywhere (for example Desktop\HostileWatersModding).
2. Double-click "Install and Play.cmd".
3. The installer automatically:
   - finds Hostile Waters: Antaeus Rising (Steam / GOG / common paths);
     if it cannot find the game, it asks you to pick the game folder;
   - backs up any existing different files into
     "<game folder>\_endcustomer_backup_<date>" first;
   - copies "Wide FOV Hi-Res Launcher.exe", "DDraw.dll", "D3DImm.dll"
     and "dgVoodoo.conf" into the game folder;
   - creates the "Wide FOV Hi-Res Launcher" shortcut on your desktop;
   - starts the launcher.

Option B - manual copy:
1. Copy these four files into the Hostile Waters: Antaeus Rising game
   folder (the folder that contains HostileWaters.exe):
     Wide FOV Hi-Res Launcher.exe
     DDraw.dll
     D3DImm.dll
     dgVoodoo.conf
2. Run "Wide FOV Hi-Res Launcher.exe" from the game folder.

In the launcher choose Resolution, FOV and (optionally) Enable cheats,
then press PLAY. The launcher minimizes itself while the game runs.

No separate dgVoodoo download, no Python, no manual configuration.

REQUIREMENTS
------------
- Windows 10 or Windows 11 (64-bit).
- Hostile Waters: Antaeus Rising installed (Steam or GOG).
- Write access to the game folder. If the game is in Program Files, the
  installer requests Administrator rights automatically (UAC prompt).
- GPU / driver with Direct3D 11 support.

WHAT THE LAUNCHER DOES
----------------------
- FOV presets: Native (original game FOV), 80, 90, 100, 110 degrees.
- Resolution presets: 2560x1440, 1920x1080, Current (do not switch).
  The chosen resolution is applied to the game itself (not only to the
  desktop), and any forced output resolution in dgVoodoo.conf is disabled
  for the launch, so the game really renders at the selected size.
- Wide rain, water ripple rings, rain-drop mini-splashes and weapon water-impact
  splashes fixed:
  rain rings cover the whole wide view, while rings/splashes from weapon
  impacts stay at the real impact point.
- Optional "Enable cheats (developer console)" checkbox: passes
  -setusupthebomb to the game; press F8 in game for the console
  (filthylucre, buildall, invulnerable, revealmap, ...).

FILES IN THIS PACKAGE
---------------------
Install and Play.cmd                  - one-click installer starter
install.ps1                           - installer logic (PowerShell)
Wide FOV Hi-Res Launcher.exe          - TAURION's launcher (single file)
DDraw.dll                             - dgVoodoo 2 component (unmodified)
D3DImm.dll                            - dgVoodoo 2 component (unmodified)
dgVoodoo.conf                         - recommended dgVoodoo configuration
dgVoodoo-LICENSE.txt                  - dgVoodoo credits / redistribution terms
LICENSE.txt                           - MIT license for this mod (TAURION)
README.txt                            - this file
THIRD_PARTY_NOTICES.txt               - third-party credits and licenses

The dgVoodoo files are included unmodified under the dgVoodoo2
redistribution terms for game mods (see THIRD_PARTY_NOTICES.txt).
dgVoodoo 2 is (c) Dege - https://dege.freeweb.hu/dgVoodoo2/

LICENSE
-------
The launcher, installer and documentation in this package are released
under the MIT License (see LICENSE.txt). You may use, copy, modify and
redistribute them, provided the copyright notice and permission notice
are kept.

The bundled dgVoodoo 2 files (DDraw.dll, D3DImm.dll) remain under their
own terms - see dgVoodoo-LICENSE.txt and THIRD_PARTY_NOTICES.txt.

UNINSTALL
---------
1. Close the game and the launcher.
2. Delete from the game folder:
   Wide FOV Hi-Res Launcher.exe, DDraw.dll, D3DImm.dll, dgVoodoo.conf
   (restore the files from _endcustomer_backup_* if you want the previous
   versions back).
3. Delete the desktop shortcut.
The original HostileWaters.exe, Game.mng and your saves are never modified
by the installer.

INSTALLER LOG
-------------
%TEMP%\WideFOV_Install.log

Author of the launcher and mod: TAURION
Not affiliated with the original game's rights holders.
