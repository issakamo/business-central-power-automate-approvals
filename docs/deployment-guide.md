# Deployment Guide: PAA Approvals and Notifications

This guide deploys the Power Platform solution to a new environment and connects it to Business Central. It was followed exactly, without flow edits, to deploy version 1.0.0.1 from PAA Dev to PAA Test on 2026-11-28 (see "Validation record" at the end).

**Scope of this version (D-034):** the Power Platform side was deployed to a second environment (PAA Test, a standard trial environment). The Business Central side was not deployed to Business Central Production; both Power Platform environments point at the BC Dev sandbox. A Production deployment would follow the same steps, plus the Business Central notes in section 1.

## 1. Business Central prerequisites

| # | Item | Notes |
|---|---|---|
| 1.1 | Apps installed in the target Business Central environment, in this order: Purchase Control 1.1.0.0, Warehouse Control 1.0.0.0, Power Automate Approvals 1.0.0.0 | **Production:** Warehouse Control 1.0.0.0 still contains its tests and depends on a test library, which Production refuses. Split it first (I-003, D-012). |
| 1.2 | Permission set **PAA FLOW BASE** created in the client | Tenant permission set: Codeunit, Object ID 0, Execute = Yes, and Table, Object ID 0, Execute = Yes. Nothing else. It cannot be shipped in AL (I-005, D-023). |
| 1.3 | Integration user, for example `paa.integration@…` | Licence that grants Business Central access. Permission sets, scoped to the company: **LOGIN**, **PAA FLOW INTEGRATION**, **PAA FLOW BASE**, **EXT. EVENTS - SUBSCR**. No other sets (D-028). |
| 1.4 | **Power Automate Approvals Setup** | Turn on **Purchase Approvals Enabled** and **Warehouse Notifications Enabled**. Both are off after install. Hold code: `PAA`. |
| 1.5 | Users who decide in Business Central (fallback) | **PAA Admin**. Read-only users: **PAA User**. Posting users need no PAA permission set (D-021). |

## 2. Microsoft 365 prerequisites

| # | Item | Notes |
|---|---|---|
| 2.1 | Purchasing manager and finance controller accounts | Both need **Teams** (for example Microsoft 365 Business Basic). Neither needs Business Central. Each should sign in to Teams once before the first card is sent. |
| 2.2 | A Teams team and a standard channel for warehouse alerts | For example team "CRONUS Warehouse", channel "Inventory Exceptions". |
| 2.3 | A **basic** Planner plan in that team, with one bucket | For example plan "Inventory Exceptions", bucket "Open exceptions". Premium plans are not supported by the Planner connector. |
| 2.4 | Mailbox for admin alerts | Receives failure, no-decision and no-vendor-email alerts. |

**Finding the Teams and Planner IDs:** in any flow in the target environment, add a Teams "Post message in a chat or channel" action and a Planner "Create a task" action, pick the team, channel, plan and bucket from the dropdowns, then read `groupId`, `channelId`, the plan `id` and `bucketId` from each action's Code view. Delete the temporary flow afterwards without saving.

## 3. Power Platform prerequisites

| # | Item | Notes |
|---|---|---|
| 3.1 | Target environment with **Dataverse** | Production and Sandbox environments need 1 GB of free database capacity. A standard trial lasts 30 days and can be extended once by 30 days during its last 7 days. |
| 3.2 | Premium licence for the person who imports and owns the flows | The Business Central connector is premium; managed environments require premium licences to run flows. |
| 3.3 | **No other environment with active PAA flows** pointing at the same Business Central company or Teams channel | Otherwise every event triggers both sets of flows (duplicate cards, posts and tasks). Turn the other environment's flows off first. |

## 4. Export checklist (in the development environment)

| # | Step | Why |
|---|---|---|
| 4.1 | Both approval card timeouts set to `PT24H` in PAA Purchase Approval | The timeout is fixed in the flow (D-030). |
| 4.2 | For every environment variable: **Advanced → Export value = No** | Otherwise development values travel with the solution. The value stays in the development environment. |
| 4.3 | **Publish all customizations** | Exports include only published changes. |
| 4.4 | **Solution checker**: no issues | It catches components outside the solution, which would make the import fail (I-010). |
| 4.5 | Export **managed** and **unmanaged** with the same version number | Managed for test and production; unmanaged is the source. |
| 4.6 | Open the unmanaged zip: `environmentvariabledefinitions/` contains definitions only, no value files; all connection references start with `paa_` | Evidence that 4.2 and 4.4 worked. |
| 4.7 | Commit both files to `solution/` | |

