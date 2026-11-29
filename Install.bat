@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Endfield Vignette Remover - Install

rem =====================================================================
rem  Arknights: Endfield - Dialogue Top Vignette Remover   (installer)
rem  by alienscavenger
rem
rem  What this script does. Everything happens inside your
rem  XXMI Launcher\EFMI folder:
rem   1. Finds the EFMI folder. If XXMI Launcher is missing, it explains
rem      how to get it.
rem   2. If another mod already uses
rem      ShaderFixes\01c7738f6e4fd613-ps_replace.txt, copies that file
rem      to Mods\Remove Vignette\Backup first.
rem   3. Copies the shader to ShaderFixes and the mod to
rem      Mods\Remove Vignette.
rem   4. Deletes this mod's old leftover lines from d3dx_user.ini.
rem  To remove the mod, run Uninstall.bat (in this folder, or in
rem  XXMI Launcher\EFMI\Mods\Remove Vignette).
rem  It does not touch the game folder or your account, and it downloads
rem  nothing. It only opens the XXMI download page in your browser if
rem  you ask it to.
rem
rem  Advanced:  Install.bat /y                   no questions, auto-detect
rem             Install.bat /y "C:\path\EFMI"    no questions, given folder
rem =====================================================================

set "VERSION=1.7"
set "SHADER=01c7738f6e4fd613-ps_replace.txt"
set "MODDIR=Remove Vignette"
set "MARKER=VIGNETTE REMOVAL"
set "XXMI_URL=https://github.com/SpectrumQT/XXMI-Launcher/releases/latest"
set "SRC=%~dp0files"
set "FIND=%SystemRoot%\System32\find.exe"
set "AUTO="
set "ARG_DIR="
set "RECHECK="
if /i "%~1"=="/y" set "AUTO=1"
if /i "%~1"=="/y" set "ARG_DIR=%~2"

if not exist "%SRC%\%SHADER%" goto :not_extracted
if not exist "%SRC%\mod.ini" goto :not_extracted
if not exist "%~dp0Uninstall.bat" goto :not_extracted
if not exist "%~dp0README.txt" goto :not_extracted

if defined AUTO goto :detect

cls
echo.
echo  ==============================================================
echo    Endfield Vignette Remover  v%VERSION%     by alienscavenger
echo  ==============================================================
echo.
echo   Removes the dark band at the TOP of the screen in dialogue
echo   scenes of Arknights: Endfield. The band behind the subtitles
echo   at the bottom stays, so text is still easy to read.
echo.
echo   Unofficial fan mod. Not made or supported by Hypergryph /
echo   Gryphline. The game's terms may not allow client mods.
echo   Use at your own risk.
echo.
echo   Only your XXMI Launcher\EFMI folder is changed. To remove the
echo   mod later, double-click Uninstall.bat.
echo.
choice /c YN /n /m "  Continue? Press Y for yes or N to cancel: "
if errorlevel 2 goto :cancelled

rem ---------------------------------------------------------------------
:detect
set "EFMI="
set "XXMI_ONLY="
if not defined ARG_DIR goto :detect_auto
call :try_input "%ARG_DIR%"
if defined EFMI goto :found
echo  ERROR: "%ARG_DIR%" is not an EFMI folder.
exit /b 2

:detect_auto
rem 1. XXMI Launcher default location (Quick Installation)
call :try_root "%APPDATA%\XXMI Launcher"
call :try_root "%LOCALAPPDATA%\XXMI Launcher"
rem 3. Custom installation: ask Windows where XXMI Launcher was installed
if not defined EFMI echo   Searching for XXMI Launcher...
call :scan_uninstall "HKCU\Software"
call :scan_uninstall "HKLM\Software"
call :scan_uninstall "HKLM\Software\WOW6432Node"
if defined EFMI goto :found
if defined AUTO goto :auto_fail
if defined XXMI_ONLY goto :xxmi_only
goto :no_xxmi

