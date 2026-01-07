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

Write-Output "`n=== DEBUG: Parsed drivers ==="

$psp = $parsed | Where-Object { $_.OriginalName -ieq "amdpsp.inf" }
$psp | Format-Table -AutoSize

if (-not $psp) {
    Write-Output "No AMD PSP drivers found."
    exit
}

$minVersion = [version]"5.17.0.0"

foreach ($drv in $psp) {

    $verObj = [version]$drv.Version

    if ($verObj -ge $minVersion) {
        Write-Output "AMD PSP version $verObj is update to date. Exiting."
        exit
    }
}

Write-Output "Outdated AMD PSP detected. Removing..."

foreach ($drv in $psp) {
    Write-Output "Removing $($drv.PublishedName)"
    pnputil /delete-driver $drv.PublishedName /uninstall 
    Write-Output "Deleted"
    pnputil /scan-devices /force
    Write-Output "Scanned"
}

Write-Output "Done."