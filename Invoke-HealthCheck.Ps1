[CmdletBinding()]
param(
    [ValidateSet('Console', 'Csv', 'Html', 'All')]
    [string]$OutputFormat = 'All',

    [string]$OutputPath = (Join-Path $PSScriptRoot 'reports'),

    [ValidateRange(1, 720)]
    [int]$EventHours = 24,

    [switch]$SkipEventLogs
)

# Stop on terminating errors so they can be caught below.
$ErrorActionPreference = 'Stop'

# Basic report information
$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$computerName = $env:COMPUTERNAME

# Create the reports directory if it does not exist.
if (-not (Test-Path -Path $OutputPath)) {
    New-Item -Path $OutputPath -ItemType Directory -Force | Out-Null
}

$reportBase = Join-Path $OutputPath "$computerName-health-$timestamp"
