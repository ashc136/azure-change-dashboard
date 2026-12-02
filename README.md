# Azure Change Dashboard

**See every change in your Azure tenant from the last 24 hours on one page:** resource creates, updates and deletes, who made them and how, role assignments, Entra ID changes, PIM activations and platform health.

A single Azure Monitor Workbook. No agents, no backend and nothing to run or maintain. Every query runs live with the viewer's own permissions. See [Cost](#cost).

[![Deploy to Azure](https://aka.ms/deploytoazurebutton)](https://portal.azure.com/#create/Microsoft.Template/uri/https%3A%2F%2Fraw.githubusercontent.com%2Fashc136%2Fazure-change-dashboard%2Fmain%2Fazuredeploy.json)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

---

## Why

"What changed?" is the first question in almost every incident, audit and Monday morning stand-up. The answers are spread across Change Analysis, the Activity log, Entra ID audit logs, PIM and Service Health. This dashboard puts them in one place so engineers and managers can see:

- **What** changed, down to the property level (before and after values)
- **Who** changed it (user, service principal or managed identity)
- **How** it was changed (Azure portal, CLI, PowerShell, ARM/Bicep, pipeline)
- **Who got access** (role assignments, Entra ID directory changes, PIM activations)
- **Whether it was you or Microsoft** (Service Health and Resource Health)

## What's on the dashboard

### Tab 1: Resource changes
- Change summary tiles (Create, Update, Delete)
- Changes per hour, in your chosen time zone
- Top 10 people and apps making changes
- Changes by resource type and by client (Portal, CLI, ARM template...)
- All changes with links to each resource. **Click a row** to see property level before and after values
- "Unspecified" changes (no caller recorded) with a one-click link to the resource's Activity log
- Subscription and resource group level changes (tags, RG create and delete)

Filters: subscriptions, time window (24 hours to 14 days), Production only, change type, hide noise, hide System, hide Unspecified, exclude resource types.

### Tab 2: Access changes
- Azure role assignments created or updated
- PIM activations for Entra roles and Azure resource roles, with justification
- Entra ID changes by area (Conditional Access, apps and service principals, directory roles, users and groups). **Click a tile** to filter, **click a row** for before and after values

### Tab 3: Health
- Active Service Health events (service issues, planned maintenance, health and security advisories) with links to Service Health
- Resource Health availability changes in the time window
- Resources not currently Available

## Screenshots

**Resource changes:** summary tiles, hourly chart, top changers, by resource type and by client

![Resource changes](docs/images/screenshot-resource-changes.png)

**All changes:** every create, update and delete. Click a row for property level before and after values

![All changes](docs/images/screenshot-all-changes.png)

**Health:** Service Health events with links, and Resource Health

![Health](docs/images/screenshot-health.png)

## Quick start

Pick one. All three deploy the same single workbook.

### Option 1: Deploy to Azure (no tools needed)
1. Click **Deploy to Azure** above.
2. Choose a subscription and resource group.
3. Optionally paste your Log Analytics workspace resource ID (for Entra ID and PIM changes). You can also pick it later inside the dashboard.
4. Click **Review + create**.
5. Open **Azure Monitor > Workbooks > Azure Change Dashboard**.

### Option 2: Azure CLI
```bash
az group create -n rg-change-dashboard -l <region>

az deployment group create -g rg-change-dashboard \
  --template-uri https://raw.githubusercontent.com/ashc136/azure-change-dashboard/main/azuredeploy.json \
  --parameters utcOffset=10h
```

With an Entra ID workspace:
```bash
az deployment group create -g rg-change-dashboard \
  --template-uri https://raw.githubusercontent.com/ashc136/azure-change-dashboard/main/azuredeploy.json \
  --parameters utcOffset=10h logAnalyticsWorkspaceId="/subscriptions/<sub-id>/resourceGroups/<rg>/providers/Microsoft.OperationalInsights/workspaces/<name>"
```

### Option 3: Try it without deploying anything
1. Azure portal > **Monitor > Workbooks > + New**.
2. Click **</>** (Advanced Editor).
3. Paste the contents of [`workbook.json`](workbook.json) and click **Apply**.
4. Click **Save** to keep it.

## Parameters

| Parameter | Default | Description |
|---|---|---|
| `workbookDisplayName` | Azure Change Dashboard | Name shown in Workbooks |
| `location` | Resource group location | Region of the workbook resource |
| `logAnalyticsWorkspaceId` | Empty | Workspace with Entra ID `AuditLogs`. Optional, can be selected in the dashboard |
| `utcOffset` | `0h` | Time zone for the hourly chart, e.g. `10h`, `-5h`, `330m` (UTC+05:30). Changeable in the dashboard |
| `productionRgPattern` | `(?i)(^\|[-_])(prd\|prod\|production)([-_]\|$)` | Regex for the "Production only" filter, matched against resource group names |
| `excludedResourceTypes` | Empty | Comma separated types hidden by default, e.g. `microsoft.compute/snapshots` |
| `tags` | `{}` | Tags for the workbook resource |

Redeploying to the same resource group updates the existing workbook in place.

## Permissions

| Who | Role | Scope | Needed for |
|---|---|---|---|
| Deployer | Contributor (or Workbook Contributor) | Target resource group | Creating the workbook |
| Viewers | Workbook Reader | The workbook (or resource group) | Opening the dashboard |
| Viewers | Reader | Subscriptions or management group | Resource changes, role assignments, health |
| Viewers | Log Analytics Reader (or Microsoft Sentinel Reader) | The AuditLogs workspace | Entra ID changes and PIM activations |

Azure Resource Graph and Log Analytics only return what each viewer is allowed to read, so one shared dashboard safely serves different teams.

## Prerequisites for Entra ID and PIM changes

The Access tab reads the `AuditLogs` table. Send Entra ID audit logs to a Log Analytics workspace using either:
- **Microsoft Entra ID > Diagnostic settings** with the `AuditLogs` category, or
- The **Microsoft Entra ID** data connector in Microsoft Sentinel.

Without a workspace, the Access tab still shows Azure role assignments, and the Entra ID and PIM sections stay hidden.

## How it works

| Data | Source |
|---|---|
| Resource changes | Azure Resource Graph `resourcechanges`, `resourcecontainerchanges` (Change Analysis) |
| Role assignments | Azure Resource Graph `authorizationresources` |
| Entra ID changes, PIM activations | Log Analytics `AuditLogs` |
| Service Health | Azure Resource Graph `servicehealthresources` |
| Resource Health | Azure Resource Graph `healthresources`, `healthresourcechanges` |

## Cost

- The workbook itself does not add charges, and Azure Resource Graph queries are free.
- The Access tab reads `AuditLogs` from a Log Analytics workspace. Log Analytics charges for ingesting and retaining data, not for querying Analytics tables, so if Entra ID audit logs already go to a workspace there is no extra cost. If you start sending them just for this dashboard, you pay normal ingestion for that data (audit logs are usually small).
- Queries against Basic or Auxiliary log tables, or data in long-term retention, are billed. `AuditLogs` is normally an Analytics table.

## Noise filters

| Filter | Hides |
|---|---|
| Hide noise | Updates where the only changed property is `provisioningState`, a `lastModified` timestamp or `etag` |
| Hide System | Background platform changes with no caller |
| Hide Unspecified | Changes Azure could not attribute to a caller |
| Hide Entra noise | Token refresh timestamps, Entra Connect sync accounts (`Sync_*`), Microsoft background services, password reset and MFA registration events |
| Exclude resource types | Any types you list, e.g. backup snapshots |

## Known limitations

- Change Analysis covers Azure control plane (ARM) changes and keeps **14 days** of history. Data plane actions (blob uploads, secret reads) are not included.
- **Unspecified** means Azure recorded the change without a caller. Common for App Service deployments, certificate renewals and firewall policy propagation. Use the Activity log link on each row.
- **Role assignments** show object IDs, not display names. They include PIM activations, because PIM creates a temporary assignment on activation. Use the PIM activations table to tell them apart. Removed assignments are not shown.
- **Resource Health** in Resource Graph covers virtual machines only.
- Service principal names appear as application IDs in "Changed by".

## Repo structure

```
azure-change-dashboard/
├── azuredeploy.json              ARM template used by Deploy to Azure and the CLI
├── workbook.json                 Paste into the Workbooks Advanced Editor to try it
├── advanced/
│   ├── main.bicep                Bicep version, with optional Workbook Reader assignments
│   ├── main.bicepparam
│   ├── workbook.template.json    Workbook definition used by main.bicep
│   ├── pipelines/
│   │   ├── github-actions-deploy.yml   GitHub Actions with OIDC and an approval gate
│   │   └── azure-pipelines.yml         Azure DevOps: Validate, approval, Deploy, Smoke test
│   └── scripts/
│       └── Test-ChangeQuery.ps1        Run the change query from PowerShell
├── docs/images/                 Screenshots
├── CHANGELOG.md
├── CONTRIBUTING.md
├── SECURITY.md
└── LICENSE
```

## Advanced: Bicep and CI/CD

```bash
az deployment group create -g rg-change-dashboard --parameters advanced/main.bicepparam
```

`advanced/main.bicep` adds optional Workbook Reader role assignments (`viewerPrincipalIds`). Example pipelines for GitHub Actions (OIDC, no stored secrets) and Azure DevOps are in `advanced/pipelines/`.

## Customising

Open the workbook, click **Edit**, change what you like and **Save**. To keep your changes in code, open the Advanced Editor and copy the JSON into `advanced/workbook.template.json`, then put back the four placeholders (`__WORKSPACE__`, `__UTC_OFFSET__`, `__PROD_PATTERN__`, `__EXCLUDE_TYPES__`).

## Contributing

Issues and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE)

---

Created by [ashc136](https://github.com/ashc136).
