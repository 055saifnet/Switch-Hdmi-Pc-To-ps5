Add-Type -AssemblyName System.Windows.Forms

while ($true) {
    $port = Get-CimInstance Win32_PnPEntity |
        Where-Object { $_.Name -like '*CH340*' } |
        ForEach-Object { if ($_.Name -match '\((COM\d+)\)') { $matches[1] } } |
        Select-Object -First 1

    if ($port) {
        $portLower = $port.ToLower()
        Set-Content -Path '.\com_port.txt' -Value $portLower -NoNewline -Encoding ASCII

        # كتابة الملفين مع علامة > كما هي
        "@echo sw i03 > $portLower" | Set-Content -Path '.\PC2PS.bat' -NoNewline -Encoding ASCII
        "@echo sw i01 > $portLower" | Set-Content -Path '.\PS2PC.bat' -NoNewline -Encoding ASCII

        Write-Host "Generated PC2PS.bat and PS2PC.bat for $portLower"
        break
    }

    $res = [System.Windows.Forms.MessageBox]::Show(
        'Please connect the switch device.',
        'Switch Not Connected',
        'RetryCancel',
        'Warning'
    )

    if ($res -ne 'Retry') {
        Set-Content -Path '.\com_port.txt' -Value 'NOT_FOUND' -NoNewline -Encoding ASCII
        Write-Host "CH340 not found!"
        break
    }
}