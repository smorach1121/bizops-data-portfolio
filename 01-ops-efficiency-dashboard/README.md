# 01 — Operational Efficiency Dashboard

## Business Problem
Operations teams often track ticket resolution against a **12-hour SLA** using simple averages and overall compliance rates. When most tickets resolve in **1 to 2 hours**, overall averages look healthy (7 hours or less) and compliance rates sit around **82% to 97%**, hiding the specific teams where a small tail of multi-day cases drives P90 delays and rising unit costs.

## Analytical Approach & Key Metrics
1. **Cycle Time (Average vs. P90):**
   * Averages hide the long-tail delays that drive escalations.
   * Comparing the **90th Percentile (P90)** against the average reveals exactly where multi-day friction lives.
2. **SLA Compliance Rate (12-Hour Target, 90% Goal):**
   * Looking at compliance rate alongside P90 shows whether missed targets come from broad slowness or from a concentrated tail of multi-day tickets.
3. **Cost per Processed Unit:**
   * Connecting resolution hours to unit cost turns an operational status report into an executive decision-making tool.

## Visual Analysis
![Operational Efficiency Analysis](./charts/cycle_time_vs_sla.png)

### Key Findings (Last 7 Days: 430 Tickets, 12h SLA)

| Team | Tickets | SLA Compliance (%) | Avg Cycle Time (hrs) | P90 Cycle Time (hrs) | Avg Cost / Ticket |
|------|---------|--------------------|----------------------|----------------------|-------------------|
| **Account Mgmt** | 62 | 96.8% | 2.1 | 2.0 | \$27.29 |
| **Onboarding** | 86 | 91.9% | 3.3 | 2.1 | \$35.93 |
| **Billing Ops** | 114 | 82.5% | 7.3 | 34.3 | \$44.19 |
| **Technical Support** | 168 | 88.7% | 7.4 | 35.8 | \$52.54 |

* **High Overall Compliance, Hidden P90 Friction:** Account Management (96.8%) and Onboarding (91.9%) meet the 90% SLA goal with P90s around 2 hours. Billing Ops (82.5%) and Technical Support (88.7%) still average 7.3–7.4 hours (well under the 12h SLA), yet their **P90 spikes to 34.3h and 35.8h**, showing that their compliance gap is driven by multi-day escalations rather than everyday volume.
* **Unit Cost Impact:** Multi-day escalations nearly double the average cost per ticket in Technical Support compared to Account Management (\$52.54 vs. \$27.29).

## Recommended Risk Mitigation Actions
1. **Billing Ops (82.5% SLA, P90 34.3h):**
   * **Action:** Set an automated **6-hour escalation alert** in the Triage/Execution queue so billing disputes or invoice adjustments don't sit unowned overnight.
   * **Goal:** Cut P90 below 12 hours and bring SLA compliance back above 90%.
2. **Technical Support (88.7% SLA, P90 35.8h, \$52.54/ticket):**
   * **Action:** Separate complex multi-day tickets into a **Tier 2 / Escalation lane** at the 4-hour mark with dedicated engineering handoff, instead of letting them block Tier 1 capacity.
   * **Goal:** Reduce unit processing cost and isolate tail-end delays before they breach SLA.
3. **Onboarding (91.9% SLA, Avg 3.3h vs. P90 2.1h):**
   * **Action:** Audit the **8% outlier tickets** (15–30h) with a pre-onboarding checklist so missing client documents are flagged at intake rather than mid-execution.
   * **Goal:** Keep Onboarding consistently above 95% SLA.
4. **Account Management (96.8% SLA, P90 2.0h):**
   * **Action:** Maintain current workflow and use their intake/triage playbook as the internal benchmark for the other teams.

## Project Artifacts
* [metrics_model.sql](./metrics_model.sql): Analytical SQL model using CTEs and percentile aggregations (`PERCENTILE_CONT`) to compute SLA compliance, P50/P90 cycle time, and average unit cost.
* [ops_efficiency_dashboard.xlsx](./ops_efficiency_dashboard.xlsx): Interactive Excel workbook with 430 tickets across 7 days stored in an Excel Table (`TicketDataTable`) with randomized ticket IDs sorted by team and resolution time, dynamic formulas (`COUNTIF`, `AVERAGEIF`), and native executive charts (`Dashboard`).
* [charts/cycle_time_vs_sla.png](./charts/cycle_time_vs_sla.png): High-resolution visual summary comparing Average vs. P90 Cycle Time and 12-hour SLA Compliance.
