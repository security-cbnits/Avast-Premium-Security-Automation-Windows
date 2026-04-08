param(
    [Parameter(Mandatory = $true)]
    [string]$InstallerPath,

    [string]$InstallerArguments = "/silent /install /norestart",

    [int]$PostInstallWaitSec = 120
)

# ======================================================
# LOGGING
# ======================================================

function Write-Log {
    param(
        [string]$Message,
        [ValidateSet("INFO", "WARN", "ERROR", "SUCCESS", "STEP")]
        [string]$Level = "INFO"
    )

    $ts = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $color = @{
        INFO = "Cyan"; WARN = "DarkYellow"; ERROR = "Red"; SUCCESS = "Green"; STEP = "Yellow"
    }[$Level]

    Write-Host "[$ts] [$Level] $Message" -ForegroundColor $color
}

# ======================================================
# SERVICE DEFINITIONS
# ======================================================

function Get-AvastCoreServices {
    return @(
        @{ Name = "Avast Antivirus"; Label = "Antivirus" },
        @{ Name = "Avast Firewall Service"; Label = "Firewall" },
        @{ Name = "Avast Tools"; Label = "Core Tools" }
    )
}

# ======================================================
# VALIDATIONS
# ======================================================

function Test-AvastServices {
    $allOk = $true

    foreach ($svcDef in (Get-AvastCoreServices)) {

        $svc = Get-Service -DisplayName $svcDef.Name -ErrorAction SilentlyContinue

        if (-not $svc) {
            Write-Log "$($svcDef.Label) service not found." ERROR
            $allOk = $false
            continue
        }

        if ($svc.Status -eq "Running") {
            Write-Log "$($svcDef.Label) is running" SUCCESS
        }
        else {
            Write-Log "$($svcDef.Label) is $($svc.Status). Attempting start..." WARN
            try {
                Start-Service -Name $svc.Name -ErrorAction Stop
                Start-Sleep 5
                $svc.Refresh()

                if ($svc.Status -eq "Running") {
                    Write-Log "$($svcDef.Label) started successfully" SUCCESS
                }
                else {
                    Write-Log "$($svcDef.Label) failed to start" ERROR
                    $allOk = $false
                }
            }
            catch {
                Write-Log "Error starting $($svcDef.Label): $($_.Exception.Message)" ERROR
                $allOk = $false
            }
        }
    }

    return $allOk
}

function Test-AvastPath {
    $paths = @(
        "C:\Program Files\Avast Software\Avast",
        "C:\Program Files (x86)\Avast Software\Avast"
    )

    foreach ($p in $paths) {
        if (Test-Path $p) {
            Write-Log "Installation path found: $p" SUCCESS
            return $true
        }
    }

    Write-Log "Avast installation folder not found" ERROR
    return $false
}

function Get-AvastVersion {
    try {
        $reg = Get-ItemProperty -Path "HKLM:\SOFTWARE\AVAST Software\Avast" -ErrorAction Stop
        if ($reg.Version) {
            Write-Log "Avast Version Installed: $($reg.Version)" SUCCESS
            return $true
        }
    }
    catch {
        Write-Log "Unable to fetch Avast version" WARN
    }

    return $false
}

function Test-WindowsSecurityCenter {
    try {
        $av = Get-CimInstance -Namespace root/SecurityCenter2 -Class AntiVirusProduct
    }
    catch {
        Write-Log "Unable to query Windows Security Center" WARN
        return $false
    }

    $match = $av | Where-Object { $_.displayName -like "*Avast*" }

    if ($match) {
        foreach ($p in $match) {
            $state = ('0x{0:X6}' -f ([uint32]$p.productState))
            Write-Log "WSC: $($p.displayName) (State=$state)" INFO
        }

        Write-Log "Avast registered in Windows Security Center" SUCCESS
        return $true
    }

    Write-Log "Avast not found in Windows Security Center" ERROR
    return $false
}

# ======================================================
# INSTALLATION
# ======================================================

Write-Log "Installing Avast Premium Security..." STEP

if (-not (Test-Path $InstallerPath)) {
    Write-Log "Installer not found at: $InstallerPath" ERROR
    exit 1
}

$process = Start-Process $InstallerPath `
    -ArgumentList $InstallerArguments `
    -Wait -PassThru

if ($process.ExitCode -notin @(0, 3010)) {
    Write-Log "Installation failed: $($process.ExitCode)" ERROR
    exit $process.ExitCode
}

Write-Log "Installation completed" SUCCESS

# ======================================================
# WAIT
# ======================================================

Write-Log "Waiting for services to initialize..." STEP
Start-Sleep -Seconds $PostInstallWaitSec

# ======================================================
# FINAL VALIDATION
# ======================================================

Write-Log "Validating installation..." STEP

$allOk = $true

$allOk = (Test-AvastServices) -and $allOk
$allOk = (Test-AvastPath) -and $allOk
$allOk = (Get-AvastVersion) -and $allOk
$allOk = (Test-WindowsSecurityCenter) -and $allOk

if ($allOk) {
    Write-Log "Post-install validation PASSED" SUCCESS
}
else {
    Write-Log "Post-install validation FAILED" ERROR
    exit 1
}

exit 0