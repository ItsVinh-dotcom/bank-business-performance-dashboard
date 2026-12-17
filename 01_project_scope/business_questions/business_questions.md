# Business Questions

The questions below frame the project. Each question is answered by at least one SQL script in `03_sql/north/` and one dashboard page.

## A. Performance Management

1. How do balance and revenue compare with the plan for each branch and segment, by month and by quarter?
   *Answered in:* `05_monthly_revenue`, `06_branch_month_heatmap`, `07_quarterly`, `08_variance_ranking` · dashboard pages 1–2
2. Does the current KPI scheme reward the right behavior? Which branches meet their KPI but have low revenue, or the opposite?
   *Answered in:* `13_kpi_vs_violation`, `15_kpi_ranking` · dashboard page 3
3. Is the incentive pool allocated in line with actual achievement?
   *Answered in:* `13_kpi_vs_violation` · dashboard page 3
4. In which months did branches go over the unsecured lending limit or the commission cap?
   *Answered in:* `12_policy_violations` · dashboard page 3

## B. Planning

5. What is the main cause of the plan vs. actual gap: number of new customers, product mix, or average balance size?
   *Answered in:* `09_driver_hp_sme`, `10_seasonality_qn_card`, `11_onset_lag` · dashboard page 2

## C. Management Reporting

6. Which metrics does a one-page monthly report for division leaders need, so they can make a decision in 5 minutes?
   *Answered in:* dashboard page 1
7. When data is missing or duplicated, are the reported numbers wrong, and by how much?
   *Answered in:* `01_dq_duplicates`, `02_dq_nulls`, `03_dq_orphans`, `14_dq_reconciliation` · dashboard page 4

## Expected Outputs

A Power BI dashboard with four pages (overview, plan vs. actual, policy and incentives, data quality), a set of reusable SQL scripts on PostgreSQL, and findings with recommended actions (see the [README](../../README.md#key-findings)).

## Next Steps (not yet covered)

- If the current trend continues, what percentage of the plan will each branch reach by the end of 2026?
- Where should next quarter's plan be adjusted, and by how much?
