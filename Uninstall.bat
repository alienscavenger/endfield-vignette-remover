@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Endfield Vignette Remover - Uninstall

rem =====================================================================
rem  Arknights: Endfield - Dialogue Top Vignette Remover   (uninstaller)
rem  by alienscavenger
rem
rem  What this script does. Everything happens inside your
rem  XXMI Launcher\EFMI folder:
rem   1. Deletes ShaderFixes\01c7738f6e4fd613-ps_replace.txt, but only if
rem      the file belongs to this mod.
rem   2. Puts back another mod's version of that file, if the installer
rem      backed one up.
rem   3. Deletes this mod's leftover lines from d3dx_user.ini.
rem   4. Deletes the Mods\Remove Vignette folder.
rem  XXMI Launcher, EFMI and your other mods are not touched.
rem
rem  Advanced:  Uninstall.bat /y      no questions
rem =====================================================================

set "SHADER=01c7738f6e4fd613-ps_replace.txt"
set "MODDIR=Remove Vignette"
set "MARKER=VIGNETTE REMOVAL"
set "FIND=%SystemRoot%\System32\find.exe"
set "AUTO="
set "EFMI="
if /i "%~1"=="/fromtemp" goto :from_temp
if /i "%~1"=="/y" set "AUTO=1"

rem 1. Running from the installed mod folder (EFMI\Mods\Remove Vignette)?
rem    That folder gets deleted, so run a copy of this script from TEMP.
for %%I in ("%~dp0..\..") do set "UP2=%%~fI"
if not exist "%~dp0mod.ini" goto :find_default
if not exist "%UP2%\d3dx.ini" goto :find_default
set "EFMI=%UP2%"
set "TMPCOPY=%TEMP%\EndfieldVignetteRemover-Uninstall.bat"
copy /y "%~f0" "%TMPCOPY%" >nul
if errorlevel 1 goto :have
"%TMPCOPY%" /fromtemp "%EFMI%" %1

:from_temp
set "EFMI=%~2"
if /i "%~3"=="/y" set "AUTO=1"
goto :have

rem 2. XXMI Launcher default location
:find_default
if exist "%APPDATA%\XXMI Launcher\EFMI\d3dx.ini" set "EFMI=%APPDATA%\XXMI Launcher\EFMI"
if defined EFMI goto :have

echo.
echo   Could not find the mod. It may already be uninstalled.
echo.
echo   If you installed XXMI Launcher in a custom folder, run the
echo   Uninstall.bat inside its EFMI\Mods\Remove Vignette folder instead.
echo.
if not defined AUTO pause
exit /b 2

:have
set "DEST=%EFMI%\Mods\%MODDIR%"

rem Anything of this mod there at all?
if exist "%DEST%" goto :confirm
call :is_ours "%SHADER%"
if not errorlevel 1 goto :confirm
:not_installed
echo.
echo   The mod is not installed in:
echo     "%EFMI%"
echo   Nothing to remove.
echo.
if not defined AUTO pause
exit /b 2

:confirm

if defined AUTO goto :remove
cls
echo.
echo  ==============================================================
echo    Endfield Vignette Remover - Uninstall
echo  ==============================================================
echo.
echo   This removes the vignette mod from:
echo     "%EFMI%"
echo   XXMI Launcher, EFMI and your other mods are not touched.
echo.
choice /c YN /n /m "  Uninstall now? Y/N: "
if errorlevel 2 exit /b 1

:remove
cd /d "%EFMI%"
echo.
call :remove_shader "%SHADER%"
call :clean_user_ini
del /f /q "%DEST%\mod.ini" 2>nul
del /f /q "%DEST%\README.txt" 2>nul
del /f /q "%DEST%\Backup\%SHADER%" 2>nul
rd "%DEST%\Backup" 2>nul
echo   - Deleted Mods\%MODDIR%
echo.
echo   Uninstalled. If Endfield is running, restart it.
echo.
del /f /q "%DEST%\Uninstall.bat" 2>nul
rd "%DEST%" 2>nul
rem Windows can need a moment to let go of the folder; try once more.
if exist "%DEST%" ping -n 2 127.0.0.1 >nul
if exist "%DEST%" rd "%DEST%" 2>nul
if not defined AUTO pause
exit /b 0

rem ---------------------------------------------------------------------
rem errorlevel 0 if ShaderFixes\<file> exists and belongs to this mod.
:is_ours
if not exist "%EFMI%\ShaderFixes\%~1" exit /b 1
%FIND% "%MARKER%" < "%EFMI%\ShaderFixes\%~1" >nul 2>&1
if errorlevel 1 exit /b 1
exit /b 0

rem Delete ShaderFixes\<file> if it belongs to this mod, then put back
rem another mod's copy of it if the installer backed one up.
:remove_shader
set "_s=%EFMI%\ShaderFixes\%~1"
set "_b=%DEST%\Backup\%~1"
call :is_ours "%~1"
if errorlevel 1 goto :rms_restore
del /f /q "%_s%"
echo   - Deleted ShaderFixes\%~1
:rms_restore
if not exist "%_b%" exit /b 0
if exist "%_s%" exit /b 0
copy /y "%_b%" "%_s%" >nul
if not errorlevel 1 echo   - Put back the other mod's file %~1
exit /b 0

rem ---------------------------------------------------------------------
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
echo   - Deleted leftover settings from d3dx_user.ini
exit /b
