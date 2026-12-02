# Security

## Design
- The workbook is read-only. It stores no credentials and runs every query with the signed-in viewer's own permissions.
- Azure Resource Graph and Log Analytics only return data the viewer is allowed to read.
- The deployment creates one `Microsoft.Insights/workbooks` resource (and optional Workbook Reader role assignments when using the Bicep version).

## Reporting a vulnerability
Please do not open a public issue for security problems. Use GitHub's **Report a vulnerability** option on this repository (Security tab) so it can be handled privately.

## Sharing data
When opening issues or pull requests, remove tenant IDs, subscription IDs, resource names, user principal names and any other identifying details from screenshots, logs and exported data.
