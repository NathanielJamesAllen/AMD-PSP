$text = pnputil /enum-drivers | Out-String

$drivers = [regex]::Matches(
    $text,
    "Published Name:\s*(oem\d+\.inf).*?" +
    "Original Name:\s*(\S+).*?" +
    "Driver Version:\s*\d{2}/\d{2}/\d{4}\s+([\d\.]+)",
    [System.Text.RegularExpressions.RegexOptions]::Singleline
)

$parsed = foreach ($m in $drivers) {
    [pscustomobject]@{
        PublishedName = $m.Groups[1].Value
        OriginalName  = $m.Groups[2].Value
        Version       = $m.Groups[3].Value
    }
}

Write-Host "`n=== DEBUG: Parsed drivers ==="

$psp = $parsed | Where-Object { $_.OriginalName -ieq "amdpsp.inf" }
$psp | Format-Table -AutoSize

if (-not $psp) {
    Write-Host "No AMD PSP drivers found."
    exit
}

$minVersion = [version]"5.17.0.0"

foreach ($drv in $psp) {

    $verObj = [version]$drv.Version

    if ($verObj -ge $minVersion) {
        Write-Host "AMD PSP version $verObj is update to date. Exiting."
        exit
    }
}

Write-Host "Outdated AMD PSP detected. Removing..."

foreach ($drv in $psp) {
    Write-Host "Removing $($drv.PublishedName)"
    pnputil /delete-driver $drv.PublishedName /uninstall 
    Write-Host "Deleted"
    devmgmt.msc
    tasklist | findstr /i mmc.exe
    taskkill /f /im mmc.exe 
    pnputil /scan-devices /force
    Write-Host "Scanned"
}

Write-Host "Done."
