# 01 — Operational Efficiency Dashboard

## Business Problem
Operations teams often rely on weekly averages to track ticket resolution against a **12-hour SLA**. When most tickets are resolved in **1 to 2 hours**, overall averages look healthy in status meetings, hiding the multi-day edge cases that drive customer escalations and missed SLAs.

## Analytical Approach & Key Metrics
1. **Cycle Time (Average vs. P90):**
   * Averages hide the long-tail delays that drive escalations.
   * Tracking the **90th Percentile (P90)** alongside the average exposes where real operational friction lives.
2. **Stage-Level SLA Compliance (12-Hour Target):**
   * Measuring SLA only at final closure is reactive.
   * Breaking compliance down across workflow stages (`Triage → Execution → QA`) allows teams to intervene before a ticket stretches into multiple days.
3. **Cost per Processed Unit:**
   * Connecting resolution hours to unit cost turns an operational status report into an executive decision-making tool.

## Visual Analysis
![Operational Efficiency Analysis](./charts/cycle_time_vs_sla.png)

### Key Findings (Last 7 Days: 420 Tickets, 12h SLA)

| Team | Tickets | SLA Compliance (%) | Avg Cycle Time (hrs) | P90 Cycle Time (hrs) | Avg Cost / Ticket |
|------|---------|--------------------|----------------------|----------------------|-------------------|
| **Account Mgmt** | 105 | 96.2% | 2.5 | 2.0 | \$28.02 |
| **Onboarding** | 105 | 82.9% | 7.8 | 34.8 | \$46.69 |
| **Billing Ops** | 105 | 70.5% | 16.7 | 58.8 | \$66.24 |
| **Technical Support** | 105 | 65.7% | 23.1 | 77.3 | \$89.81 |

* **Fast Majority vs. Multi-Day Tail:** Across all 420 tickets from the last 7 days, most resolve in 1 to 2 hours. However, multi-day outliers in Onboarding, Billing Ops, and Technical Support push **P90 cycle time to 34.8–77.3 hours** and pull SLA compliance down to **65.7%–82.9%**, while Account Management hits **96.2%**.
* **Unit Cost Impact:** Multi-day escalations more than triple the average cost per ticket in Technical Support compared to Account Management (\$89.81 vs. \$28.02).

## Project Artifacts
* [metrics_model.sql](./metrics_model.sql): Analytical SQL model using CTEs and percentile aggregations (`PERCENTILE_CONT`) to compute SLA compliance, P50/P90 cycle time, and average unit cost.
* [ops_efficiency_dashboard.xlsx](./ops_efficiency_dashboard.xlsx): Interactive Excel workbook with 420 tickets across 7 days, randomized ticket IDs sorted by team and resolution time (`Ticket_Data`), dynamic formulas (`COUNTIF`, `AVERAGEIF`), and native executive charts (`Dashboard`).
* [charts/cycle_time_vs_sla.png](./charts/cycle_time_vs_sla.png): High-resolution visual summary comparing Average vs. P90 Cycle Time and 12-hour SLA Compliance.
