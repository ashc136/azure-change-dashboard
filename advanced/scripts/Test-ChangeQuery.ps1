<#
.SYNOPSIS
    Quick sanity check: runs the same Resource Graph query the dashboard uses
    and prints the last 24 hours of Azure resource changes.

.EXAMPLE
    Connect-AzAccount
    ./Test-ChangeQuery.ps1 -Hours 24
#>
param(
    [int]$Hours = 24,
    [switch]$IncludeSystem
)

if (-not (Get-Module -ListAvailable Az.ResourceGraph)) {
    Install-Module Az.ResourceGraph -Scope CurrentUser -Force
}

$systemFilter = if ($IncludeSystem) { '' } else { "| where changedBy !~ 'System'" }

$query = @"
resourcechanges
| extend changeTime = todatetime(properties.changeAttributes.timestamp),
         changeType = tostring(properties.changeType),
         changedBy = tostring(properties.changeAttributes.changedBy),
         clientType = tostring(properties.changeAttributes.clientType),
         operation = tostring(properties.changeAttributes.operation),
         targetResourceId = tostring(properties.targetResourceId)
| where changeTime > ago(${Hours}h)
$systemFilter
| project changeTime, changeType, changedBy, clientType, operation, targetResourceId
| order by changeTime desc
"@

$results = @()
$skipToken = $null
do {
    $page = if ($skipToken) {
        Search-AzGraph -Query $query -First 1000 -SkipToken $skipToken -UseTenantScope
    } else {
        Search-AzGraph -Query $query -First 1000 -UseTenantScope
    }
    $results += $page.Data
    $skipToken = $page.SkipToken
} while ($skipToken)

Write-Host "Changes in the last $Hours hours: $($results.Count)" -ForegroundColor Cyan
$results | Group-Object changeType | Select-Object Name, Count | Format-Table
$results | Select-Object -First 25 | Format-Table changeTime, changeType, changedBy, clientType, targetResourceId -AutoSize
