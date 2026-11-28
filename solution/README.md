# Power Platform solution: PAA Approvals and Notifications

| File | Type | Use |
|---|---|---|
| `PAAApprovalsAndNotifications_1_0_0_1.zip` | Unmanaged | Source. Import into a development environment to edit the flows. |
| `PAAApprovalsAndNotifications_1_0_0_1_managed.zip` | Managed | Release. Import into test and production environments. |

**Publisher:** Issaka Mohammed (prefix `paa`). Exported from PAA Dev, a managed developer environment.

**Contents:** four cloud flows (PAA Purchase Approval, PAA Exception Raised, PAA Exception Closed, PAA Daily Exception Digest), four connection references (Business Central as the integration user, Microsoft Teams, Office 365 Outlook, Planner) and ten environment variable definitions. Environment variable values are not included: they are entered on import (see `docs/deployment-guide.md`).

**Checked before export:** Solution checker clean (see I-010); escalation timeouts set to PT24H (D-030).

The flows depend on three Business Central apps that must be installed in the target environment: Power Automate Approvals 1.0.0.0 (this repo, `app/`), plus Business Central Purchase Control 1.1.0.0 and Business Central Warehouse Control 1.0.0.0 from their own repositories (`business-central-purchase-control`, `business-central-warehouse-control`).