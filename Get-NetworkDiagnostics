[CmdletBinding()]
param(
    [string]$TestHost = 'www.microsoft.com',

    [ValidateRange(1,65535)]
    [int]$Port = 443
)

$configs = Get-NetIPConfiguration | Where-Object {
    $_.NetAdapter.Status -eq 'Up' -and $_.IPv4Address
}

$dnsPassed = $false

try {
    $null = Resolve-DnsName `
        -Name $TestHost `
        -ErrorAction Stop

    $dnsPassed = $true
}
catch {}

$portTest = Test-NetConnection `
    -ComputerName $TestHost `
    -Port $Port `
    -WarningAction SilentlyContinue

$gatewayPassed = $false

foreach ($config in $configs) {

    $gatewayAddress = $config.IPv4DefaultGateway.NextHop

    if ($gatewayAddress) {
        $gatewayPassed = Test-Connection `
            -ComputerName $gatewayAddress `
            -Count 1 `
            -Quiet `
            -ErrorAction SilentlyContinue
    }

    [pscustomobject]@{
        Category          = 'Network'
        InterfaceAlias    = $config.InterfaceAlias
        AdapterName       = $config.NetAdapter.InterfaceDescription
        IPv4Address       = ($config.IPv4Address.IPAddress -join ', ')
        DefaultGateway    = $gatewayAddress
        DnsServers        = ($config.DNSServer.ServerAddresses -join ', ')

        GatewayTest       = if ($gatewayPassed) {
            'Pass'
        }
        else {
            'Fail'
        }

        DnsResolutionTest = if ($dnsPassed) {
            'Pass'
        }
        else {
            'Fail'
        }

        PortTest = if ($portTest.TcpTestSucceeded) {
            'Pass'
        }
        else {
            'Fail'
        }

        TestedEndpoint = "${TestHost}:$Port"

        Status = if (
            $gatewayPassed -and
            $dnsPassed -and
            $portTest.TcpTestSucceeded
        ) {
            'Healthy'
        }
        else {
            'Warning'
        }
    }
}

if (-not $configs) {

    [pscustomobject]@{
        Category          = 'Network'
        InterfaceAlias    = $null
        AdapterName       = $null
        IPv4Address       = $null
        DefaultGateway    = $null
        DnsServers        = $null
        GatewayTest       = 'Fail'

        DnsResolutionTest = if ($dnsPassed) {
            'Pass'
        }
        else {
            'Fail'
        }

        PortTest = if ($portTest.TcpTestSucceeded) {
            'Pass'
        }
        else {
            'Fail'
        }

        TestedEndpoint = "${TestHost}:$Port"
        Status         = 'Critical'
    }
}