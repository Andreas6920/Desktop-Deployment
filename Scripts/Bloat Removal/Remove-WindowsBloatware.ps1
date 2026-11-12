# Configuration
$ProgressPreference = "SilentlyContinue"
$BuildNumber = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion").CurrentBuildNumber
if([int]$BuildNumber -ge 22000){$ThisIsWindows11 = $True; $ThisIsWindows10 = $False;}
else{$ThisIsWindows11 = $False; $ThisIsWindows10 = $True;}
if($ThisIsWindows10){Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Internet Explorer\Main" -Name "DisableFirstRunCustomize" -Value 2}
$InstalledAppx      = Get-AppxPackage
$ProvisionedAppx    = Get-AppxProvisionedPackage -Online
Invoke-WebRequest "https://raw.githubusercontent.com/Andreas6920/Other/refs/heads/main/functions/Write-Text.ps1" | Invoke-Expression # function import: Write-text
Invoke-WebRequest "https://raw.githubusercontent.com/Andreas6920/Other/refs/heads/main/functions/Add-Reg.ps1" | Invoke-Expression # function import: Add-Reg

# Begin script
Write-Text -HeaderType 1 -Text "Removing bloatware:"

# Windows 10 specific - Stop ContentDeliveryManager to autoinstalling suggested apps
    if($ThisIsWindows10){
        Write-Text -HeaderType 2 -Text "- Stopping ContentFeliveryManager from autoinstalling suggested apps" -EnforceColor Yellow
        Add-Reg -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338388Enabled" -Type "Dword" -Value "0"}

# Merged applicationlist - Goes back to oldest version of windows 10 to most recent version of windows 11
$Bloatware = @(
    # Microsoft bloat
    "*autodesksketch*", "*oneconnect*", "*plex*", "*print3d*",
    "Microsoft.3DBuilder", "Microsoft.Getstarted", "Microsoft.Microsoft3DViewer",
    "Microsoft.MicrosoftOfficeHub", "Microsoft.Office.OneNote", "Microsoft.MicrosoftSolitaireCollection",
    "Microsoft.MicrosoftStickyNotes", "Microsoft.MixedReality.Portal", "Microsoft.Music.Preview",
    "Microsoft.People", "Microsoft.PeopleExperienceHost", "Microsoft.WindowsFeedbackHub",
    "Microsoft.WindowsMaps", "Microsoft.ZuneMusic", "Microsoft.ZuneVideo", "Microsoft.549981C3F5F10",
    "Microsoft.windowscommunicationsapps", "Microsoft.Wallet", "CBSPreview",

    # Xbox bloat
    "Microsoft.Xbox.TCUI", "Microsoft.XboxApp", "Microsoft.XboxGameCallableUI",
    "Microsoft.XboxGameOverlay", "Microsoft.XboxGamingOverlay", "Microsoft.XboxIdentityProvider",
    "Microsoft.XboxSpeechToTextOverlay", "Microsoft.GamingApp"

    # Bing bloat
    "*Bing*", "Microsoft.BingFinance", "Microsoft.BingFoodAndDrink",
    "Microsoft.BingHealthAndFitness", "Microsoft.BingNews", "Microsoft.BingSports",
    "Microsoft.BingTravel", "Microsoft.BingWeather",

    # Games
    "*Bubblewitch*", "*Candycrush*", "*Disney*", "*Empires*", "*Minecraft*", "*Royal revolt*",

    # Other
    "Clipchamp.Clipchamp", "*ActiproSoftwareLLC*", "*AdobePhotoshopExpress*", "*Duolingo*", "*EclipseManager*",
    "*Facebook*", "*Flipboard*", "*PandoraMediaInc*", "*Skype*", "*Spotify*", "*Twitter*", "*Wunderlist*")

foreach ($Bloat in $Bloatware) {
    # Remove user Appx-packages
    $currentApps = $InstalledAppx | Where-Object Name -like $Bloat
    foreach ($app in $currentApps) {
        Write-Text -HeaderType 2 -Text "- Removing $($app.Name)" -EnforceColor Yellow
        Remove-AppxPackage -Package $app.PackageFullName -ErrorAction SilentlyContinue
    }

    # Remove system-level Appx-packages
    $provApps = $ProvisionedAppx | Where-Object DisplayName -like $Bloat
    foreach ($prov in $provApps) {
        Remove-AppxProvisionedPackage -Online -PackageName $prov.PackageName -ErrorAction SilentlyContinue
    }
}
    Write-Text -HeaderType 2 -Text "- Removal of Windows BloatWare complete!"