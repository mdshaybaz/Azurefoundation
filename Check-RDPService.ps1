# Check if RDP Service is Running on a VM
# This script checks the status of the Remote Desktop Protocol (RDP) service
# and provides detailed information about its state

param(
    [string]$ComputerName = $env:COMPUTERNAME,
    [switch]$Verbose
)

function Check-RDPService {
    param(
        [string]$Computer,
        [switch]$VerboseOutput
    )

    try {
        # Get the RDP service (Terminal Services)
        $rdpService = Get-Service -Name "TermService" -ComputerName $Computer -ErrorAction Stop
        
        $serviceStatus = $rdpService.Status
        $serviceStartType = $rdpService.StartType
        
        # Create output object
        $result = [PSCustomObject]@{
            ComputerName = $Computer
            ServiceName  = $rdpService.Name
            DisplayName  = $rdpService.DisplayName
            Status       = $serviceStatus
            StartType    = $serviceStartType
            IsRunning    = $serviceStatus -eq "Running"
            Timestamp    = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        }
        
        return $result
    }
    catch {
        Write-Error "Failed to check RDP service on $Computer : $_"
        return $null
    }
}

function Out-RDPStatus {
    param(
        [PSCustomObject]$StatusObject,
        [switch]$VerboseOutput
    )

    if ($null -eq $StatusObject) {
        return
    }

    $emoji = if ($StatusObject.IsRunning) { "✓" } else { "✗" }
    
    Write-Host "$emoji RDP Service Status on $($StatusObject.ComputerName)" -ForegroundColor Cyan
    Write-Host "  Service Name : $($StatusObject.ServiceName)" -ForegroundColor Gray
    Write-Host "  Display Name : $($StatusObject.DisplayName)" -ForegroundColor Gray
    Write-Host "  Status       : $($StatusObject.Status)" -ForegroundColor $(if ($StatusObject.IsRunning) { "Green" } else { "Red" })
    Write-Host "  Start Type   : $($StatusObject.StartType)" -ForegroundColor Gray
    Write-Host "  Running      : $($StatusObject.IsRunning)" -ForegroundColor $(if ($StatusObject.IsRunning) { "Green" } else { "Red" })
    Write-Host "  Checked At   : $($StatusObject.Timestamp)" -ForegroundColor Gray
}

# Main execution
$rdpStatus = Check-RDPService -Computer $ComputerName -VerboseOutput $Verbose

if ($rdpStatus) {
    Out-RDPStatus -StatusObject $rdpStatus -VerboseOutput $Verbose
    
    # Exit codes for scripting
    if ($rdpStatus.IsRunning) {
        exit 0  # Success - RDP is running
    } else {
        exit 1  # RDP is not running
    }
} else {
    exit 2  # Error checking service
}