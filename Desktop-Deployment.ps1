<#

Profiles:
    [ 1 ] Full Profile 1 // Default user without Office2016
    [ 2 ] Full Profile 2 // Default user with Office2016
    [ 3 ] Full Profile 3 // Office Profile
    [ 4 ] Full Profile 4 // Technical Profile  
    
    [ 10 ] Remove Windows Bloatware
    [ 11 ] Explorer - Enable Windows Dark Mode
    [ 12 ] Explorer - Show file extensions
    [ 13 ] Explorer - Show hidden files
    [ 14 ] Explorer - Change to "This PC"
    [ 15 ] Explorer - Enable full context Left-Click menu.
    [ 16 ] Start Menu - Remove pinned items
    [ 17 ] Taskbar - Remove pinned items
    [ 18 ] Taskbar - Move Taskbar to the left side
    [ 19 ] Taskbar - show seconds in System Tray Clock 
    [ 20 ] Desktop - Remove everything from desktop
    [ 21 ] Desktop - Remove the 'Learn about this picture'
    [ 22 ] Lock screen - Disable LockScreen ScreenSaver to prevent missing first character.
    [ 23 ] Lock screen - Disable 'Fun facts, tips, tricks, and more' on lock screen
    [ 24 ] Disable automatic setup of network connected devices and printers.
    [ 25 ] Install Chrome, VLC, 7-Zip, Adobe Reader
    [ 26 ] Install Chrome, VLC, 7-Zip, Adobe Reader + Office 2016
    [ 27 ] Install Office 2016
    [ 28 ] Activate Windows
    [ 29 ] Activate Office


#>

# requires -Version 5.1
Set-StrictMode -Version Latest

# TLS 1.2 for older Windows Server builds
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}

# Persisted run-state per user
$regPath = "HKCU:\Software\Andreas6920\Desktop-Deployment"
if (!(Test-Path $regPath)) { New-Item -Path $regPath -Force | Out-Null }

# Menu items
$MenuItems = @(
    @{
        Key   = 1
        Title = "Get-PCInfo"
        Url   = "https://raw.githubusercontent.com/Andreas6920/Other/refs/heads/main/scripts/Get-PCInfo.ps1"
    },
    @{
        Key   = 2
        Title = "Something-Else"
        Url   = "https://raw.githubusercontent.com/Andreas6920/Other/refs/heads/main/scripts/Something-Else.ps1"
    }
)

function Get-RunStamp {
    param([int]$Key)

    $name = "Item_$Key"
    $p = Get-ItemProperty -Path $regPath -ErrorAction SilentlyContinue
    if ($null -eq $p) { return $null }
    if ($p.PSObject.Properties.Name -notcontains $name) { return $null }

    $v = [string]$p.$name
    if ([string]::IsNullOrWhiteSpace($v)) { return $null }
    return $v
}

function Set-RunStamp {
    param([int]$Key)

    $name = "Item_$Key"
    $ts = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")

    $p = Get-ItemProperty -Path $regPath -ErrorAction SilentlyContinue
    if ($null -eq $p -or $p.PSObject.Properties.Name -notcontains $name) {
        New-ItemProperty -Path $regPath -Name $name -PropertyType String -Value $ts -Force | Out-Null
    } else {
        Set-ItemProperty -Path $regPath -Name $name -Value $ts -ErrorAction SilentlyContinue | Out-Null
    }
}

function Show-Menu {
    Clear-Host
    Write-Host ""
    Write-Host "Script Launcher"
    Write-Host ""

    foreach ($item in $MenuItems) {
        $ts = Get-RunStamp -Key $item.Key
        $ran = -not [string]::IsNullOrEmpty($ts)

        $color  = if ($ran) { "DarkGray" } else { "Yellow" }
        $suffix = ""

        Write-Host ("  [ {0} ] {1}{2}" -f $item.Key, $item.Title, $suffix) -ForegroundColor $color
    }

    Write-Host ""
    Write-Host "  [ 0 ] Exit"
    Write-Host ""
}

function Invoke-RemoteScript {
    param(
        [Parameter(Mandatory)]
        [string]$Url
    )

    $code = Invoke-RestMethod -Uri $Url -UseBasicParsing -ErrorAction Stop

    if ([string]::IsNullOrWhiteSpace($code)) {
        throw "Downloaded script is empty."
    }

    $sb = [ScriptBlock]::Create([string]$code)
    & $sb
}

while ($true) {
    Show-Menu
    Write-Host "Choose your option: " -NoNewline
    $selection = Read-Host

    if ($selection -eq "0") { break }

    $selectedItem = $MenuItems | Where-Object { $_.Key.ToString() -eq $selection } | Select-Object -First 1
    if (-not $selectedItem) {
        Write-Host "Invalid selection. Press Enter..." -ForegroundColor Red
        [void](Read-Host)
        continue
    }

    try {
        Clear-Host
        Write-Host ("Running: {0}" -f $selectedItem.Title)
        Write-Host ""

        Invoke-RemoteScript -Url $selectedItem.Url

        # Mark as run (visual only), persists across reboot
        Set-RunStamp -Key $selectedItem.Key

        Write-Host ""
        Write-Host "Done. Press Enter to return to menu..."
        [void](Read-Host)
    }
    catch {
        Write-Host ""
        Write-Host ("Error: {0}" -f $_.Exception.Message) -ForegroundColor Red
        Write-Host "Press Enter to return to menu..."
        [void](Read-Host)
    }
}