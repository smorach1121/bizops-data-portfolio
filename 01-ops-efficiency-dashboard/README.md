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

### Key Findings (60-Ticket Operational Sample, 12h SLA)

| Team | Tickets | SLA Compliance (%) | Avg Cycle Time (hrs) | P90 Cycle Time (hrs) | Avg Cost / Ticket |
|------|---------|--------------------|----------------------|----------------------|-------------------|
| **Account Mgmt** | 15 | 73.3% | 7.1 | 23.4 | \$39.17 |
| **Onboarding** | 15 | 60.0% | 14.8 | 40.4 | \$63.82 |
| **Billing Ops** | 15 | 60.0% | 23.9 | 65.9 | \$82.38 |
| **Technical Support** | 15 | 60.0% | 28.8 | 82.0 | \$102.29 |

* **Fast Majority vs. Multi-Day Tail:** Across all teams, 67% to 87% of tickets resolve within 1 to 2 hours, yet multi-day outliers (up to 94 hours in Technical Support) push **P90 cycle time to 23.4–82.0 hours** and pull SLA compliance down to **60.0%–73.3%**.
* **Unit Cost Impact:** Multi-day escalations more than double the average cost per ticket in Technical Support compared to Account Management (\$102.29 vs. \$39.17).

## Project Artifacts
* [metrics_model.sql](./metrics_model.sql): Analytical SQL model using CTEs and percentile aggregations (`PERCENTILE_CONT`) to compute SLA compliance, P50/P90 cycle time, and average unit cost.
* [ops_efficiency_dashboard.xlsx](./ops_efficiency_dashboard.xlsx): Interactive Excel workbook with randomized ticket IDs sorted by team and resolution time (`Ticket_Data`), dynamic formulas (`COUNTIF`, `AVERAGEIF`), and native executive charts (`Dashboard`).
* [charts/cycle_time_vs_sla.png](./charts/cycle_time_vs_sla.png): High-resolution visual summary comparing Average vs. P90 Cycle Time and 12-hour SLA Compliance.
