# Configuration
$ProgressPreference = "SilentlyContinue"
$BuildNumber = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion").CurrentBuildNumber
if([int]$BuildNumber -ge 22000){$ThisIsWindows11 = $True; $ThisIsWindows10 = $False;}
else{$ThisIsWindows11 = $False; $ThisIsWindows10 = $True;}
if($ThisIsWindows10){Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Internet Explorer\Main" -Name "DisableFirstRunCustomize" -Value 2}
Invoke-WebRequest "https://raw.githubusercontent.com/Andreas6920/Other/refs/heads/main/functions/Write-Text.ps1" | Invoke-Expression # function import: Write-text
Invoke-WebRequest "https://raw.githubusercontent.com/Andreas6920/Other/refs/heads/main/functions/Restart-Explorer.ps1" | Invoke-Expression # function import: Restart-Explorer
Invoke-WebRequest "https://raw.githubusercontent.com/Andreas6920/Other/refs/heads/main/functions/Add-Reg.ps1" | Invoke-Expression # function import: Add-Reg

# Begin script
Write-Text -HeaderType 1 -Text "Removing pinned items from startmenu"
    
# Windows 10  Systems

    if($ThisIsWindows10){
        Write-Text -HeaderType 2 -Text "Cleaning Start Menu (Windows 10):"

        # Disable 'Occasionally show suggestions in Start'
        Write-Text -HeaderType 3 -Text "- Disable 'Occasionally show suggestions in Start'"
        Add-Reg -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager\" -Name "SystemPaneSuggestionsEnabled" -Type "Dword" -Value "0"

        # Download blank Start Menu file
        Write-Text -HeaderType 3 -Text "- Downloading Start Menu file."
        $link = "https://raw.githubusercontent.com/Andreas6920/WinOptimizer/main/res/StartMenuLayout.xml"
        $File = "$($env:TMP)\StartMenuLayout.xml"
        (New-Object net.webclient).Downloadfile("$link", "$file"); 
        
        # Unlock start menu, disable pinning, replace with blank file
        $keys = "HKLM:\Software\Policies\Microsoft\Windows\Explorer","HKCU:\Software\Policies\Microsoft\Windows\Explorer"; 
        Write-Text -HeaderType 3 -Text "- Unlocking and replacing current file."
        $keys | ForEach-Object { if(!(test-path $_)){ New-Item -Path $_ -Force | Out-Null; Set-ItemProperty -Path $_ -Name "LockedStartLayout" -Value 1; Set-ItemProperty -Path $_ -Name "StartLayoutFile" -Value $File } }

        # Restart explorer
        Restart-Explorer

        # Enable pinning
        Write-Text -HeaderType 3 -Text "- Enable pinning again."
        $keys | ForEach-Object { Set-ItemProperty -Path $_ -Name "LockedStartLayout" -Value 0 }
        

        # Save menu to all users
        Write-Text -HeaderType 3 -Text "- Save changes to all users."
        Import-StartLayout -LayoutPath $File -MountPath $env:SystemDrive\

        # Clean up after script
        Remove-Item $File
        Write-Text -HeaderType 3 -Text "- Changes Complete!" -EnforceColor Green}

# Windows 11 Systems 

    If($ThisIsWindows11){
        Write-Text -HeaderType 2 -Text "Cleaning Start Menu (Windows 11):"

        $FileUrl = "https://raw.githubusercontent.com/Andreas6920/deploy-project/refs/heads/main/resources/start2.bin"
        $DestinationPath = "C:\Users\$env:USERNAME\AppData\Local\Packages\Microsoft.Windows.StartMenuExperienceHost_cw5n1h2txyewy\LocalState\start2.bin"

        # Download og gem filen
            try {   Write-Text -HeaderType 3 -Text "- Downloading new blank start menu template."
                    Write-Text -HeaderType 3 -Text "- Replacing current start menu."
                    Invoke-RestMethod -Uri $FileUrl -OutFile $DestinationPath
                    Write-Text -HeaderType 3 -Text "- Restarting explorer."
                    Restart-Explorer
                    Write-Text -HeaderType 3 -Text "- Changes complete!" -EnforceColor Green} 
            catch { Write-Host "Failed to download file: $_" -ForegroundColor Red}}