$text = pnputil /enum-drivers | Out-String
$logDir = "C:\Temp\Logs"
$logFile = "$logDir\remove_amdpsp.log"

if (-not (Test-Path $logDir)) {
    New-Item -ItemType Directory -Path $logDir -Force | Out-Null
}

function Write-Log {
    param ([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "$timestamp - $Message" | Tee-Object -FilePath $logFile -Append
}

"========== Script started ==========" | Out-File $logFile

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

Write-Log "`n=== DEBUG: Parsed drivers ==="

$psp = $parsed | Where-Object { $_.OriginalName -ieq "amdpsp.inf" }

Write-Log "$psp"

if (-not $psp) {
    Write-Log "No AMD PSP drivers found."
    exit
}

$minVersion = [version]"5.17.0.0"

foreach ($drv in $psp) {

    $verObj = [version]$drv.Version

    if ($verObj -ge $minVersion) {
        Write-Log "AMD PSP version $verObj is update to date. Exiting."
        exit
    }
}

Write-Log "Outdated AMD PSP detected. Removing..."

foreach ($drv in $psp) {
    Write-Log "Removing $($drv.PublishedName)"
    pnputil /delete-driver $drv.PublishedName /uninstall 
    Write-Log "Deleted"
    pnputil /scan-devices /force
    Write-Log "Scanned"
}

Write-Output "Done."