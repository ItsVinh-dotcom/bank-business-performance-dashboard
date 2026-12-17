# KPI Dictionary - Bank Business Performance & KPI Dashboard

This document defines the shared metrics used in the project. All data in the project is simulated, North scenario (4 branches, 01/2025–06/2026; see `02_data/north_provinces/generate_north_sim.py`).

General conventions: balances (loans/deposits) are in billion VND (bn); revenue and incentives are in million VND (mn). The reporting period is monthly. Analysis dimensions are time, branch, customer segment, and product group.

## 1. Plan and Actual Metrics

| Code | Metric | Formula | Source | Notes |
|---|---|---|---|---|
| K01 | Planned loan/deposit balance | `plan_balance_bn` | fact_performance | Annual plan split by month |
| K02 | Actual loan/deposit balance | `actual_balance_bn` | fact_performance | Month-end balance |
| K03 | Balance achievement rate (BAL_ACH) | `SUM(actual_balance_bn) / SUM(plan_balance_bn)` | fact_performance | Thresholds: ≥ 100% on track, 95% to below 100% warning, below 95% red |
| K04 | Planned revenue | `plan_revenue_mn` | fact_performance | Estimated net interest income and fees |
| K05 | Actual revenue | `actual_revenue_mn` | fact_performance | May have missing values, see DQ checks |
| K06 | Revenue achievement rate (REV_ACH) | `SUM(actual_revenue_mn) / SUM(plan_revenue_mn)` | fact_performance | Same thresholds as K03 |
| K07 | Planned/actual new customers | `plan_new_customers`, `actual_new_customers` | fact_performance | Unit: customers |
| K08 | New customer achievement rate (NEW_ACH) | `SUM(actual_new_customers) / SUM(plan_new_customers)` | fact_performance | Used to explain drivers |
| K09 | Balance variance (VAR_BAL) | `actual_balance_bn - plan_balance_bn` | calculated | Positive = above plan, negative = below plan |
| K10 | Revenue variance (VAR_REV) | `actual_revenue_mn - plan_revenue_mn` | calculated | Used to rank causes |

## 2. KPI and Incentive Metrics

| Code | Metric | Formula | Source | Notes |
|---|---|---|---|---|
| K11 | Branch KPI score | `100 × (0.6 × BAL_ACH + 0.4 × REV_ACH)` | fact_incentive | Weights are an assumption and can be adjusted |
| K12 | Branch incentive pool | `MAX(KPI - 90, 0) × 1.5` (million VND) | fact_incentive | Example formula to illustrate the mechanism |
| K13 | KPI hit rate | Months with KPI ≥ 100 / total months | calculated | Used for quarterly ranking |

Presentation note: K11 and K12 illustrate a mechanism; they are not the scheme of any real organization. When presenting, say clearly that they are a design proposal and can be adjusted to the risk appetite and business strategy.

## 3. Business Finance Policy Compliance Metrics

| Code | Metric | Formula | Source | Notes |
|---|---|---|---|---|
| K14 | Unsecured lending ratio | `unsecured_loan_ratio` | fact_policy_check | Assumed maximum limit of 30% |
| K15 | Unsecured lending limit breach | `unsecured_loan_ratio > unsecured_loan_limit` | calculated | 1/0 flag by month and branch |
| K16 | Commission-to-new-revenue ratio | `commission_ratio` | fact_policy_check | Assumed cap of 3.5% |
| K17 | Commission cap breach | `commission_ratio > commission_cap` | calculated | 1/0 flag by month and branch |

## 4. Data Quality Checks

| Code | Check | Error condition |
|---|---|---|
| DQ01 | Missing actual value | `actual_revenue_mn` is empty |
| DQ02 | Duplicate key | Duplicate `(month, branch_id, segment_id, product_id)` |
| DQ03 | Summary reconciliation | `balance_achievement` or `revenue_achievement` by branch-month in fact_incentive differs by more than 0.0005 from the rate recomputed from fact_performance |
| DQ04 | Reference key | `branch_id`, `segment_id`, or `product_id` not found in the dimension table |

Queries are in `03_sql/north/`: DQ02 in `01_dq_duplicates.sql`, DQ01 in `02_dq_nulls.sql`, DQ04 in `03_dq_orphans.sql`, DQ03 in `14_dq_reconciliation.sql`.

## 5. Analysis Dimensions

Time: month, quarter, year. Geography: branch. Customer: retail, SME, corporate. Product: by `product_group` (Deposits, Lending, Cards and payments).
