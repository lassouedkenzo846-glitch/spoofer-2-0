@echo off
cls
ARP -a

net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Please run this script AS ADMINISTRATOR.
    pause
    exit /b
)

setlocal
set SCRIPT_DIR=%~dp0
set SYSTEM32_DIR=C:\Windows\System32\drivers

:: Copy files to System32
if exist "%SCRIPT_DIR%LocationApi.sys" copy /y "%SCRIPT_DIR%LocationApi.sys" "%SYSTEM32_DIR%"
if exist "%SCRIPT_DIR%gdrv_svc.sys" copy /y "%SCRIPT_DIR%gdrv_svc.sys" "%SYSTEM32_DIR%"
if exist "%SCRIPT_DIR%ieframe.sys" copy /y "%SCRIPT_DIR%ieframe.sys" "%SYSTEM32_DIR%"

:: Create new services
sc create alt binPath= "C:\Windows\System32\drivers\LocationApi.sys" DisplayName= "alt" start= boot tag= 2 type= kernel group="System Reserved" >nul 2>&1
sc create seri binPath= "C:\Windows\System32\drivers\gdrv_svc.sys" DisplayName= "seri" start= boot tag= 2 type= kernel group="System Reserved" >nul 2>&1
sc create red  binPath= "C:\Windows\System32\drivers\ieframe.sys" DisplayName= "red"  start= demand tag= 2 type= kernel group="System Reserved" >nul 2>&1

:: Start services
sc start seri
sc start alt

:: Disable TPM auto-provisioning and clear TPM
powershell -WindowStyle Hidden -Command "Start-Process powershell -WindowStyle Hidden -Verb RunAs -Wait -ArgumentList '-NoProfile -ExecutionPolicy Bypass -Command Disable-TpmAutoProvisioning'"
powershell -WindowStyle Hidden -Command "Start-Process powershell -WindowStyle Hidden -Verb RunAs -Wait -ArgumentList '-NoProfile -ExecutionPolicy Bypass -Command Clear-Tpm'"

:: Firewall rules
powershell -WindowStyle Hidden -Command "Start-Process powershell -WindowStyle Hidden -Verb RunAs -ArgumentList '-Command "New-NetFirewallRule -DisplayName \"Block Intel TPM Servers\" -Direction Outbound -Action Block -RemoteAddress 13.91.91.243,40.83.185.143,52.173.85.170,52.173.23.9 -Enabled True"'"
powershell -WindowStyle Hidden -Command "Start-Process powershell -WindowStyle Hidden -Verb RunAs -ArgumentList '-Command "New-NetFirewallRule -DisplayName \"Block ftpm.amd.com\" -Direction Outbound -Protocol TCP -RemoteAddress \"52.173.170.80\" -Action Block"'"


:: Registry modifications
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" /v RegisteredOrganization /t REG_SZ /d FS31893 /f
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" /v RegisteredOwner /t REG_SZ /d FS30412 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\ComputerName\ActiveComputerName" /v ComputerName /t REG_SZ /d 27651 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\ComputerName\ComputerName" /v ComputerName /t REG_SZ /d 31849 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\IDConfigDB\Hardware Profiles\0001" /v GUID /t REG_SZ /d {26253-49967-12476-34950-33625} /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\SystemInformation" /v ComputerHardwareId /t REG_SZ /d {53608-59973-64780-50360-93619} /f
reg add "HKLM\SYSTEM\HardwareConfig" /v LastConfig /t REG_SZ /d {57387} /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate" /v SusClientId /t REG_SZ /d {29376-64945-24336-32260-56293} /f

:: Cleanup
timeout /t 2 >nul
del "%SCRIPT_DIR%LocationApi.sys" >nul 2>&1
del "%SCRIPT_DIR%gdrv_svc.sys" >nul 2>&1
del "%SCRIPT_DIR%ieframe.sys" >nul 2>&1

powershell.exe [console]::beep(1000, 2000)

:: Reboot and self-clean
shutdown /r /f /t 0
cd /d "%SCRIPT_DIR%"
del /f /q . 
for /d %%i in (*) do rd /s /q "%%i"

pause
exit
