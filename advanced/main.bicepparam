using 'main.bicep'

param workbookDisplayName = 'Azure Change Dashboard'

// Optional: Log Analytics workspace with Entra ID AuditLogs
// az graph query -q "resources | where type =~ 'microsoft.operationalinsights/workspaces' | project name, id"
param logAnalyticsWorkspaceId = ''

// Time zone for the hourly chart, e.g. '10h' (AEST), '0h' (UTC), '-5h' (EST), '330m' (IST)
param utcOffset = '0h'

param productionRgPattern = '(?i)(^|[-_])(prd|prod|production)([-_]|$)'

// e.g. 'microsoft.compute/snapshots,microsoft.insights/workbooks'
param excludedResourceTypes = ''

// Entra object IDs of users or groups to grant Workbook Reader
param viewerPrincipalIds = []
param viewerPrincipalType = 'Group'

param tags = {
  Workload: 'Governance'
  Purpose: 'ChangeDashboard'
  ManagedBy: 'Bicep'
}
