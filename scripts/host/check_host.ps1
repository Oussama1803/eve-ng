# check_host.ps1
# A lancer sur le PC Windows, dans PowerShell (pas besoin d'etre admin) :
#   powershell -ExecutionPolicy Bypass -File .\check_host.ps1
# Verifie que la machine peut faire tourner EVE-NG dans VMware.

$ok = $true
function Show($label, $value, $good) {
    $tag = if ($good) { "[OK]  " } else { "[KO]  " }
    Write-Host ("{0}{1,-32} {2}" -f $tag, $label, $value)
}

$os  = Get-CimInstance Win32_OperatingSystem
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
$cs  = Get-CimInstance Win32_ComputerSystem

Write-Host "`n== Machine =="
Write-Host ("OS   : {0} (build {1})" -f $os.Caption, $os.BuildNumber)
Write-Host ("CPU  : {0}" -f $cpu.Name)

$cores = $cpu.NumberOfCores
Show "Coeurs physiques (min 4)" $cores ($cores -ge 4); if ($cores -lt 4) { $ok = $false }

$ramGB = [math]::Round($cs.TotalPhysicalMemory / 1GB)
Show "RAM totale (min 16 Go conseille)" "$ramGB Go" ($ramGB -ge 16)
if ($ramGB -lt 12) { $ok = $false }

$virt = $cpu.VirtualizationFirmwareEnabled
Show "VT-x / AMD-V active dans le BIOS" $virt ($virt -eq $true)
if (-not $virt) { $ok = $false }

# Hyper-V, VBS et "Integrite de la memoire" empechent VMware de passer VT-x a la VM.
$hv = $cs.HypervisorPresent
Show "Hyperviseur Windows absent" (-not $hv) (-not $hv)
if ($hv) {
    Write-Host "      Hyper-V / VBS est actif. VMware tournera, mais EVE-NG ne verra pas VT-x."
    Write-Host "      A desactiver : Fonctionnalites Windows (Hyper-V, Plateforme de machine virtuelle,"
    Write-Host "      Plateforme d'hyperviseur Windows) + Securite Windows > Isolation du noyau >"
    Write-Host "      Integrite de la memoire. Puis redemarrer."
    $ok = $false
}

Write-Host "`n== Disques (min 100 Go libres, SSD) =="
Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {
    $free = [math]::Round($_.FreeSpace / 1GB)
    Show ("Libre sur {0}" -f $_.DeviceID) "$free Go" ($free -ge 100)
}

Write-Host ""
if ($ok) { Write-Host "Machine prete pour EVE-NG." -ForegroundColor Green }
else     { Write-Host "Corriger les lignes [KO] avant d'installer." -ForegroundColor Yellow }
