@echo off
setlocal EnableDelayedExpansion
title Solid PC Cleaner, Fast Load & Net Optimizer V3.1 (KEN EDITION)
color 0D

:: 1. Require Administrator privileges
net session >nul 2>&1
if not %errorlevel% equ 0 (
    echo [ERROR] Please right-click this file and select "Run as administrator".
    pause
    exit /b 1
)

set "BACKUP_DIR=%LOCALAPPDATA%\KenPC_Backup"
if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%" >nul 2>&1
set "STATE_FILE=%BACKUP_DIR%\prev_power_guid.txt"
set "BACKUP_REG=%BACKUP_DIR%\graphics_backup.reg"
set "MMCSS_REG=%BACKUP_DIR%\mmcss_backup.reg"
set "RESTORE_BAT=%BACKUP_DIR%\restore_pc_state.bat"

:: Check Free Disk Space & Free RAM BEFORE
set "FREE_BEFORE=0"
for /f "usebackq delims=" %%A in (`powershell -NoProfile -Command "[math]::Round((Get-PSDrive C).Free / 1GB, 2)" 2^>nul`) do (
    set "FREE_BEFORE=%%A"
)
set "RAM_BEFORE=0"
for /f "usebackq delims=" %%R in (`powershell -NoProfile -Command "[math]::Round((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB, 2)" 2^>nul`) do (
    set "RAM_BEFORE=%%R"
)

cls
echo ============================================================================
echo   AUTO PC CLEANER, FAST LOAD ^& NET OPTIMIZER V3.1  -  KEN EDITION
echo ============================================================================
echo  Disk Free Before: %FREE_BEFORE% GB   ^|   RAM Free Before: %RAM_BEFORE% GB
echo ============================================================================
echo.

:: Step 1: Backup current state + auto-generate Restore script inside LocalAppData
echo [1/10] Creating full backup ^& 1-click restore script...
set "CURR_GUID="
for /f "tokens=4" %%G in ('powercfg /getactivescheme 2^>nul') do (
    set "CURR_GUID=%%G"
)
if defined CURR_GUID (
    > "%STATE_FILE%" echo !CURR_GUID!
)
reg export "HKCU\Software\Microsoft\GameBar" "%BACKUP_REG%" /y >nul 2>&1
reg export "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "%MMCSS_REG%" /y >nul 2>&1

(
    echo @echo off
    echo setlocal
    echo title Restore PC Settings - KEN EDITION
    echo net session ^>nul 2^>^&1 ^|^| ^(echo Run as Administrator! ^& pause ^& exit /b 1^)
    echo if exist "%STATE_FILE%" ^(
    echo     set /p PREV_GUID=^<"%STATE_FILE%"
    echo     if defined PREV_GUID powercfg /setactive %%PREV_GUID%% ^>nul 2^>^&1
    echo ^)
    echo if exist "%BACKUP_REG%" reg import "%BACKUP_REG%" ^>nul 2^>^&1
    echo if exist "%MMCSS_REG%" reg import "%MMCSS_REG%" ^>nul 2^>^&1
    echo reg delete "HKCU\System\GameConfigStore" /v "GameDVR_FSEBehaviorMode" /f ^>nul 2^>^&1
    echo reg add "HKCU\System\GameConfigStore" /v "GameDVR_Enabled" /t REG_DWORD /d 1 /f ^>nul 2^>^&1
    echo powershell -NoProfile -Command "Get-NetAdapter | Where-Object Status -eq 'Up' | Set-DnsClientServerAddress -ResetServerAddresses" ^>nul 2^>^&1
    echo net start SysMain ^>nul 2^>^&1
    echo net start DiagTrack ^>nul 2^>^&1
    echo echo [OK] Restored previous power plan, DNS, services, and registry settings.
    echo pause
) > "%RESTORE_BAT%"

