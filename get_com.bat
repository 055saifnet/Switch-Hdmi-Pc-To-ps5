@echo off
cd /d "%~dp0"

:RETRY
set "PORT="
for /f "usebackq delims=" %%P in (`powershell -NoProfile -Command "$port = Get-CimInstance Win32_PnPEntity | Where-Object { $_.Name -like '*CH340*' } | ForEach-Object { if ($_.Name -match '\((COM\d+)\)') { $matches[1] } } | Select-Object -First 1; if ($port) { $port }"`) do set "PORT=%%P"

if defined PORT (
    powershell -NoProfile -Command "Set-Content -Path 'com_port.txt' -Value '%PORT%' -NoNewline -Encoding ASCII"
    echo Saved: %PORT%
    exit /b 0
)

powershell -NoProfile -Command "Add-Type -AssemblyName System.Windows.Forms; $res = [System.Windows.Forms.MessageBox]::Show('Please connect the switch device.', 'Switch Not Connected', 'RetryCancel', 'Warning'); if ($res -eq 'Retry') { exit 1 } else { exit 2 }"
if %errorlevel% equ 1 goto RETRY

powershell -NoProfile -Command "Set-Content -Path 'com_port.txt' -Value 'NOT_FOUND' -NoNewline -Encoding ASCII"
echo CH340 not found!
exit /b 1
