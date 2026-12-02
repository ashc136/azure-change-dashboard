// Azure Change Dashboard
// Bicep version of azuredeploy.json for teams that manage Azure with IaC.
// Deploys a shared Azure Monitor Workbook showing Azure resource, access (RBAC, Entra ID, PIM)
// and health changes across the tenant.

targetScope = 'resourceGroup'

@description('Name shown in Azure Monitor > Workbooks.')
param workbookDisplayName string = 'Azure Change Dashboard'

@description('Region for the workbook resource. The dashboard queries all subscriptions the viewer can read.')
param location string = resourceGroup().location

@description('Optional. Resource ID of a Log Analytics workspace that receives Microsoft Entra ID AuditLogs. Leave blank to pick it inside the dashboard.')
param logAnalyticsWorkspaceId string = ''

@description('Default time zone for the "Changes per hour" chart as an offset from UTC, e.g. 10h, -5h, 330m.')
param utcOffset string = '0h'

@description('Regex matched against resource group names by the "Production only" filter.')
param productionRgPattern string = '(?i)(^|[-_])(prd|prod|production)([-_]|$)'

@description('Optional. Comma separated resource types hidden by default.')
param excludedResourceTypes string = ''

@description('Optional. Users or groups (object IDs) to grant Workbook Reader on this workbook.')
param viewerPrincipalIds array = []

@allowed([
  'User'
  'Group'
])
param viewerPrincipalType string = 'Group'

param tags object = {}

var workbookReaderRoleId = 'b279062a-9be3-42a0-92ae-8b3cf002ec4d'
var prodPatternEscaped = replace(replace(productionRgPattern, '\\', '\\\\'), '"', '\\"')
var excludedTypesClean = toLower(replace(replace(excludedResourceTypes, ' ', ''), '"', ''))

var workbookContent = replace(
  replace(
    replace(
      replace(loadTextContent('workbook.template.json'), '__WORKSPACE__', trim(logAnalyticsWorkspaceId)),
      '__UTC_OFFSET__',
      utcOffset
    ),
    '__PROD_PATTERN__',
    prodPatternEscaped
  ),
  '__EXCLUDE_TYPES__',
  excludedTypesClean
)

resource workbook 'Microsoft.Insights/workbooks@2023-06-01' = {
  name: guid(resourceGroup().id, 'azure-change-dashboard')
  location: location
  kind: 'shared'
  tags: tags
  properties: {
    displayName: workbookDisplayName
    category: 'workbook'
    sourceId: 'azure monitor'
    version: 'Notebook/1.0'
    serializedData: workbookContent
  }
}

resource viewerAccess 'Microsoft.Authorization/roleAssignments@2022-04-01' = [
  for principalId in filter(viewerPrincipalIds, p => !empty(p)): {
    name: guid(workbook.id, principalId, workbookReaderRoleId)
    scope: workbook
    properties: {
      roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', workbookReaderRoleId)
      principalId: principalId
      principalType: viewerPrincipalType
    }
  }
]

output workbookId string = workbook.id
output portalUrl string = '${environment().portal}/#@${tenant().tenantId}/resource${workbook.id}/workbook'
