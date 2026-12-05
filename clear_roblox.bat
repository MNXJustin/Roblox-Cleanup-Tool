
@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul
title ROBLOX CLEANER - ULTIMATE v1.0
mode con: cols=90 lines=34
color 0B

set "VERSION=1.0"
set "FOUND=0"
set "SPIN=|/-\"

for /f %%A in ('copy /Z "%~f0" nul') do set "CR=%%A"

goto BOOT

:SPINNER
for /l %%A in (1,1,%~1) do (
    set /a N=%%A %% 4
    call set "FRAME=%%SPIN:~!N!,1%%"
    <nul set /p "=    !FRAME! %~2...!CR!"
    ping -n 1 -w 80 192.0.2.1 >nul
)
echo     [OK] %~2
exit /b

:HEADER
cls
echo.
echo  ========================================================================================
echo.
echo                              ROBLOX CLEANER
echo.
echo                              ULTIMATE EDITION
echo.
echo                                  v%VERSION%
echo.
echo  ========================================================================================
echo.
exit /b

:BOOT
call :HEADER

echo                     RRRRR   OOOOO   BBBBB   L
echo                     R   RR OO   OO  BB  BB  L
echo                     RRRRR  OO   OO  BBBBB   L
echo                     R  RR  OO   OO  BB  BB  L
echo                     R   RR  OOOOO   BBBBB   LLLLL
echo.
echo.
echo                         INITIALIZING SYSTEM
echo.

call :SPINNER 8 "Loading interface"
call :SPINNER 8 "Loading cleanup modules"
call :SPINNER 8 "Checking environment"

goto MENU

:MENU
call :HEADER

echo   SELECT A CLEANUP OPERATION
echo.
echo   [1] Roblox Cache Cleanup
echo   [2] Roblox Temporary Files
echo   [3] Executor / Third-Party App Manager
echo   [4] Full Cleanup
echo   [5] Exit
echo.
echo  ========================================================================================
echo.

choice /c 12345 /n /m "   SELECT OPTION > "

if errorlevel 5 goto GOODBYE
if errorlevel 4 goto FULL
if errorlevel 3 goto EXECUTOR
if errorlevel 2 goto TEMP
if errorlevel 1 goto CACHE

:CONFIRM
call :HEADER
color 0E

echo   WARNING: %~1
echo.
echo   This operation may permanently delete selected files.
echo.
echo   [1] YES - Continue
echo   [2] NO  - Cancel
echo.
echo  ========================================================================================
echo.

choice /c 12 /n /m "   CONFIRM > "

if errorlevel 2 goto MENU
exit /b 0

:FINALCONFIRM
call :HEADER
color 0C

echo   FINAL WARNING
echo.
echo   Please make sure you understand the following:
echo.
echo   - Roblox may be closed.
echo   - Selected files will be permanently deleted.
echo   - Some downloaded assets may need to be restored.
echo   - You may need to sign in again.
echo.
echo   Your Roblox account will NOT be deleted.
echo.
echo   [1] YES - START CLEANUP
echo   [2] NO  - CANCEL
echo.
echo  ========================================================================================
echo.

choice /c 12 /n /m "   FINAL DECISION > "

if errorlevel 2 goto GOODBYE
exit /b 0

:CACHE
call :CONFIRM "Delete selected Roblox cache folders?"
call :FINALCONFIRM

call :HEADER
color 0B

echo   CLEANING ROBLOX CACHE
echo.

if exist "%LOCALAPPDATA%\Roblox\http" (
    rmdir /s /q "%LOCALAPPDATA%\Roblox\http"
    echo   [OK] HTTP cache processed.
) else (
    echo   [SKIP] HTTP cache not found.
)

if exist "%LOCALAPPDATA%\Roblox\logs" (
    rmdir /s /q "%LOCALAPPDATA%\Roblox\logs"
    echo   [OK] Logs processed.
) else (
    echo   [SKIP] Logs not found.
)

