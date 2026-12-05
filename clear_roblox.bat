
@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul
title ROBLOX CLEANER - ULTIMATE v1.1
mode con: cols=100 lines=38
color 0D

set "VERSION=1.1"
set "CACHE=%LOCALAPPDATA%\Roblox\http"
set "ROBLOXTEMP=%TEMP%\Roblox"
set "FOUND=0"

for /f "delims=" %%A in ('copy /Z "%~f0" nul') do set "CR=%%A"

goto BOOT

:BOOT
cls
color 0D
echo.
call :LOGO
echo.
call :TYPE "SYSTEM INITIALIZATION"
call :PROGRESS "Loading modules"
call :PROGRESS "Initializing scanner"
call :PROGRESS "Preparing cleanup engine"
call :TYPE "SYSTEM READY"
timeout /t 1 /nobreak >nul
goto MENU


:LOGO
cls
echo.
echo  ██████╗  ██████╗ ██████╗ ██╗      ██████╗ ██╗  ██╗
echo  ██╔══██╗██╔═══██╗██╔══██╗██║     ██╔═══██╗╚██╗██╔╝
echo  ██████╔╝██║   ██║██████╔╝██║     ██║   ██║ ╚███╔╝
echo  ██╔══██╗██║   ██║██╔══██╗██║     ██║   ██║ ██╔██╗
echo  ██║  ██║╚██████╔╝██████╔╝███████╗╚██████╔╝██╔╝ ██╗
echo  ╚═╝  ╚═╝ ╚═════╝ ╚═════╝ ╚══════╝ ╚═════╝ ╚═╝  ╚═╝
echo.
echo  ██████╗██╗     ███████╗ █████╗ ███╗   ██╗███████╗██████╗
echo  ██╔════╝██║     ██╔════╝██╔══██╗████╗  ██║██╔════╝██╔══██╗
echo  ██║     ██║     █████╗  ███████║██╔██╗ ██║█████╗  ██████╔╝
echo  ██║     ██║     ██╔══╝  ██╔══██║██║╚██╗██║██╔══╝  ██╔══██╗
echo  ╚██████╗███████╗███████╗██║  ██║██║ ╚████║███████╗██║  ██║
echo   ╚═════╝╚══════╝╚══════╝╚═╝  ╚═╝╚═╝  ╚═══╝╚══════╝╚═╝  ╚═╝
echo.
echo                  ULTIMATE v1.2
echo.
echo  ============================================================
echo.
exit /b


:TYPE
echo.
for %%W in (%~1) do (
    <nul set /p "=%%W "
    ping -n 1 -w 15 192.0.2.1 >nul
)
echo.
exit /b

:PROGRESS
set "MSG=%~1"
for /l %%P in (0,10,100) do (
    set /a F=%%P/10
    set "BAR="
    for /l %%B in (1,1,!F!) do set "BAR=!BAR!#"
    set /a E=10-F
    for /l %%B in (1,1,!E!) do set "BAR=!BAR!-"
    set /a S=%%P/10 %% 4
    if !S! equ 0 set "SP=|"
    if !S! equ 1 set "SP=/"
    if !S! equ 2 set "SP=-"
    if !S! equ 3 set "SP=\"
    <nul set /p "=  !SP! !MSG! [!BAR!] %%P%% !CR!"
    ping -n 1 -w 35 192.0.2.1 >nul
)
echo.
exit /b

:MENU
call :LOGO
echo  [1] Roblox Cache Scanner
echo  [2] Roblox Cache Cleanup
echo  [3] Executor / Third-Party App Scanner
echo  [4] Full Scan and Cleanup
echo  [5] Exit
echo.
echo  ====================================================================================================
set "CHOICE="
set /p "CHOICE=  SELECT OPTION: "

if "!CHOICE!"=="1" goto SCAN
if "!CHOICE!"=="2" goto CLEAN
if "!CHOICE!"=="3" goto APP_SCAN
if "!CHOICE!"=="4" goto FULL
if "!CHOICE!"=="5" goto EXIT
goto MENU

:SCAN
call :LOGO
echo  ROBLOX CACHE SCANNER
echo  ====================================================================================================
echo.
call :PROGRESS "Scanning cache"
call :SCAN_FOLDER "%CACHE%"
call :PROGRESS "Scanning temporary files"
call :SCAN_FOLDER "%ROBLOXTEMP%"
echo.
echo  SCAN COMPLETE
pause
goto MENU

:SCAN_FOLDER
set "TARGET=%~1"
set /a COUNT=0
echo.
echo  TARGET: !TARGET!

if not exist "!TARGET!" (
    echo  STATUS: NOT FOUND
    exit /b
)

for /f "delims=" %%F in ('dir /s /b /a-d "!TARGET!" 2^>nul') do set /a COUNT+=1
echo  FILES FOUND: !COUNT!
exit /b

:CLEAN
call :LOGO
echo  ROBLOX CACHE CLEANUP
echo  ====================================================================================================
echo.
call :TYPE "This will remove selected Roblox temporary files."
call :TYPE "Roblox may recreate these files automatically."
echo.
call :CONFIRM
if errorlevel 1 goto CANCEL

