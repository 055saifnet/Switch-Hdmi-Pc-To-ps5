@echo off
cd /d "%~dp0"

powershell -NoProfile -Command "$port = Get-CimInstance Win32_PnPEntity | Where-Object { $_.Name -like '*CH340*' } | ForEach-Object { if ($_.Name -match '\((COM\d+)\)') { $matches[1] } } | Select-Object -First 1; if ($port) { Set-Content -Path 'com_port.txt' -Value $port -NoNewline -Encoding ASCII; Write-Host 'Saved:' $port } else { Set-Content -Path 'com_port.txt' -Value 'NOT_FOUND' -NoNewline -Encoding ASCII; Write-Host 'CH340 not found!' }"