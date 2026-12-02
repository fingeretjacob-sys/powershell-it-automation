[CmdletBinding()]
param(
    [ValidateRange(1,99)]
    [int]$WarningPercentFree = 20,

    [ValidateRange(1,99)]
    [int]$CriticalPercentFree = 10
)

if ($CriticalPercentFree -ge $WarningPercentFree) {
    throw 'CriticalPercentFree must be lower than WarningPercentFree.'
}

Get-CimInstance -ClassName Win32_LogicalDisk -Filter 'DriveType = 3' |
ForEach-Object {

    $totalGB = [math]::Round(
        $_.Size / 1GB, 2
    )

    $freeGB = [math]::Round(
        $_.FreeSpace / 1GB, 2
    )

    $freePercent = if ($_.Size -gt 0) {
        [math]::Round(
            ($_.FreeSpace / $_.Size) * 100, 1
        )
    }
    else {
        0
    }

    $status = if ($freePercent -lt $CriticalPercentFree) {
        'Critical'
    }
    elseif ($freePercent -lt $WarningPercentFree) {
        'Warning'
    }
    else {
        'Healthy'
    }

    [pscustomobject]@{
        Category    = 'Storage'
        Drive       = $_.DeviceID
        VolumeName  = $_.VolumeName
        TotalGB     = $totalGB
        UsedGB      = [math]::Round($totalGB - $freeGB, 2)
        FreeGB      = $freeGB
        FreePercent = $freePercent
        Status      = $status
    }
}