echo.
call :TYPE "FINAL WARNING - CLOSE ROBLOX BEFORE CONTINUING."
call :FINAL_CONFIRM
if errorlevel 1 goto CANCEL

call :CLEAN_TARGETS
goto COMPLETE

:FULL
call :LOGO
echo  FULL SCAN AND CLEANUP
echo  ====================================================================================================
echo.
call :TYPE "This will scan registered applications and clean selected Roblox folders."
call :CONFIRM
if errorlevel 1 goto CANCEL

echo.
call :TYPE "FINAL WARNING - CLOSE ROBLOX BEFORE CONTINUING."
call :FINAL_CONFIRM
if errorlevel 1 goto CANCEL

call :PROGRESS "Scanning installed applications"
call :APP_SCAN_SILENT
call :CLEAN_TARGETS
goto COMPLETE

:CONFIRM
choice /c 12 /n /m "  [1] CONTINUE   [2] CANCEL: "
if errorlevel 2 exit /b 1
exit /b 0

:FINAL_CONFIRM
choice /c 12 /n /m "  [1] START CLEANUP   [2] CANCEL: "
if errorlevel 2 exit /b 1
exit /b 0

:CLEAN_TARGETS
call :LOGO
echo  CLEANUP IN PROGRESS
echo  ====================================================================================================
echo.
call :DELETE_FOLDER "%CACHE%"
call :DELETE_FOLDER "%ROBLOXTEMP%"
exit /b

:DELETE_FOLDER
set "TARGET=%~1"
set /a DELETED=0
set /a SKIPPED=0

echo.
echo  TARGET: !TARGET!

if not exist "!TARGET!" (
    echo  [SKIP] Folder not found.
    exit /b
)

for /f "delims=" %%F in ('dir /s /b /a-d "!TARGET!" 2^>nul') do (
    del /f /q "%%F" >nul 2>&1
    if not exist "%%F" (
        set /a DELETED+=1
    ) else (
        set /a SKIPPED+=1
    )
)

for /d %%D in ("!TARGET!\*") do rd /s /q "%%~fD" >nul 2>&1

echo  REMOVED: !DELETED!
echo  SKIPPED: !SKIPPED!
exit /b

:APP_SCAN
call :LOGO
echo  EXECUTOR / THIRD-PARTY APP SCANNER
echo  ====================================================================================================
echo.
call :PROGRESS "Checking installed applications"
call :APP_SCAN_SILENT
echo.
echo  ====================================================================================================
echo  SCAN COMPLETE
echo.
echo  [1] OPEN WINDOWS INSTALLED APPS
echo  [2] RETURN TO MENU
choice /c 12 /n
if errorlevel 2 goto MENU
start "" "ms-settings:appsfeatures"
goto MENU

:APP_SCAN_SILENT
set "FOUND=0"
call :SCAN_REG "HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall"
call :SCAN_REG "HKLM\Software\Microsoft\Windows\CurrentVersion\Uninstall"
call :SCAN_REG "HKLM\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall"
if "!FOUND!"=="0" echo  No matching registered applications found.
exit /b

:SCAN_REG
for /f "delims=" %%K in ('reg query "%~1" 2^>nul') do call :CHECK_APP "%%K"
exit /b

:CHECK_APP
set "APPNAME="
set "APPLOCATION="

for /f "tokens=2,*" %%A in ('reg query "%~1" /v DisplayName 2^>nul ^| findstr /i "DisplayName"') do set "APPNAME=%%B"
if not defined APPNAME exit /b

echo(!APPNAME!| findstr /i "xeno solara wave flux electron hydrogen swift synapse scriptware" >nul
if errorlevel 1 exit /b

set /a FOUND+=1

for /f "tokens=2,*" %%A in ('reg query "%~1" /v InstallLocation 2^>nul ^| findstr /i "InstallLocation"') do set "APPLOCATION=%%B"

if not defined APPLOCATION (
    for /f "tokens=2,*" %%A in ('reg query "%~1" /v DisplayIcon 2^>nul ^| findstr /i "DisplayIcon"') do set "APPLOCATION=%%B"
)

echo.
echo  [MATCH] !APPNAME!
if defined APPLOCATION echo  LOCATION: !APPLOCATION!
if not defined APPLOCATION echo  LOCATION: NOT REGISTERED
exit /b

:CANCEL
call :LOGO
echo.
call :TYPE "Operation cancelled."
call :TYPE "No cleanup was performed."
echo.
pause
goto MENU

:COMPLETE
call :LOGO
echo  CLEANUP REPORT
echo  ====================================================================================================
echo.
call :PROGRESS "Finalizing report"
echo.
echo  CLEANUP OPERATIONS FINISHED
echo  Check the results above for skipped files.
echo.
pause
goto MENU

:EXIT
cls
color 0D
echo.
call :TYPE "Closing Roblox Cleaner..."
echo.
echo  ====================================================================================================
echo.
echo          THANK YOU FOR CHOOSING ROBLOX CLEANER
echo.
echo                       GOODBYE :D
echo.
echo  ====================================================================================================
timeout /t 1 /nobreak >nul
exit /b
