# 01 — Operational Efficiency Dashboard

## Business Problem
Operations teams often rely on weekly averages to track ticket resolution. While an average response time may look healthy in a status meeting, it often hides the slowest 10% of cases that cause customer escalations and missed deadlines.

## Analytical Approach & Key Metrics
1. **Cycle Time (Average vs. P90):**
   * Averages hide the long-tail delays that drive escalations.
   * Tracking the **90th Percentile (P90)** alongside the average exposes where real operational friction lives.
2. **Stage-Level SLA Compliance:**
   * Measuring SLA only at final closure is reactive.
   * Breaking compliance down across workflow stages (`Triage → Execution → QA`) allows teams to intervene before a breach occurs.
3. **Cost per Processed Unit:**
   * Connecting resolution hours to unit cost turns an operational status report into an executive decision-making tool.

## Visual Analysis
![Operational Efficiency Analysis](./charts/cycle_time_vs_sla.png)

### Key Findings (60-Ticket Operational Sample)

| Team | Tickets | SLA Compliance (%) | Avg Cycle Time (hrs) | P90 Cycle Time (hrs) | Avg Cost / Ticket |
|------|---------|--------------------|----------------------|----------------------|-------------------|
| **Account Mgmt** | 15 | 100.0% | 3.1 | 3.9 | \$29.35 |
| **Onboarding** | 15 | 93.3% | 4.8 | 5.2 | \$39.71 |
| **Billing Ops** | 15 | 73.3% | 7.5 | 14.3 | \$46.52 |
| **Technical Support** | 15 | 60.0% | 9.8 | 17.3 | \$63.59 |

* **Billing Ops & Technical Support** show moderate average cycle times (7.5h and 9.8h), but their **P90 spikes to 14.3h and 17.3h**, pulling SLA compliance down to **73.3%** and **60.0%**.
* **Unit Cost Impact:** Higher tail-end delays in Technical Support more than double the average cost per ticket compared to Account Management (\$63.59 vs. \$29.35).

## Project Artifacts
* [metrics_model.sql](./metrics_model.sql): Analytical SQL model using CTEs and percentile aggregations (`PERCENTILE_CONT`) to compute SLA compliance, P50/P90 cycle time, and average unit cost.
* [ops_efficiency_dashboard.xlsx](./ops_efficiency_dashboard.xlsx): Interactive Excel workbook with raw ticket-stage data (`Ticket_Data`), dynamic formulas (`COUNTIF`, `AVERAGEIF`), and native executive charts (`Dashboard`).
* [charts/cycle_time_vs_sla.png](./charts/cycle_time_vs_sla.png): High-resolution visual summary comparing Average vs. P90 Cycle Time and SLA Compliance against the 95% target.
