# Configuration
$ProgressPreference = "SilentlyContinue"
$BuildNumber = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion").CurrentBuildNumber
if([int]$BuildNumber -ge 22000){$ThisIsWindows11 = $True; $ThisIsWindows10 = $False;}
else{$ThisIsWindows11 = $False; $ThisIsWindows10 = $True;}
if($ThisIsWindows10){Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Internet Explorer\Main" -Name "DisableFirstRunCustomize" -Value 2}
Invoke-WebRequest "https://raw.githubusercontent.com/Andreas6920/Other/refs/heads/main/functions/Write-Text.ps1" | Invoke-Expression # function import: Write-text
Invoke-WebRequest "https://raw.githubusercontent.com/Andreas6920/Other/refs/heads/main/functions/Add-Reg.ps1" | Invoke-Expression # function import: Add-reg
Invoke-WebRequest "https://raw.githubusercontent.com/Andreas6920/Other/refs/heads/main/functions/Restart-Explorer.ps1" | Invoke-Expression # function import: Restart-Explorer

# Begin Script
    Write-Text -HeaderType 1 -Text "Removing taskbar items"

    # Windows features
    Write-Text -HeaderType 2 -Text "Hiding Windows features:"
    Start-Sleep -s 3

        # Disable Bing Search Results
        Write-Text -HeaderType 3 -Text "- Bing search results in windows search menu."
        Add-Reg -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" -Name "BingSearchEnabled" -Type "DWORD" -Value "0"
        Start-Sleep -S 2
        
        # Disable Searchbar
        Write-Text -HeaderType 3 -Text "- Searchbox."
        Add-Reg -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" -Name "SearchboxTaskbarMode" -Type "Dword" -Value "0"
        Start-Sleep -S 2
        
        # Diable Taskview
        Write-Text -HeaderType 3 -Text "- Task View."
        Add-Reg -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ShowTaskViewButton" -Type "DWord" -Value "0"
        Start-Sleep -S 2

        # Disable Widgets
        Write-Text -HeaderType 3 -Text "- Widgets, Stocks and news feeds."
        Add-Reg -Path "HKLM:\SOFTWARE\Policies\Microsoft\Dsh" -Name "AllowNewsAndInterests" -Type "Dword" -Value "0"
        Add-Reg -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarDa" -Type "DWord" -Value "0"    
        Start-Sleep -S 2

        # Disable 'Meet Now' function
        Write-Text -HeaderType 3 -Text "- 'Meet Now' in System Tray."
        Add-Reg -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" -Name "HideSCAMeetNow" -Type DWord -Value 1
        Start-Sleep -S 2

        
        
        # Windows 10 specific settings
        if($ThisIsWindows10){ 
            
            # Remove Cortana
            Write-Text -HeaderType 3 -Text "- Cortana."
            Add-Reg -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ShowCortanaButton" -Type "DWord" -Value "0" # Windows 10 specific
            Start-Sleep -S 2

            # Remove news feeds button
            Write-Text -HeaderType 3 -Text "- News feeds."
            Add-Reg -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Feeds" -Name "EnableFeeds" -Type "DWord" -Value "0"
            
            # Hide 'People' from taskbar
            Write-Text -HeaderType 3 -Text "- Removing People from taskbar."
            Add-Reg -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" -Name "HidePeopleBar" -Type DWord -Value 1
            Add-Reg -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\People" -Name "PeopleBand" -Type DWord -Value 0
        }    

        # Windows 10 specific settings
        if($ThisIsWindows11){ 
        
            # Move Taskbar to the left side
            Write-Text -HeaderType 3 -Text "- Aligning taskbar to the left side."
            Add-Reg -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarAl" -Type "DWord" -Value "0"
            Start-Sleep -S 2
        
            
        }


        

    # Pinned apps
        Write-Text -HeaderType 2 -Text "Removing pinned applications:"
        Start-Sleep -s 3

        # Prepare provisioning folder + destination file
            Write-Text -HeaderType 3 -Text "- Creating folder for new taskbar template."
            $TaskbarLayoutFolder = Join-Path $env:ProgramData "provisioning"
            if (-not (Test-Path $TaskbarLayoutFolder)) {New-Item -Path $TaskbarLayoutFolder -ItemType Directory -Force | Out-Null}
            Start-Sleep -S 2

        # Download the XML directly to destination
            Write-Text -HeaderType 3 -Text "- Downloading taskbar template."
            $link = "https://raw.githubusercontent.com/Andreas6920/deploy-project/refs/heads/main/resources/TaskbarLayout.xml"
            $TaskbarLayoutFile   = Join-Path $TaskbarLayoutFolder "taskbar_layout.xml"
            Invoke-WebRequest -Uri $link -OutFile $TaskbarLayoutFile -UseBasicParsing
            Start-Sleep -S 2

        # Registry settings
            Write-Text -HeaderType 3 -Text "- Setting template."
            $regPath = "SOFTWARE\Policies\Microsoft\Windows\Explorer"
            $settings = @(
                @{
                    Name  = "StartLayoutFile"
                    Value = $TaskbarLayoutFile
                    Type  = [Microsoft.Win32.RegistryValueKind]::ExpandString
                },
                @{
                    Name  = "LockedStartLayout"
                    Value = 1
                    Type  = [Microsoft.Win32.RegistryValueKind]::DWord
                }
            )

            $registry = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($regPath, $true)
            if ($null -eq $registry) {$registry = [Microsoft.Win32.Registry]::LocalMachine.CreateSubKey($regPath, $true)}

            foreach ($s in $settings) {$registry.SetValue($s.Name, $s.Value, $s.Type)}

            $registry.Dispose()

            Write-Text -HeaderType 3 -Text "- Restarting explorer."
            Write-Text -HeaderType 3 -Text "- Changes Complete!" -EnforceColor Green

        Restart-Explorer
