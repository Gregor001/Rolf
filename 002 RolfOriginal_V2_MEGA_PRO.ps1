# ============================================================
# RolfOriginal V2 MEGA PRO
# System Analyse & Diagnose Tool
# Author: Rolf + ChatGPT
# PowerShell 7 | UTF-8 | Modular | Profi-Level
# ============================================================
#🔹 Am Anfang des Scripts einfügen:
#⏱️ ULTRA TIME MODULE - START
$Global:StartTime = Get-Date
#



$PSVersionTable
$PSVersionTable.PSVersion
$PSHOME
Write-Host ""
Write-Host "✔ Vorgang abgeschlossen." -ForegroundColor Cyan
Read-Host "ENTER drücken zum Beenden"





# ================= UTF-8 =================
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# ================= GLOBALS =================
$LogDir = "C:\Temp"
$LogFile = "$LogDir\RolfOriginal_V2_MEGA_LOG.txt"

# ================= INIT =================
if (!(Test-Path $LogDir)) {
    New-Item -ItemType Directory -Path $LogDir | Out-Null
}

# Log-Datei neu starten
"" | Out-File -FilePath $LogFile -Encoding utf8

# ================= LOG FUNCTION =================
function Write-Log {
    param(
        [string]$Text,
        [ConsoleColor]$Color = "White"
    )
    Write-Host $Text -ForegroundColor $Color
    $Text | Out-File -FilePath $LogFile -Encoding utf8 -Append
}

function Write-Title {
    param([string]$Title)
    $line = "=" * 60
    Write-Log ""
    Write-Log $line Yellow
    Write-Log " $Title" Cyan
    Write-Log $line Yellow
}

# ================= ADMIN CHECK =================
function Ensure-Admin {
    $isAdmin = ([Security.Principal.WindowsPrincipal] `
        [Security.Principal.WindowsIdentity]::GetCurrent()
    ).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")

    if (-not $isAdmin) {
        Write-Log "⚠️ Script wird als Administrator neu gestartet..." Yellow
        Start-Process powershell.exe "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
        exit
    }
}

Ensure-Admin

# ================= SYSTEM INFO =================
function Show-SystemInfo {
    Write-Title "SYSTEM INFORMATIONEN"

    Write-Log "Computername: $env:COMPUTERNAME" Green
    Write-Log "Benutzername: $env:USERNAME" Green
    Write-Log "Windows Version:"
    Get-ComputerInfo | Select-Object OSName, OSVersion, WindowsBuildLabEx |
        ForEach-Object { Write-Log ($_ | Out-String) }

    Write-Log "PowerShell Version: $($PSVersionTable.PSVersion)" Green
}

# ================= NETWORK INFO =================
function Show-NetworkInfo {
    Write-Title "NETZWERK INFORMATIONEN"

    Write-Log "IPCONFIG:"
    ipconfig | ForEach-Object { Write-Log $_ }

    Write-Log ""
    Write-Log "MAC Adressen:"
    getmac | ForEach-Object { Write-Log $_ }

    Write-Log ""
    Write-Log "Aktive Verbindungen:"
    netstat -ano | Select-Object -First 20 | ForEach-Object { Write-Log $_ }
}

# ================= WLAN KEYS =================
function Show-WlanKeys {
    Write-Title "WLAN PROFILE & SCHLÜSSEL"

    $profiles = netsh wlan show profiles | Select-String "Profil für alle Benutzer"

    foreach ($p in $profiles) {
        $name = ($p -split ":")[1].Trim()
        Write-Log "📶 WLAN-Profil: $name" Cyan

        $keyInfo = netsh wlan show profile name="$name" key=clear |
                   Select-String "Schlüsselinhalt"

        if ($keyInfo) {
            $key = ($keyInfo -split ":")[1].Trim()
            Write-Log "   🔑 Schlüssel: $key" Green
        }
        else {
            Write-Log "   🔑 Schlüssel: (nicht verfügbar / nicht gespeichert)" Yellow
        }
    }
}

# ================= USB INFO =================
function Show-UsbInfo {
    Write-Title "USB-STICKS"

    $usb = Get-WmiObject Win32_Volume -Filter "DriveType='2'"

    if ($usb) {
        foreach ($u in $usb) {
            Write-Log "✅ USB-Stick gefunden:"
            Write-Log "   Laufwerk: $($u.DriveLetter)"
            Write-Log "   Label:    $($u.Label)"
            Write-Log "   Größe:    $([Math]::Round($u.Capacity/1GB,2)) GB"
        }
    }
    else {
        Write-Log "❌ Kein USB-Stick gefunden!" Red
    }
}

# ================= HARDWARE INFO =================
function Show-HardwareInfo {
    Write-Title "HARDWARE INFORMATIONEN"

    Write-Log "CPU:"
    Get-CimInstance Win32_Processor | ForEach-Object { Write-Log ($_ | Out-String) }

    Write-Log "RAM:"
    Get-CimInstance Win32_PhysicalMemory | ForEach-Object { Write-Log ($_ | Out-String) }

    Write-Log "Grafikkarte:"
    Get-CimInstance Win32_VideoController | ForEach-Object { Write-Log ($_ | Out-String) }

    Write-Log "Festplatten:"
    Get-PhysicalDisk | ForEach-Object { Write-Log ($_ | Out-String) }
}

# ================= ERROR LOG =================
function Show-Errors {
    Write-Title "LETZTE SYSTEMFEHLER"

    Get-EventLog -LogName System -EntryType Error,Warning -Newest 20 |
        ForEach-Object { Write-Log ($_ | Out-String) }
}

# ================= MENU =================
function Show-Menu {
    cls
    Write-Title "ROLFORIGINAL V2 MEGA PRO"

    Write-Log "1 - Systeminformationen anzeigen"
    Write-Log "2 - Netzwerk-Informationen"
    Write-Log "3 - WLAN-Schlüssel anzeigen"
    Write-Log "4 - USB-Sticks anzeigen"
    Write-Log "5 - Hardware-Informationen"
    Write-Log "6 - Systemfehler anzeigen"
    Write-Log "7 - Komplett-Analyse (ALLES)"
    Write-Log "0 - Beenden"
    Write-Log ""
}

# ================= MAIN LOOP =================
do {
    Show-Menu
    $choice = Read-Host "Bitte Auswahl eingeben"

    switch ($choice) {
        "1" { Show-SystemInfo }
        "2" { Show-NetworkInfo }
        "3" { Show-WlanKeys }
        "4" { Show-UsbInfo }
        "5" { Show-HardwareInfo }
        "6" { Show-Errors }
        "7" {
            Show-SystemInfo
            Show-NetworkInfo
            Show-WlanKeys
            Show-UsbInfo
            Show-HardwareInfo
            Show-Errors
        }
        "0" { Write-Log "Programm beendet." Red }
        default { Write-Log "❌ Ungültige Auswahl!" Red }
    }

    if ($choice -ne "0") {
        Write-Log ""
        Pause
    }

} while ($choice -ne "0")

Write-Title "ENDE - LOGDATEI"
Write-Log "Log gespeichert unter: $LogFile" Green

# Am Ende des Scripts einfügen:
# ⏱️ ULTRA TIME MODULE - ENDE
$elapsed = (Get-Date) - $Global:StartTime
$min = [math]::Floor($elapsed.TotalMinutes)
$sec = [math]::Round($elapsed.TotalSeconds % 60, 1)

Write-Host ""
Write-Host "⏱️ Laufzeit: $min Minuten $sec Sekunden" -ForegroundColor Cyan
Write-Host "✅ Scan fertig."
Read-Host "ENTER drücken zum Beenden..."
#