rem ---------------------------------------------------------------------
:no_xxmi
cls
echo.
if defined RECHECK echo   ^>^> Still not found. Make sure you finished every step below. ^<^<
if defined RECHECK echo.
set "RECHECK="
echo   XXMI Launcher was not found on this PC.
echo   It is the free mod loader for Endfield. Setting it up takes
echo   about 2 minutes. Keep this window open and do this:
echo.
echo   1. Press O. The XXMI download page opens in your browser.
echo      Under "Assets", download the file ending in .msi
echo      (XXMI-Launcher-Installer-Online-...) and open it.
echo   2. If Windows says "Windows protected your PC", click
echo      More info, then Run anyway. Choose Quick Installation.
echo   3. In XXMI Launcher, click the Arknights: Endfield tile, then
echo      the EFMI icon at the top-left, then Install.
echo      Wait until it finishes.
echo   4. Come back to this window and press C.
echo.
echo   [O] Open XXMI download page      [C] Check again
echo   [F] I installed XXMI in a custom folder      [Q] Quit
echo.
choice /c OCFQ /n /m "  Your choice: "
if errorlevel 4 goto :cancelled
if errorlevel 3 goto :ask_folder
if errorlevel 2 goto :recheck
start "" "%XXMI_URL%"
goto :no_xxmi

:xxmi_only
cls
echo.
if defined RECHECK echo   ^>^> Still not found. Make sure you clicked Install and it finished. ^<^<
if defined RECHECK echo.
set "RECHECK="
echo   XXMI Launcher is installed, but its Endfield part (EFMI) is not.
echo   Keep this window open and do this:
echo.
echo   1. Open XXMI Launcher (press L).
echo   2. On the game list, click the Arknights: Endfield tile.
echo      An EFMI icon appears at the top-left.
echo   3. Click the EFMI icon, then Install. Wait until it finishes.
echo   4. Come back to this window and press C.
echo.
echo   [L] Open XXMI Launcher      [C] Check again
echo   [F] Choose the EFMI folder myself      [Q] Quit
echo.
choice /c LCFQ /n /m "  Your choice: "
if errorlevel 4 goto :cancelled
if errorlevel 3 goto :ask_folder
if errorlevel 2 goto :recheck
start "" "%XXMI_ONLY%\Resources\Bin\XXMI Launcher.exe"
goto :xxmi_only

:recheck
set "RECHECK=1"
goto :detect

:ask_folder
cls
echo.
echo   Find your EFMI folder. It is inside your XXMI Launcher folder
echo   and contains d3dx.ini, d3d11.dll and a Mods folder.
echo   (Picking the XXMI Launcher folder itself also works.)
echo.
echo   Drag the folder into this window, then press Enter.
echo   Or leave it empty and press Enter to go back.
echo.
set "IN="
set /p "IN=  Folder: "
if not defined IN goto :detect
set "IN=%IN:"=%"
set "EFMI="
call :try_input "%IN%"
if defined EFMI goto :found_confirmed
echo.
echo   That does not look like the EFMI folder. Please try again.
pause
goto :ask_folder

rem ---------------------------------------------------------------------
:found
if defined AUTO goto :install
cls
echo.
echo   Found your EFMI folder:
echo     "%EFMI%"
echo.
choice /c YN /n /m "  Install here? Y = yes, N = pick another folder: "
if errorlevel 2 goto :ask_folder
goto :install

:found_confirmed
echo.
echo   OK: "%EFMI%"

