[CmdletBinding()]
param()

$os = Get-CimInstance -ClassName Win32_OperatingSystem
$cpu = Get-CimInstance -ClassName Win32_Processor | Select-Object -First 1
$computer = Get-CimInstance -ClassName Win32_ComputerSystem

$uptime = (Get-Date) - $os.LastBootUpTime

$totalMemoryGB = [math]::Round(
    $computer.TotalPhysicalMemory / 1GB, 2
)

$freeMemoryGB = [math]::Round(
    $os.FreePhysicalMemory * 1KB / 1GB, 2
)

$usedMemoryGB = [math]::Round(
    $totalMemoryGB - $freeMemoryGB, 2
)

$memoryUsedPercent = if ($totalMemoryGB -gt 0) {
    [math]::Round(
        ($usedMemoryGB / $totalMemoryGB) * 100, 1
    )
}
else {
    0
}

$status = if ($memoryUsedPercent -ge 90) {
    'Critical'
}
elseif ($memoryUsedPercent -ge 80) {
    'Warning'
}
else {
    'Healthy'
}

[pscustomobject]@{
    Category          = 'System'
    ComputerName      = $env:COMPUTERNAME
    Manufacturer      = $computer.Manufacturer
    Model             = $computer.Model
    OperatingSystem   = $os.Caption
    OSVersion         = $os.Version
    LastBootTime      = $os.LastBootUpTime
    Uptime            = '{0}d {1}h {2}m' -f $uptime.Days, $uptime.Hours, $uptime.Minutes
    Processor         = $cpu.Name
    LogicalProcessors = $cpu.NumberOfLogicalProcessors
    TotalMemoryGB     = $totalMemoryGB
    UsedMemoryGB      = $usedMemoryGB
    MemoryUsedPercent = $memoryUsedPercent
    Status            = $status
}
