HNCS for the Hasselblad X2D II: one-double-click installer
===========================================================

This folder holds the HNCS profile for Lightroom Classic and the optional
Lightroom module. The installer copies them for you. It needs no
administrator password and no internet connection.

Mac
  1. Double-click install-mac.command.
  2. The first time, macOS may refuse because the script is not signed.
     Then right-click the file, choose Open, and click Open again.
  3. Quit Lightroom Classic completely and open it again.

Windows
  1. Double-click install-windows.bat.
  2. If Windows SmartScreen blocks it, click "More info", then "Run anyway".
  3. Quit Lightroom Classic completely and open it again.

What it installs
  - HNCS-Hasselblad-X2D-II.dcp and HNCS-Hasselblad-X2D-100C.dcp, in the
    Camera Raw profiles folder of your user account.
  - Mac only: the folder reglages-x2d.lrplugin (the optional Lightroom
    module), in the Lightroom Modules folder of your user account. Lightroom
    loads the modules of that folder by itself at startup. An older copy of
    the module is moved to the Trash. The module is macOS only for now, so
    the Windows installer copies the two profiles only.

Where
  Mac:     ~/Library/Application Support/Adobe/CameraRaw/CameraProfiles/
           ~/Library/Application Support/Adobe/Lightroom/Modules/
  Windows: %APPDATA%\Adobe\CameraRaw\CameraProfiles\

If you had already added the module with File > Plug-in Manager > Add from
another folder, remove it there, otherwise it appears twice.

The module needs exiftool and runs on macOS only. The profile is all you
need if you do not want the module: you can ignore it.

Manual install, details, and measurements:
https://github.com/ThomasHMD/hncs-lightroom-profile
