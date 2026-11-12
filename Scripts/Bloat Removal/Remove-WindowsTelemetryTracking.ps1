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
    Write-Text -HeaderType 1 -Text "Disabling Windows Tracking Telemetry"

    #Configuring Windows privacy settings
    Write-Text -HeaderType 2 -Text "Turning off telemetry settings:"
        
        # Remove Cortana
        Write-Text -HeaderType 3 -Text "- Cortana."
        Get-AppxPackage -name *Microsoft.549981C3F5F10* | Remove-AppxPackage
        Add-Reg -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ShowCortanaButton" -Type "DWord" -Value "0"
        Restart-Explorer
        Start-Sleep -s 5

        # Privacy & Security -> General -> Advertising ID -> Off
        Write-Text -HeaderType 3 -Text "- Advertising ID."
        Add-Reg -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" -Name "Enabled" -Type "DWord" -Value "0"
        
        # Privacy & Security -> General -> Let website access my language list -> Off
        Write-Text -HeaderType 3 -Text "- Language list access."
        Add-Reg -Path "HKCU:\Control Panel\International\User Profile" -Name "HttpAcceptLanguageOptOut" -Type "DWord" -Value "1"
        
        # Privacy & Security -> General -> Let windows track app launches -> Off
        Write-Text -HeaderType 3 -Text "- App launch tracking."
        Add-Reg -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_TrackProgs" -Type "DWORD" -Value "0"
        
        # Privacy & Security -> General -> Show me suggested content in the Settings app -> Off
        Write-Text -HeaderType 3 -Text "- Show suggested content."
        $keys = "SubscribedContent-338393Enabled","SubscribedContent-353694Enabled", "SubscribedContent-353696Enabled" 
        $keys | % {Add-Reg -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "$_" -Type "DWord" -Value "0"}
        
        # Privacy & Security -> General -> Show me notifications in the Settings app -> Off
        Write-Text -HeaderType 3 -Text "- Settings notifications."
        Add-Reg -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\SystemSettings\AccountNotifications" -Name "EnableAccountNotifications" -Type "DWord" -Value 0

        # Privacy & Security -> Speech
        Write-Text -HeaderType 3 -Text "- Online Speech Recognition."
        Add-Reg -Path "HKCU:\Software\Microsoft\Speech_OneCore\Settings\OnlineSpeechPrivacy" -Name "HasAccepted" -Type "DWord" -Value "0"
        
        # Privacy & Security -> Inking and typing personalization
        Write-Text -HeaderType 3 -Text "- 'Custom inking and typing dictionary'."
        Add-Reg -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\CPSS\Store\InkingAndTypingPersonalization" -Name "Value" -Type "DWord" -Value 0
        Add-Reg -Path "HKCU:\Software\Microsoft\Personalization\Settings" -Name "AcceptedPrivacyPolicy" -Type "DWord" -Value 0
        Add-Reg -Path "HKCU:\Software\Microsoft\InputPersonalization" -Name "RestrictImplicitInkCollection" -Type "DWord" -Value 1
        Add-Reg -Path "HKCU:\Software\Microsoft\InputPersonalization" -Name "RestrictImplicitTextCollection" -Type "DWord" -Value 1
        Add-Reg -Path "HKCU:\Software\Microsoft\InputPersonalization\TrainedDataStore" -Name "HarvestContacts" -Type "DWord" -Value 0
        
        # Privacy & Security -> Diagnostics & feedback -> Diagnostics Data -> Off
        Write-Text -HeaderType 3 -Text "- Diagnostics Data."
        Add-Reg -Path "HKLM:\Software\Policies\Microsoft\Windows\DataCollection" -Name "AllowTelemetry" -Type "DWORD" -Value "0"

        # Privacy & Security -> Diagnostics & feedback -> Tailored expirences -> Off
        Write-Text -HeaderType 3 -Text "- Tailored expirences."
        Add-Reg -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Privacy" -Name "TailoredExperiencesWithDiagnosticDataEnabled" -Type "DWORD" -Value "0"

        # Privacy & Security -> Search Permissions -> SafeSearch -> Off
        Write-Text -HeaderType 3 -Text "- SafeSearch."
        Add-Reg -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\SearchSettings" -Name "SafeSearchMode" -Type "DWord" -Value 0
        
        # Privacy & Security -> Search Permissions -> Cloud content search: Microsoft account -> Off
        Write-Text -HeaderType 3 -Text "- Microsoft cloud account content search."
        Add-Reg -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\SearchSettings" -Name "IsMSACloudSearchEnabled" -Type "DWord" -Value 0
        
        # Privacy & Security -> Search Permissions -> Cloud content search: Work or School account -> Off
        Write-Text -HeaderType 3 -Text "- Work og School account cloud content search."
        Add-Reg -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\SearchSettings" -Name "IsAADCloudSearchEnabled" -Type "DWord" -Value 0
    
        # Hiding personal information from lock screen
        Write-Text -HeaderType 3 -Text "- Sign-in screen notifications."
        $keys = "DontDisplayLockedUserID","DontDisplayLastUsername";
        $keys | % {Add-Reg -Path "HKLM:\Software\Policies\Microsoft\Windows\System" -Name "$_" -Type "DWORD" -Value "0"}        
    
        # DataCollection policy
        Write-Text -HeaderType 3 -Text "- Local Machine DataCollection."
        Add-Reg -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" -Name "MaxTelemetryAllowed" -Type "DWord" -Value 0
        Add-Reg -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "AllowTelemetry" -Type "DWord" -Value 0
        Add-Reg -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" -Name "AllowTelemetry" -Type "DWord" -Value 0
        Add-Reg -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "DisableOneSettingsDownloads" -Type "DWord" -Value 1
        Add-Reg -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "DoNotShowFeedbackNotifications" -Type "DWord" -Value 1
        Add-Reg -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "LimitDiagnosticLogCollection" -Type "DWord" -Value 1

        # AppCompat telemetry/inventory
        Write-Text -HeaderType 3 -Text "- Local Machine App telemetry."
        Add-Reg -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat" -Name "AITEnable" -Type "DWord" -Value 0
        Add-Reg -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat" -Name "DisableInventory" -Type "DWord" -Value 1
        Add-Reg -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat" -Name "DisableUAR" -Type "DWord" -Value 1



        Write-Text -HeaderType 2 -Text "Turning off telemetry scheduled tasks:"
            Start-Sleep -s 3
            $ScheduledTasks = @(
                "WebExperience"                         # Windows Web Experience Pack background task
                "AitAgent"                              # Application Impact Telemetry
                "AnalyzeSystem"                         # Windows troubleshooting analysis task
                "Automatic App Update"                  # Microsoft Store automatic app updates
                "BthSQM"                                # Bluetooth CEIP telemetry task
                "Consolidator"                          # Customer Experience Improvement Program (CEIP)
                "CreateObjectTask"                      # Windows feedback/telemetry object creation
                "Diagnostics"                           # Windows diagnostics data collection
                "DmClient"                              # Device Management client (telemetry)
                "DmClientOnScenarioDownload"            # Device Management triggered telemetry download
                "DsSvcCleanup"                          # Data Sharing Service cleanup
                "EnableLicenseAcquisition"              # Windows Store license acquisition
                "FamilySafetyMonitor"                   # Microsoft Family Safety monitoring
                "FamilySafetyMonitorToastTask"          # Family Safety notifications
                "FamilySafetyRefresh"                   # Family Safety sync
                "FamilySafetyRefreshTask"               # Family Safety refresh task
                "FamilySafetyUpload"                    # Family Safety upload task
                "File History (maintenance mode)"       # File History background maintenance
                "GatherNetworkInfo"                     # Network data collection
                "KernelCeipTask"                        # Kernel Customer Experience Improvement
                "License Validation"                    # Store license validation
                "LicenseAcquisition"                    # Microsoft Store license acquisition
                "LoginCheck"                            # Windows Account login validation
                "Microsoft Compatibility Appraiser"     # Windows compatibility telemetry scan
                "Microsoft-Windows-DiskDiagnosticDataCollector" # Disk diagnostic telemetry
                "ProgramDataUpdater"                    # Application telemetry updater
                "Proxy"                                 # Windows Update proxy check task
                "QueueReporting"                        # Error Reporting queue upload
                "RecommendedTroubleshootingScanner"     # Automatic troubleshooting scan
                "Registration"                          # Windows license registration
                "Scheduled"                             # Windows Update scheduled scan
                "SmartScreenSpecific"                   # Windows Defender SmartScreen telemetry
                "Sqm-Tasks"                             # Software Quality Metrics (CEIP)
                "StartupAppTask"                        # Startup app impact telemetry
                "TempSignedLicenseExchange"             # Temporary store license exchange
                "Uploader"                              # Telemetry uploader task
                "UsbCeip"                               # USB telemetry CEIP task
                "WinSAT"                                # Windows System Assessment Tool
                "XblGameSaveTask"                       # Xbox Live game save sync
                "PcaPatchDbTask"                        # Program Compatibility Assistant patch task
                )

            foreach ($TaskName in $ScheduledTasks) {
                $task = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
                if ($task -and $task.State -ne "Disabled") {
                    Write-Text -HeaderType 3 -Text "- $TaskName."
                    try {Disable-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue | Out-Null} catch {}
                    Start-Sleep -Milliseconds 500}}
            Start-Sleep -Seconds 3
    

    # Disabling services
   Write-Text -HeaderType 2 -Text "Turning off telemetry startup services:"
    Start-Sleep -s 3

        $Services = @(
            "diagnosticshub.standardcollector.service" # Microsoft (R) Diagnostics Hub Standard Collector Service
            "DiagTrack"                                # Diagnostics Tracking Service
            "dmwappushservice"                         # WAP Push Message Routing Service (see known issues)
            "lfsvc"                                    # Geolocation Service
            "MapsBroker"                               # Downloaded Maps Manager
            "ndu"                                      # Windows Network Data Usage Monitor
            "NetTcpPortSharing"                        # Net.Tcp Port Sharing Service
            "SSDPSRV"                                  # SSDP Discovers networked devices and services using the SSDP discovery protocol (e.g., UPnP devices)
            "RemoteAccess"                             # Routing and Remote Access
            "RemoteRegistry"                           # Remote Registry
            "SharedAccess"                             # Internet Connection Sharing (ICS)
            "TrkWks"                                   # Distributed Link Tracking Client
            "WbioSrvc"                                 # Windows Biometric Service (required for Fingerprint reader / facial detection)
            "WMPNetworkSvc"                            # Windows Media Player Network Sharing Service
            "XblAuthManager"                           # Xbox Live Auth Manager
            "XblGameSave"                              # Xbox Live Game Save Service
            "XboxNetApiSvc"                            # Xbox Live Networking Service
            "XboxGipSvc"                               # Xbox Accessory Management Service
        )

        foreach ($ServiceName in $Services) {
            try {   $svc = Get-Service -Name $ServiceName -ErrorAction Stop
                
                    if ($svc.StartType -ne 'Disabled') {
                        Write-Text -HeaderType 3 -Text "- Disabling: $ServiceName."
                        Set-Service -Name $ServiceName -StartupType Disabled -ErrorAction SilentlyContinue}} 
                    catch {Write-Text -HeaderType 3 -Text "- Service not found: $ServiceName (skipped)."}}
        
        Write-Text -HeaderType 2 -Text "Changes Complete!"

    