echo.
call :SPINNER 8 "Finalizing cache cleanup"
goto COMPLETE

:TEMP
call :CONFIRM "Delete the Roblox temporary folder?"
call :FINALCONFIRM

call :HEADER
color 0B

echo   CLEANING TEMPORARY FILES
echo.

if exist "%TEMP%\Roblox" (
    rmdir /s /q "%TEMP%\Roblox"
    echo   [OK] Temporary folder processed.
) else (
    echo   [SKIP] Temporary folder not found.
)

echo.
call :SPINNER 8 "Finalizing temporary cleanup"
goto COMPLETE

:EXECUTOR
call :HEADER

echo   EXECUTOR / THIRD-PARTY APP MANAGER
echo.
echo   Manage installed applications through Windows.
echo.
echo   [1] View installed applications
echo   [2] Open Windows installed apps
echo   [3] Return to main menu
echo.
echo  ========================================================================================
echo.

choice /c 123 /n /m "   SELECT OPTION > "

if errorlevel 3 goto MENU
if errorlevel 2 goto UNINSTALL_SETTINGS
if errorlevel 1 goto APP_SCAN

:APP_SCAN
call :HEADER

echo   INSTALLED APPLICATIONS
echo.
echo   Scanning registered applications...
echo.

set "FOUND=0"

for %%R in (
    "HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall"
    "HKLM\Software\Microsoft\Windows\CurrentVersion\Uninstall"
    "HKLM\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall"
) do (
    for /f "tokens=2,*" %%A in ('reg query %%R /s /v DisplayName 2^>nul') do (
        echo   %%B
        set /a FOUND+=1
    )
)

echo.
echo   Applications found: !FOUND!
echo.
echo   Portable applications may not appear here.
echo.
pause
goto EXECUTOR

:UNINSTALL_SETTINGS
start "" ms-settings:appsfeatures
goto EXECUTOR

:FULL
call :CONFIRM "Run Roblox cache and temporary cleanup?"
call :FINALCONFIRM

call :HEADER
color 0B

echo   CLOSING ROBLOX
echo.

taskkill /f /im RobloxPlayerBeta.exe >nul 2>&1
taskkill /f /im RobloxStudioBeta.exe >nul 2>&1

echo   [OK] Roblox processes handled.
echo.

echo   CLEANING TEMPORARY FILES

if exist "%TEMP%\Roblox" (
    rmdir /s /q "%TEMP%\Roblox"
    echo   [OK] Temporary folder processed.
) else (
    echo   [SKIP] Temporary folder not found.
)

echo.
echo   CLEANING CACHE

if exist "%LOCALAPPDATA%\Roblox\http" (
    rmdir /s /q "%LOCALAPPDATA%\Roblox\http"
    echo   [OK] HTTP cache processed.
) else (
    echo   [SKIP] HTTP cache not found.
)

if exist "%LOCALAPPDATA%\Roblox\logs" (
    rmdir /s /q "%LOCALAPPDATA%\Roblox\logs"
    echo   [OK] Logs processed.
) else (
    echo   [SKIP] Logs not found.
)

echo.
call :SPINNER 8 "Finalizing full cleanup"
goto COMPLETE

:COMPLETE
call :HEADER
color 0A

echo.
echo                     CLEANUP COMPLETED
echo.
echo   [OK] Selected operations processed.
echo   [OK] Roblox settings preserved.
echo   [OK] Account credentials not targeted.
echo.
echo   Thank you for using Roblox Cleaner!
echo.
echo  ========================================================================================
echo.
pause
color 0B
goto MENU

:GOODBYE
call :HEADER
color 0D

echo.
echo                     THANK YOU FOR CHOOSING US!
echo.
echo                        Nothing was deleted.
echo                        Roblox was not closed.
echo.
echo                         Have a nice day :D
echo.
echo  ========================================================================================
echo.

call :SPINNER 8 "Closing application"
exit /b