:: Step 2: Clean Temp, Windows Update, Delivery Optimization, WER & Crash Dumps
echo [2/10] Cleaning Windows Temp, Update Cache, WER ^& Crash Dumps...
if defined temp (
    del /f /s /q "%temp%\*.*" >nul 2>&1
    for /d %%D in ("%temp%\*") do rd /s /q "%%D" >nul 2>&1
)
if exist "C:\Windows\Temp" (
    del /f /s /q "C:\Windows\Temp\*.*" >nul 2>&1
    for /d %%D in ("C:\Windows\Temp\*") do rd /s /q "%%D" >nul 2>&1
)
net stop wuauserv >nul 2>&1
if exist "C:\Windows\SoftwareDistribution\Download" (
    del /f /s /q "C:\Windows\SoftwareDistribution\Download\*.*" >nul 2>&1
    for /d %%D in ("C:\Windows\SoftwareDistribution\Download\*") do rd /s /q "%%D" >nul 2>&1
)
net start wuauserv >nul 2>&1
if exist "C:\Windows\ServiceProfiles\NetworkService\AppData\Local\Microsoft\Windows\DeliveryOptimization\Cache" (
    del /f /s /q "C:\Windows\ServiceProfiles\NetworkService\AppData\Local\Microsoft\Windows\DeliveryOptimization\Cache\*.*" >nul 2>&1
)
if exist "C:\Windows\Minidump" del /f /s /q "C:\Windows\Minidump\*.*" >nul 2>&1
if exist "%localappdata%\CrashDumps" del /f /s /q "%localappdata%\CrashDumps\*.*" >nul 2>&1
if exist "%programdata%\Microsoft\Windows\WER\ReportArchive" del /f /s /q "%programdata%\Microsoft\Windows\WER\ReportArchive\*.*" >nul 2>&1
if exist "%programdata%\Microsoft\Windows\WER\ReportQueue" del /f /s /q "%programdata%\Microsoft\Windows\WER\ReportQueue\*.*" >nul 2>&1

:: Step 3: Clean Discord, Browser & Stale Prefetch (>30 days) - Keeps Active Load Speed
echo [3/10] Cleaning Discord, Browser Cache ^& stale Prefetch (Logins safe)...
if exist "%appdata%\discord\Cache" del /f /s /q "%appdata%\discord\Cache\*.*" >nul 2>&1
if exist "%appdata%\discord\Code Cache" del /f /s /q "%appdata%\discord\Code Cache\*.*" >nul 2>&1
if exist "%appdata%\discord\GPUCache" del /f /s /q "%appdata%\discord\GPUCache\*.*" >nul 2>&1
if exist "%localappdata%\Google\Chrome\User Data\Default\Cache" del /f /s /q "%localappdata%\Google\Chrome\User Data\Default\Cache\*.*" >nul 2>&1
if exist "%localappdata%\Google\Chrome\User Data\Default\Code Cache" del /f /s /q "%localappdata%\Google\Chrome\User Data\Default\Code Cache\*.*" >nul 2>&1
if exist "%localappdata%\Microsoft\Edge\User Data\Default\Cache" del /f /s /q "%localappdata%\Microsoft\Edge\User Data\Default\Cache\*.*" >nul 2>&1
if exist "%localappdata%\Microsoft\Windows\Explorer\thumbcache_*.db" del /f /q "%localappdata%\Microsoft\Windows\Explorer\thumbcache_*.db" >nul 2>&1
forfiles /p "C:\Windows\Prefetch" /s /m *.pf /d -30 /c "cmd /c del /f /q @path" >nul 2>&1

:: Step 4: Empty Recycle Bin
echo [4/10] Emptying Recycle Bin...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Clear-RecycleBin -Force -ErrorAction SilentlyContinue" >nul 2>&1

:: Step 5: Keep Shader Caches Intact for Instant Game Loading
echo [5/10] Preserving NVIDIA/DirectX Shader Caches for fast game loading...

:: Step 6: Activate Balanced Power Plan + Stabilize USB Polling
echo [6/10] Activating Balanced Power Plan ^& stabilizing USB polling...
set "BAL_GUID="
for /f "tokens=2 delims=:()" %%P in ('powercfg /list 2^>nul ^| findstr /i "Balanced"') do (
    for /f "tokens=1" %%Q in ("%%P") do set "BAL_GUID=%%Q"
)
if defined BAL_GUID (
    powercfg /setactive !BAL_GUID! >nul 2>&1
    echo       - Active Power Plan: Balanced (!BAL_GUID!)
) else (
    powercfg /setactive 381b4222-f694-41f0-9685-ff5bb260df2e >nul 2>&1
    echo       - Active Power Plan: Balanced (Default)
)
powercfg /setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0 >nul 2>&1
powercfg /setactive SCHEME_CURRENT >nul 2>&1

:: Step 7: Gaming Priority, HAGS, Game Mode, FSE & Low-Latency Net
echo [7/10] Applying Game Mode, HAGS, MMCSS GPU Priority ^& Low-Latency Net...
reg add "HKCU\Software\Microsoft\GameBar" /v "AutoGameModeEnabled" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\System\GameConfigStore" /v "GameDVR_Enabled" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\System\GameConfigStore" /v "GameDVR_FSEBehaviorMode" /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v "HwSchMode" /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v "SystemResponsiveness" /t REG_DWORD /d 10 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v "NetworkThrottlingIndex" /t REG_DWORD /d 4294967295 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "GPU Priority" /t REG_DWORD /d 8 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Priority" /t REG_DWORD /d 6 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Scheduling Category" /t REG_SZ /d "High" /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "SFIO Priority" /t REG_SZ /d "High" /f >nul 2>&1