rem ---------------------------------------------------------------------
:install
set "DEST=%EFMI%\Mods\%MODDIR%"
echo.
echo   Installing...
call :disable_duplicates
if not exist "%DEST%" mkdir "%DEST%"
if not exist "%DEST%" goto :fail
if not exist "%EFMI%\ShaderFixes\%SHADER%" goto :copy_files
call :maybe_backup
if errorlevel 1 goto :fail
:copy_files
if not exist "%EFMI%\ShaderFixes" mkdir "%EFMI%\ShaderFixes"
if not exist "%EFMI%\ShaderFixes" goto :fail
copy /y "%SRC%\%SHADER%"   "%EFMI%\ShaderFixes\%SHADER%" >nul
if errorlevel 1 goto :fail
copy /y "%SRC%\mod.ini"    "%DEST%\mod.ini"              >nul
if errorlevel 1 goto :fail
copy /y "%~dp0README.txt"  "%DEST%\README.txt"           >nul
if errorlevel 1 goto :fail
copy /y "%~dp0Uninstall.bat" "%DEST%\Uninstall.bat"      >nul
if errorlevel 1 goto :fail
echo   - Copied the shader to ShaderFixes and the mod to Mods\%MODDIR%
call :clean_user_ini

echo.
echo  ==============================================================
echo    Done!
echo  ==============================================================
echo.
echo   Mods only work when you start the game FROM XXMI LAUNCHER:
echo     1. Open XXMI Launcher
echo     2. Check that EFMI is selected at the top-left
echo     3. Click Start
echo.
echo   In game, Ctrl + 0 turns the mod off and on. It starts on.
echo   To remove the mod, double-click Uninstall.bat.
tasklist /fi "imagename eq Endfield.exe" 2>nul | %FIND% /i "Endfield.exe" >nul
if not errorlevel 1 echo   Endfield is running right now. Restart it to load the mod.
echo.
if defined AUTO exit /b 0
set "LAUNCHER=%EFMI%\..\Resources\Bin\XXMI Launcher.exe"
if not exist "%LAUNCHER%" goto :end_pause
choice /c YN /n /m "  Open XXMI Launcher now? Y/N: "
if errorlevel 2 exit /b 0
start "" "%LAUNCHER%"
exit /b 0

:end_pause
pause
exit /b 0

rem =====================================================================
rem  Helpers
rem =====================================================================

rem A folder counts as EFMI if it has the 3DMigoto files and its d3dx.ini
rem targets Endfield (so Genshin/HSR/etc. folders are rejected).
:try_efmi
if defined EFMI exit /b
if "%~1"=="" exit /b
set "_d=%~f1"
if "%_d:~-1%"=="\" set "_d=%_d:~0,-1%"
if not exist "%_d%\d3dx.ini" exit /b
if not exist "%_d%\d3d11.dll" exit /b
%FIND% /i "Endfield" < "%_d%\d3dx.ini" >nul 2>&1
if errorlevel 1 exit /b
set "EFMI=%_d%"
exit /b

rem An XXMI Launcher folder: look for EFMI inside it.
:try_root
if defined EFMI exit /b
if "%~1"=="" exit /b
set "_r=%~f1"
if "%_r:~-1%"=="\" set "_r=%_r:~0,-1%"
call :try_efmi "%_r%\EFMI"
if defined EFMI exit /b
if exist "%_r%\Resources\Bin\XXMI Launcher.exe" set "XXMI_ONLY=%_r%"
exit /b

rem A folder typed or dragged in by the user. Accepts the EFMI folder, the
rem XXMI Launcher folder, or the Mods / ShaderFixes folder inside EFMI.
:try_input
if "%~1"=="" exit /b
set "_i=%~f1"
if "%_i:~-1%"=="\" set "_i=%_i:~0,-1%"
call :try_efmi "%_i%\EFMI"
if not defined EFMI call :try_efmi "%_i%"
if not defined EFMI if /i "%_i:~-5%"=="\Mods" call :try_efmi "%_i:~0,-5%"
if not defined EFMI if /i "%_i:~-12%"=="\ShaderFixes" call :try_efmi "%_i:~0,-12%"
exit /b