## 5. Import

1. In the target environment: **Solutions → Import solution**, choose the **managed** zip.
2. **Connections:** create a new connection for each connection reference (connections belong to one environment):

| Connection reference | Sign in as |
|---|---|
| Business Central (integration user) | the integration user (choose "Use another account") |
| Microsoft Teams | the flow owner |
| Office 365 Outlook | the flow owner (vendor and admin emails are sent from this mailbox) |
| Planner | the flow owner |

3. **Environment variables:**

| Variable | Value |
|---|---|
| PAA BC Environment Name | Business Central environment name, for example `Production` |
| PAA BC Company Id | The company's ID (from the API: `GET …/api/v2.0/companies`) |
| PAA Purchasing Manager Email | First approver |
| PAA Finance Controller Email | Escalation approver |
| PAA Admin Alert Email | Alert mailbox (2.4) |
| PAA Vendor Email Override | **Empty in production.** In any non-production environment: an internal address, so no test email reaches a real vendor. |
| PAA Warehouse Team Id, Channel Id | From 2.2 |
| PAA Planner Plan Id, Bucket Id | From 2.3 |

4. **Import**, then open the solution and confirm all four flows are **on**. Turning a flow on also creates its business event subscription in Business Central, as the integration user.

## 6. Validation after import

Check the runs in the **target** environment's run history.

| # | Test | Expected |
|---|---|---|
| 6.1 | Post an invoice that makes a purchase order Critical, for a vendor with an email address; reject the card with a comment | Request Rejected, Vendor Notified At filled in. In non-production, the vendor email arrives at the **override** address. That proves the flows read the target's environment variables. |
| 6.2 | Create a High or Critical inventory exception, then resolve it | Channel post and Planner task; on resolve, the task is completed and a reply appears under the post |
| 6.3 | Run PAA Daily Exception Digest manually | One digest post |
| 6.4 | Flow Run Log in Business Central | One Succeeded entry per run above |

## 7. Operations

- **Monitoring:** every run writes to the Flow Run Log in Business Central. Failures also email the admin with a direct link to the run and mark the run as failed (D-031).
- **Undecided requests:** after both approvers time out, the request stays Escalated with its invoices on hold. Decide or cancel it in **Payment Approval Requests** (PAA Admin).
- **Changing the timeout:** edit it in the development environment and release a new solution version (D-030).
- **Upgrading:** import the newer managed version into the same environment and choose **Upgrade**.
- **Removing:** deleting the managed solution removes its flows. Business Central data (requests, logs, holds) is unaffected; release any open holds with the hold code first.
- **Trial environments:** extend during the last 7 days, from the environment's page in the Power Platform admin center.

## 8. Known limitations

- A timed-out approval card stays visible in Teams; clicking it afterwards has no effect.
- Business events arrive within minutes, sometimes in batches, not instantly.
- PCX and PAA run after a purchase posting has committed. A failure there would leave the document posted without a hold or request (I-006); a scheduled safety check is a version-2 item.
- WHX offers no Cancel action, so the cancelled-exception path is supported but not reachable from WHX's pages.

## Validation record

| Item | Result |
|---|---|
| Version | 1.0.0.1 (managed), exported from PAA Dev |
| Target | PAA Test: standard trial, managed environment, Dataverse; created 2026-11-28, expires about 2026-12-27 |
| Business Central | Dev sandbox, CRONUS USA, Inc. (same as PAA Dev, D-034) |
| Import | Succeeded with no flow edits; all four flows turned on |
| 6.1 | Passed: vendor email delivered to the finance controller's mailbox (PAA Test override), not the Dev address in the exported flow definition |
| 6.2, 6.3 | Passed |
| Active environment | PAA Test; PAA Dev's flows turned off (D-035) |