@echo off
setlocal EnableExtensions
rem HNCS installer for Windows. Double-click it. No administrator rights, no internet.
rem Copies the two HNCS profiles (.dcp) into your user account.
rem The Lightroom module is macOS only for now, so it is not installed here.
rem For tests only: HNCS_APPDATA=C:\some\folder replaces %APPDATA%.

set "HERE=%~dp0"
set "BASE=%APPDATA%"
if defined HNCS_APPDATA set "BASE=%HNCS_APPDATA%"

set "PROFILES_DIR=%BASE%\Adobe\CameraRaw\CameraProfiles"
set "DCP1=HNCS-Hasselblad-X2D-II.dcp"
set "DCP2=HNCS-Hasselblad-X2D-100C.dcp"

echo HNCS installer
echo ==============
echo.

rem 1. Check that every file is here before touching anything.
if not exist "%HERE%%DCP1%" goto missing1
if not exist "%HERE%%DCP2%" goto missing2
if not defined BASE goto nobase

rem 2. Profiles.
if not exist "%PROFILES_DIR%" mkdir "%PROFILES_DIR%"
if not exist "%PROFILES_DIR%" goto nodir
copy /Y "%HERE%%DCP1%" "%PROFILES_DIR%\%DCP1%" >nul
if errorlevel 1 goto copyfail
echo Profile installed:  %DCP1%
copy /Y "%HERE%%DCP2%" "%PROFILES_DIR%\%DCP2%" >nul
if errorlevel 1 goto copyfail
echo Profile installed:  %DCP2%

echo.
echo Done. Installed in:
echo   %PROFILES_DIR%
echo.
echo Now quit Lightroom Classic completely and open it again.
echo The Lightroom module is macOS only for now: it was not installed.
goto end

:missing1
set "MISSING=%DCP1%"
goto missing
:missing2
set "MISSING=%DCP2%"
:missing
echo ERROR: %MISSING% is missing next to this installer.
echo Unzip the whole HNCS-Installer.zip again and run the installer from the unzipped folder.
echo The installation was stopped. Nothing was changed.
goto fail

:nobase
echo ERROR: the APPDATA folder of your account is not defined.
goto fail

:nodir
echo ERROR: cannot create the destination folder.
goto fail

:copyfail
echo ERROR: a file could not be copied. Close Lightroom Classic and try again.
goto fail

:fail
if not defined HNCS_NOPAUSE pause
endlocal
exit /b 1

:end
if not defined HNCS_NOPAUSE pause
endlocal
exit /b 0