rem Look in Windows' list of installed programs for XXMI Launcher.
:scan_uninstall
if defined EFMI exit /b
for /f "delims=" %%K in ('reg query "%~1\Microsoft\Windows\CurrentVersion\Uninstall" 2^>nul ^| %FIND% /i "HKEY_"') do call :check_uninstall_key "%%K"
exit /b

:check_uninstall_key
if defined EFMI exit /b
reg query "%~1" /v DisplayName 2>nul | %FIND% /i "XXMI" >nul
if errorlevel 1 exit /b
for /f "tokens=2,*" %%A in ('reg query "%~1" /v InstallLocation 2^>nul ^| %FIND% "REG_SZ"') do call :try_root "%%B"
exit /b

rem Back up the shader file if it belongs to a different mod (only once).
:maybe_backup
%FIND% "%MARKER%" < "%EFMI%\ShaderFixes\%SHADER%" >nul 2>&1
if not errorlevel 1 exit /b 0
if exist "%DEST%\Backup\%SHADER%" exit /b 0
if not exist "%DEST%\Backup" mkdir "%DEST%\Backup"
copy /y "%EFMI%\ShaderFixes\%SHADER%" "%DEST%\Backup\%SHADER%" >nul
if errorlevel 1 exit /b 1
echo   - Another mod was already using the same shader file. It was
echo     backed up, and uninstalling this mod puts it back.
exit /b 0

rem Turn off other copies of this mod that sit under a different folder name.
:disable_duplicates
if not exist "%EFMI%\Mods" exit /b
for /f "delims=" %%D in ('dir /b /ad "%EFMI%\Mods" 2^>nul') do call :check_dup "%%D"
exit /b

:check_dup
set "_n=%~1"
if /i "%_n%"=="%MODDIR%" exit /b
if /i "%_n:~0,8%"=="DISABLED" exit /b
if not exist "%EFMI%\Mods\%_n%\mod.ini" exit /b
%FIND% /i "remove_vignette" < "%EFMI%\Mods\%_n%\mod.ini" >nul 2>&1
if errorlevel 1 exit /b
echo.
echo   Another copy of this mod was found: "Mods\%_n%"
echo   Two copies would fight over the same keys.
if defined AUTO goto :dup_yes
choice /c YN /n /m "  Turn the old copy off? Its folder gets renamed, nothing is deleted. Y/N: "
if errorlevel 2 exit /b
:dup_yes
ren "%EFMI%\Mods\%_n%" "DISABLED %_n%"
if not errorlevel 1 echo   - Turned off the old copy: "Mods\DISABLED %_n%"
exit /b

rem Delete leftover remove_vignette / vignette_diag lines from d3dx_user.ini.
:clean_user_ini
set "_u=%EFMI%\d3dx_user.ini"
if not exist "%_u%" exit /b
%FIND% /i "remove_vignette" < "%_u%" >nul 2>&1
if not errorlevel 1 goto :cui_go
%FIND% /i "vignette_diag" < "%_u%" >nul 2>&1
if errorlevel 1 exit /b
:cui_go
%FIND% /v /i "remove_vignette" < "%_u%" | %FIND% /v /i "vignette_diag" > "%_u%.vrtmp"
move /y "%_u%.vrtmp" "%_u%" >nul
echo   - Deleted old leftover settings from d3dx_user.ini
exit /b

rem =====================================================================
:not_extracted
echo.
echo   Please extract the zip first.
echo   Right-click the downloaded zip ^> Extract All, then open the
echo   extracted folder and double-click Install.bat there.
echo.
pause
exit /b 1

:auto_fail
echo   ERROR: EFMI folder not found. Install XXMI Launcher and EFMI first.
exit /b 2

:cancelled
echo.
echo   Cancelled. Nothing was changed.
echo.
pause
exit /b 1

:fail
echo.
echo   Something went wrong while copying files.
echo   Close the game and XXMI Launcher, then run Install.bat again.
echo.
if not defined AUTO pause
exit /b 3
