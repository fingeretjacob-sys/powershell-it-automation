[CmdletBinding()]
param(
    [ValidateRange(1,720)]
    [int]$Hours = 24,

    [ValidateRange(1,1000)]
    [int]$MaxEvents = 100,

    [string[]]$LogName = @(
        'System',
        'Application'
    )
)

$startTime = (Get-Date).AddHours(-$Hours)

foreach ($log in $LogName) {

    try {

        Get-WinEvent -FilterHashtable @{
            LogName   = $log
            StartTime = $startTime
            Level     = 1,2
        } -MaxEvents $MaxEvents `
          -ErrorAction Stop |

        ForEach-Object {

            [pscustomobject]@{
                Category    = 'EventLog'
                LogName     = $_.LogName
                TimeCreated = $_.TimeCreated
                EventID     = $_.Id
                Level       = $_.LevelDisplayName
                Provider    = $_.ProviderName

                Message = (
                    $_.Message -replace '\s+', ' '
                ).Trim()

                Status = if ($_.Level -eq 1) {
                    'Critical'
                }
                else {
                    'Warning'
                }
            }
        }
    }
    catch {

        Write-Warning `
            "Unable to read $log log: $($_.Exception.Message)"
    }
}