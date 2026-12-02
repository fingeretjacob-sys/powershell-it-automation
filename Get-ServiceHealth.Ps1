[CmdletBinding()]
param(
    [string[]]$ServiceName = @(
        'Dhcp',
        'Dnscache',
        'EventLog',
        'Winmgmt',
        'wuauserv',
        'Spooler'
    )
)

foreach ($name in $ServiceName) {

    $service = Get-Service `
        -Name $name `
        -ErrorAction SilentlyContinue

    if (-not $service) {

        [pscustomobject]@{
            Category    = 'Service'
            ServiceName = $name
            DisplayName = $null
            StartType   = $null
            State       = 'NotFound'
            Status      = 'Warning'
        }

        continue
    }

    $cim = Get-CimInstance `
        -ClassName Win32_Service `
        -Filter "Name='$($service.Name)'" `
        -ErrorAction SilentlyContinue

    $isAutomatic = $cim.StartMode -eq 'Auto'

    $status = if (
        $isAutomatic -and
        $service.Status -ne 'Running'
    ) {
        'Critical'
    }
    elseif ($service.Status -ne 'Running') {
        'Warning'
    }
    else {
        'Healthy'
    }

    [pscustomobject]@{
        Category    = 'Service'
        ServiceName = $service.Name
        DisplayName = $service.DisplayName
        StartType   = $cim.StartMode
        State       = $service.Status.ToString()
        Status      = $status
    }
}