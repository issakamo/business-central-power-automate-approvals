# Business Central Power Automate Approvals

**Video walkthrough:**

[![Watch the video walkthrough: invoice approvals in Teams with Business Central and Power Automate]](https://youtu.be/IijLXlu24B0)

**Exception approvals and notifications for Dynamics 365 Business Central, built with AL and Power Automate.**

When a purchase order's 3-way match turns Critical, Business Central puts its invoices on payment hold and a Power Automate flow asks the purchasing manager to approve or reject it in Microsoft Teams, escalating to the finance controller if nobody answers. When a high-priority inventory exception occurs, the warehouse team gets a Teams post and a Planner task, and resolving the exception in Business Central closes the task automatically.

> **Portfolio project.** The scenario, people and requirements are invented and run on Microsoft's demo company, CRONUS USA, Inc. It extends two of my earlier portfolio apps, [Purchase Control](https://github.com/issakamo/business-central-purchase-control) and [Warehouse Control](https://github.com/issakamo/business-central-warehouse-control).

**Video walkthrough:** coming soon.

## What it shows

| Area | In this project |
|---|---|
| AL development | A dependent app that extends two other apps without changing them; table event subscribers; external business events; API pages with bound actions; inherent permissions |
| Business Central functionality | Payment holds on vendor ledger entries through Microsoft's own codeunit 113; the 3-way match; Suggest Vendor Payments behaviour |
| Power Automate | Business Central connector (business event trigger, read-back, bound actions), Teams adaptive cards with escalation, Planner, Outlook |
| ALM | A Power Platform solution with environment variables and connection references; managed export; deployed to a second environment without editing a flow |
| Security | A dedicated integration user with least-privilege permission sets, traced in the Business Central source |
| Quality | 14 automated AL tests, Try/Catch error handling in every flow, a decision log and an issues log |

## How it works

```mermaid
flowchart LR
    PCX["Purchase Control<br/>risk assessment"] -->|"table event"| PAA
    WHX["Warehouse Control<br/>inventory exceptions"] -->|"table events"| PAA
    PAA["PAA app<br/>payment holds, requests,<br/>tracking, APIs"] -->|"business events"| PA["Power Automate<br/>4 flows"]
    PA -->|"approval cards"| Teams["Microsoft Teams"]
    PA -->|"alerts and daily digest"| Channel["Warehouse channel"]
    PA -->|"tasks"| Planner["Planner"]
    PA -->|"vendor email"| Outlook["Outlook"]
    PA -->|"decisions and run logs<br/>(bound actions)"| PAA
```

### Purchase approvals

1. Purchase Control assesses a purchase order on receipt and invoice. When the risk becomes **Critical** (for example a 60 % price variance), the PAA app opens an approval request, puts the order and its open invoices **on payment hold**, and raises a business event.
2. **PAA Purchase Approval** reads the request back and posts an adaptive card to the purchasing manager in Teams.
3. **Approve** releases the hold. **Reject** keeps it and emails the vendor the match result, asking for a corrected invoice or a credit memo.
4. With no answer after 24 hours, the request escalates to the finance controller. If neither responds, the administrator is alerted and the request stays on hold.

Every decision is recorded in Business Central with who decided, when and why. A request can only be decided once, even if two people answer at the same moment.

### Warehouse notifications

1. When an inventory exception is High or Critical, **PAA Exception Raised** posts it in the warehouse channel and creates a Planner task (due in 1 day if Critical, 3 if High).
2. Resolving the exception in Business Central triggers **PAA Exception Closed**, which completes the task and replies under the original post.
3. **PAA Daily Exception Digest** posts all open exceptions every weekday morning, most urgent first.

## Design decisions worth reading

| Decision | Why |
|---|---|
| The approval controls a **payment hold**, not posting ([D-005](docs/decision-log.md)) | The 3-way match finds most problems after the invoice is posted; payment is the control point that remains |
| **Thin events, read back through the API** ([D-018](docs/decision-log.md)) | Flows always act on current data, and a request decided elsewhere is never decided twice |
| A **dependent app** rather than changes to the source apps ([D-008](docs/decision-log.md)) | Purchase Control and Warehouse Control stay unchanged and independently deployable |
| **Inherent permissions** for writes during posting ([D-021](docs/decision-log.md)) | Installing PAA can never break posting for users without a PAA permission set (verified, V-04) |
| A **least-privilege integration user** ([D-024](docs/decision-log.md), [D-028](docs/decision-log.md)) | Every permission traced to the Business Central code that needs it, including Microsoft's own API sync and change log |
| An **email override** in non-production environments | Test emails never reach real vendors; it caught a real external address on its first test |

## Testing and evidence

- **14 AL tests** in the `test/` app: real purchase postings scored by Purchase Control, holds, approvals, rejections, double decisions, warehouse tracking. All pass in a Business Central 28.3 container.
- **Five verification items** closed with evidence, for example whether Preview Posting raises business events (it doesn't) and whether users without PAA permissions can post (they can).
- **Deployment:** the managed solution was imported into a second Power Platform environment and validated there, including proof that the flows read the target environment's settings. See the [validation record](docs/deployment-guide.md#validation-record).

## Repository structure

```
app/        PAA app (AL): tables, business events, APIs, permission sets
test/       Test app (AL): 14 tests, Application Test Library
solution/   Power Platform solution 1.0.0.1, managed and unmanaged
docs/       Brief, architecture, decision and issues logs, deployment guide
```

## Documentation

| Document | Contents |
|---|---|
| [Client brief](docs/client-brief.md) | Scenario, requirements, scope, success criteria |
| [Architecture](docs/architecture.md) | Data model, events, APIs, permissions, tests, flows |
| [Decision log](docs/decision-log.md) | Every design decision with its reason |
| [Issues log](docs/issues-log.md) | Problems found along the way and how they were resolved |
| [Deployment guide](docs/deployment-guide.md) | Prerequisites, export checklist, import, validation, operations |

## Technology

Dynamics 365 Business Central 29.0 (online sandbox) and 28.3 (Docker container); AL runtime 17.0; Power Automate with the Business Central, Teams, Planner and Office 365 Outlook connectors; a managed Power Platform environment with Dataverse.

## Scope and limitations

- Deployed to a second **Power Platform** environment; the Business Central side ran in a sandbox, not Business Central Production ([D-034](docs/decision-log.md)).
- Built on an evaluation Business Central licence, a Power Automate trial and a trial Power Platform environment. A production deployment would use paid licences and a production environment.
- Known limitations and version-2 ideas are listed in the [deployment guide](docs/deployment-guide.md#8-known-limitations).

## Author

Issaka Mohammed: Dynamics 365 Business Central developer and functional consultant (MB-820, MB-800).
[LinkedIn](https://www.linkedin.com/in/issakamo) · [GitHub](https://github.com/issakamo)