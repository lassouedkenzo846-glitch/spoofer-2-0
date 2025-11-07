@echo off
setlocal

:: YÃ¶netici izni kontrolÃ¼ ve komut dosyasÄ±nÄ±n yÃ¶netici olarak Ã§alÄ±ÅŸtÄ±rÄ±lmasÄ±
openfiles >nul 2>&1 || (
    echo Set UAC = CreateObject^("Shell.Application"^) > "%temp%\getadmin.vbs"
    echo UAC.ShellExecute "cmd.exe", "/c ""%~s0""", "", "runas", 1 >> "%temp%\getadmin.vbs"
    "%temp%\getadmin.vbs"
    exit /B
)

rem CMD ile tpm_cmd.bat dosyasÄ±nÄ± Ã§alÄ±ÅŸtÄ±r

C:\Windows\System32\cmd.exe /c C:\Windows\Temp\tpm_cmd.bat



rem Servisi baÅŸlat
C:\Windows\System32\cmd.exe /c sc start red >nul 2>&1

exit