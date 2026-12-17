$Company = [Environment]::GetEnvironmentVariable('company', 'User')
$PrinterScriptUrl = $null
$ScriptExecuterUrl = $null
$Action1AgentUrl = $null
$BitdefenderUrl = $null

if (-not [string]::IsNullOrWhiteSpace($Company)) {
    $PrinterScriptUrl = [Environment]::GetEnvironmentVariable('DEPLOY_PRINTER_SCRIPT_URL', 'User')
    $ScriptExecuterUrl = [Environment]::GetEnvironmentVariable('DEPLOY_SCRIPT_EXECUTER_URL', 'User')
    $Action1AgentUrl = [Environment]::GetEnvironmentVariable('DEPLOY_ACTION1_AGENT_URL', 'User')
    $BitdefenderUrl = [Environment]::GetEnvironmentVariable('DEPLOY_BITDEFENDER_URL', 'User')
}

Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process -Force

# System preparation

foreach ($ConfiguredUrl in @($PrinterScriptUrl, $ScriptExecuterUrl, $Action1AgentUrl, $BitdefenderUrl)) {
    if ([string]::IsNullOrWhiteSpace($ConfiguredUrl)) {continue}
    $ParsedUrl = $null
    if (-not [Uri]::TryCreate($ConfiguredUrl, [UriKind]::Absolute, [ref]$ParsedUrl) -or $ParsedUrl.Scheme -ne 'https') {
        throw 'Company download URLs must be absolute HTTPS URLs.'
    }
}

