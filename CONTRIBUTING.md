# Contributing

Thanks for helping improve the Azure Change Dashboard.

## Reporting issues
Open an issue with:
- What you expected and what happened
- The tab and section affected
- The error message from the workbook (Resource Graph Explorer or Log Analytics often shows the full text)

Please **remove tenant IDs, subscription IDs, resource names and user names** from screenshots and logs.

## Making changes
1. Fork the repo and create a branch.
2. Edit the workbook in the portal, then copy the JSON from the Advanced Editor into `advanced/workbook.template.json`, keeping the placeholders `__WORKSPACE__`, `__UTC_OFFSET__`, `__PROD_PATTERN__` and `__EXCLUDE_TYPES__`.
3. Update `workbook.json` (placeholders replaced with defaults) and the embedded workbook in `azuredeploy.json` to match.
4. Test with the Deploy to Azure flow or the CLI in a non-production subscription.
5. Update `CHANGELOG.md` and open a pull request describing what changed and why.

## Guidelines
- Keep queries read-only and scoped to what the viewer can already see.
- Prefer Azure Resource Graph for Azure data and Log Analytics only where needed.
- Keep new features optional where they need extra data sources.