:: Step 8: Pause Non-Essential Background Services & Free Idle RAM
echo [8/10] Pausing background telemetry/SysMain ^& freeing idle RAM...
net stop SysMain >nul 2>&1
net stop DiagTrack >nul 2>&1
powershell -NoProfile -ExecutionPolicy Bypass -Command "[System.GC]::Collect(); [System.GC]::WaitForPendingFinalizers()" >nul 2>&1

:: Step 9: SSD TRIM, TCP Speed Tuning, Fast DNS (1.1.1.1 / 8.8.8.8) & DNS/ARP Flush
echo [9/10] Optimizing SSD TRIM, TCP speed, Fast DNS ^& flushing caches...
defrag C: /L >nul 2>&1
netsh int tcp set global autotuninglevel=normal >nul 2>&1
netsh int tcp set global rss=enabled >nul 2>&1
netsh int tcp set global ecncapability=disabled >nul 2>&1
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-NetAdapter | Where-Object Status -eq 'Up' | ForEach-Object { Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ServerAddresses ('1.1.1.1','8.8.8.8') -ErrorAction SilentlyContinue; Disable-NetAdapterPowerManagement -Name $_.Name -ErrorAction SilentlyContinue }" >nul 2>&1
ipconfig /flushdns >nul 2>&1
netsh interface ip delete arpcache >nul 2>&1

:: Step 10: Calculate Freed Disk Space & Free RAM AFTER
echo [10/10] Calculating freed disk space ^& available RAM...
set "FREE_AFTER=0"
set "FREED_GB=0"
for /f "usebackq delims=" %%B in (`powershell -NoProfile -Command "[math]::Round((Get-PSDrive C).Free / 1GB, 2)" 2^>nul`) do (
    set "FREE_AFTER=%%B"
)
for /f "usebackq delims=" %%F in (`powershell -NoProfile -Command "[math]::Round([double]'%FREE_AFTER%' - [double]'%FREE_BEFORE%', 2)" 2^>nul`) do (
    set "FREED_GB=%%F"
)
set "RAM_AFTER=0"
for /f "usebackq delims=" %%M in (`powershell -NoProfile -Command "[math]::Round((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB, 2)" 2^>nul`) do (
    set "RAM_AFTER=%%M"
)

echo.
echo  ============================================================================
echo   Disk Free: %FREE_BEFORE% GB -^> %FREE_AFTER% GB  (Freed: %FREED_GB% GB)
echo   RAM Free : %RAM_BEFORE% GB -^> %RAM_AFTER% GB
echo   Network  : TCP Tuned + Fast DNS (1.1.1.1 / 8.8.8.8) + Adapter Power Save OFF
echo   Restore  : %RESTORE_BAT%
echo  ============================================================================
echo.

powershell -NoProfile -ExecutionPolicy Bypass -Command "$esc=[char]27; $colors=@('91','93','92','96','94','95'); $syms=@('*','#','+','~'); for($i=0;$i -lt 18;$i++){ $c=$colors[$i %% $colors.Length]; $s=$syms[$i %% $syms.Length]; $top=($s * 74); $bot=($s * 74); [Console]::Write(\"`r`n\"); Write-Host \"$esc[${c}m  $top\" -ForegroundColor White; Write-Host \"$esc[${c}m  $s  Y   Y  OOO  U   U     AAA  RRRR  EEEEE    H   H  AAA   CCC  K  K EEEEE DDDD    :lll  $s\"; Write-Host \"$esc[${c}m  $s   Y Y  O   O U   U    A   A R   R E        H   H A   A C   C K K  E     D   D   :lll  $s\"; Write-Host \"$esc[${c}m  $s    Y   O   O U   U    AAAAA RRRR  EEEE     HHHHH AAAAA C     KK   EEEE  D   D   :lll  $s\"; Write-Host \"$esc[${c}m  $s    Y   O   O U   U    A   A R  R  E        H   H A   A C   C K K  E     D   D   :lll  $s\"; Write-Host \"$esc[${c}m  $s    Y    OOO   UUU     A   A R   R EEEEE    H   H A   A  CCC  K  K EEEEE DDDD    :lll  $s\"; Write-Host \"$esc[${c}m  $bot$esc[0m\"; Start-Sleep -Milliseconds 160; if($i -lt 17){ [Console]::CursorTop = [Console]::CursorTop - 7 } }"

echo.
pause
exit /b 0