# Ensure admin rights
$IsAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $IsAdmin) {
    $ScriptUrl = 'https://raw.githubusercontent.com/Andreas6920/Desktop-Deployment/refs/heads/main/Desktop-Deployment.ps1'
    $ScriptName = Split-Path -Leaf ([Uri]$ScriptUrl).AbsolutePath
    $ScriptFile = Join-Path $env:TEMP ("{0}-{1}" -f [Guid]::NewGuid(), $ScriptName)

    Invoke-RestMethod -Uri $ScriptUrl -OutFile $ScriptFile -UseBasicParsing -ErrorAction Stop

    $Arguments = @(
        '-NoProfile'
        '-ExecutionPolicy', 'Bypass'
        '-File', "`"$ScriptFile`""
    )

    Start-Process -FilePath 'powershell.exe' -Verb RunAs -ArgumentList $Arguments -ErrorAction Stop
    exit
}

# Timestamps for actions
        Function Get-LogDate {return (Get-Date -f "[yyyy/MM/dd HH:mm:ss]")}
# Introduction
        Write-Host "$(Get-LogDate)`tConfiguration Starts" -f Green

# Internet connection setup

    # Verify internet connection
        Write-Host "$(Get-LogDate)`t    Awaiting Internet Conenction" -ForegroundColor Green -NoNewline
        do{Write-Host "." -ForegroundColor Green -NoNewline; Start-Sleep -Seconds 3}until((Test-Connection github.com -Quiet) -eq $true)
        Write-host " [VERIFIED]" -ForegroundColor Green

    # Opgrader TLS
        Write-Host "$(Get-LogDate)`t    Upgrading TLS Protocol." -ForegroundColor Green
        [System.Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 -bor ([System.Net.ServicePointManager]::SecurityProtocol)

    # Set DNS to cloudflare for optimized performance
        Write-Host "$(Get-LogDate)`t    Seting DNS to Cloudflare for faster connections." -ForegroundColor Green
        Start-Job -ScriptBlock {
            $nic = (Test-NetConnection -ComputerName www.google.com).InterfaceAlias
            Set-DnsClientServerAddress -InterfaceAlias $nic -ServerAddresses "1.1.1.1,1.0.0.1"} | Out-Null
            do{Start-Sleep -Seconds 3}until((Test-Connection google.com -Quiet) -eq $true)

# Rename PC

   Invoke-RestMethod -Uri "https://raw.githubusercontent.com/Andreas6920/Other/refs/heads/main/scripts/Rename-PC.ps1" | Invoke-Expression
   Rename-PC

# WinOptimizer

    # Run optimizer script
        Invoke-RestMethod -Uri "https://raw.githubusercontent.com/Andreas6920/WinOptimizer/refs/heads/main/Winoptimizer.ps1" | Invoke-Expression
        Start-WinSettings
        Start-WinAntiBloat
        Start-WinSecurity

# Install Apps (From WinOptimizer script)

    Install-App -Name "Office, Chrome, 7zip, VLC"

# Activate Windows and Office as a job in the background
    Write-Host "$(Get-LogDate)`t    Microsoft Activation:" -f Green
    Write-Host "$(Get-LogDate)`t        - Starting activation in the background." -f Yellow
    Start-Job -Name "Windows & Office Activation" -ScriptBlock {
        $Url = "https://raw.githubusercontent.com/Andreas6920/Other/refs/heads/main/scripts/Get-ActivatedWindows.ps1"
        Invoke-RestMethod -Uri $Url | Invoke-Expression
        $Url = "https://raw.githubusercontent.com/Andreas6920/Other/refs/heads/main/scripts/Get-ActivatedOffice.ps1"
        Invoke-RestMethod -Uri $Url | Invoke-Expression
    } | Out-Null

# Install Printers
    if (-not [string]::IsNullOrWhiteSpace($PrinterScriptUrl)) {
    Write-Host "$(Get-LogDate)`t    Printer installation:" -f Green
    # Install Printer module
    irm "https://raw.githubusercontent.com/Andreas6920/print_project/refs/heads/main/print-module.psm1"  | iex;
    # Download Printer script
    $file = Join-Path $env:TEMP 'Install-Printers.ps1'
    (New-Object net.webclient).DownloadFile($PrinterScriptUrl, $file)
    # Execute Printer script
    . $file}

# Install Script Executer
    if (-not [string]::IsNullOrWhiteSpace($ScriptExecuterUrl)) {
    Write-Host "$(Get-LogDate)`t    Script installation:" -f Green
    # Download ScriptExecuter script
    $file = Join-Path $env:TEMP 'Start-ScriptExecuter.ps1'
    (New-Object net.webclient).DownloadFile($ScriptExecuterUrl, $file)
    # Execute ScriptExecuter script
    . $file
    Start-ScriptExecuter -Install
    Start-ScriptExecuter -Test}

# Install Action1
    if (-not [string]::IsNullOrWhiteSpace($Action1AgentUrl)) {
        Write-Host "$(Get-LogDate)`t    Installing Action1.." -ForegroundColor Green
        $file = Join-Path $env:TEMP 'Install-Action1.msi'
        (New-Object net.webclient).DownloadFile($Action1AgentUrl, $file)
        $AgentProcess = Start-Process -FilePath 'msiexec.exe' -ArgumentList "/i `"$file`" /quiet /norestart" -Wait -PassThru -ErrorAction Stop
        if ($AgentProcess.ExitCode -notin @(0, 1641, 3010)) {throw "Action1 installation failed with exit code $($AgentProcess.ExitCode)."}
        Write-Host 'Waiting for agent service.' -NoNewline
        $AgentService = Get-Service -Name 'Action1 Agent' -ErrorAction SilentlyContinue
        $WaitedSeconds = 0
        while (-not $AgentService -and $WaitedSeconds -lt 30) {
            Start-Sleep -Seconds 1
            Write-Host '.' -NoNewline
            $WaitedSeconds++
            $AgentService = Get-Service -Name 'Action1 Agent' -ErrorAction SilentlyContinue
        }
        if (-not $AgentService) {
            Write-Host ' Failed.' -ForegroundColor Red
            throw 'Action1 Agent service was not found within 30 seconds.'
        }
        Write-Host ' Verified.' -ForegroundColor Yellow}

# Bitdefender
if (-not [string]::IsNullOrWhiteSpace($BitdefenderUrl)) {
    Write-Host "$(Get-LogDate)`t    Installing Bitdefender Total Security.." -ForegroundColor Green
    $BitdefenderFile = Join-Path $env:TEMP ("BitdefenderSecurity-{0}.exe" -f [Guid]::NewGuid())
    Invoke-RestMethod -Uri $BitdefenderUrl -OutFile $BitdefenderFile -UseBasicParsing -ErrorAction Stop
    Start-Process -FilePath $BitdefenderFile -ErrorAction Stop
}
else {Write-Host "$(Get-LogDate)`t    Skipping Bitdefender: company configuration missing." -f Yellow}

# Desktop shortcuts
    Write-Host "$(Get-LogDate)`t    Removing desktop icons:" -ForegroundColor Green

    # Remove shortcuts
        Write-Host "$(Get-LogDate)`t        - Removing." -ForegroundColor Yellow
        Remove-Item -Path "$env:SystemDrive\Users\Public\Desktop\*.lnk" -Confirm:$False -ErrorAction SilentlyContinue
        Remove-Item -Path "$env:SystemDrive\Users\$Env:username\Desktop\*.lnk" -Confirm:$False -ErrorAction SilentlyContinue

    # Add new shortcuts
        Write-Host "$(Get-LogDate)`t        - Adding the new ones." -ForegroundColor Yellow
        $Shortcuts = @( "C:\ProgramData\Microsoft\Windows\Start Menu\Programs\Google Chrome.lnk",
                        "C:\ProgramData\Microsoft\Windows\Start Menu\Programs\Outlook (classic).lnk",
                        "C:\ProgramData\Microsoft\Windows\Start Menu\Programs\Word.lnk",
                        "C:\ProgramData\Microsoft\Windows\Start Menu\Programs\Excel.lnk")
        foreach ($Shortcut in $Shortcuts) {
            Copy-Item -Path $Shortcut -Destination "$env:SystemDrive\Users\$Env:username\Desktop\" -Force -ErrorAction SilentlyContinue
            Start-Sleep -Seconds 2}

# Taskbar Shortcuts

    # Prepare provisioning folder + destination file
        $TaskbarLayoutFolder = Join-Path $env:ProgramData "provisioning"
        if (-not (Test-Path $TaskbarLayoutFolder)) {New-Item -Path $TaskbarLayoutFolder -ItemType Directory -Force | Out-Null}

    # Download the XML directly to destination
        $link = "https://raw.githubusercontent.com/Andreas6920/deploy-project/refs/heads/main/resources/TaskbarLayout-project.xml"
        $TaskbarLayoutFile = Join-Path $TaskbarLayoutFolder "taskbar_layout.xml"
        Invoke-WebRequest -Uri $link -OutFile $TaskbarLayoutFile -UseBasicParsing

    # Registry settings
        $regPath = "SOFTWARE\Policies\Microsoft\Windows\Explorer"
        $settings = @(
            @{
                Name = "StartLayoutFile"
                Value = $TaskbarLayoutFile
                Type = [Microsoft.Win32.RegistryValueKind]::ExpandString
            },
            @{
                Name = "LockedStartLayout"
                Value = 1
                Type = [Microsoft.Win32.RegistryValueKind]::DWord
            }
        )

        $registry = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($regPath, $true)
        if ($null -eq $registry) {$registry = [Microsoft.Win32.Registry]::LocalMachine.CreateSubKey($regPath, $true)}

        foreach ($setting in $settings) {$registry.SetValue($setting.Name, $setting.Value, $setting.Type)}

        $registry.Dispose()
        Stop-Process -Name "Explorer"
        Start-Sleep -Seconds 10

# Finish installation
    Write-Host "$(Get-LogDate)`t    Checking the background tasks:" -ForegroundColor Green
    Write-Host "$(Get-LogDate)`t        - Activation script:`t" -ForegroundColor Yellow -NoNewline
    Wait-Job -Name "Windows & Office Activation" | Out-Null
    Write-Host "[COMPLETE]" -ForegroundColor Yellow

Add-Type -AssemblyName PresentationFramework
[System.Windows.MessageBox]::Show("Deployment scriptet er nu fuldendt.", "Deployment Script", "OK", "Information")