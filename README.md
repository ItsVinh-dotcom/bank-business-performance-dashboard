# Bank Business Performance & KPI Dashboard

**Plan vs. actual analysis for 4 bank branches in Northern Vietnam: KPI design, data quality checks, variance drivers, and a Power BI dashboard on PostgreSQL.**

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?logo=postgresql&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?logo=powerbi&logoColor=black)
![Python](https://img.shields.io/badge/Python-3776AB?logo=python&logoColor=white)
![Domain](https://img.shields.io/badge/Domain-Banking%20Performance-blue)

> [!NOTE]
> **All data is simulated.** Branch names, sizes, policies, and results are made up. They do not represent any real bank. The generator uses a fixed seed, so the data can be recreated.

---

## Overview

This project follows the work of a business performance analyst at a bank: define the management questions, agree on KPIs, check the data, compare plan vs. actual, build a dashboard, and turn the findings into actions.

## Business Questions

- Which branches, segments, and products are off plan? Does the gap come from balance, revenue, or new customers?
- Does the KPI and incentive scheme reward the right growth, while respecting policy limits?
- How do missing values and duplicate rows change the reported numbers?
- What should managers do first, and which metric should they track?

Full list: [business_questions.md](01_project_scope/business_questions/business_questions.md)

## Data

| Item | Detail |
|---|---|
| Scope | 4 branches (Hanoi, Hai Phong, Quang Ninh, Bac Ninh), 3 segments, 5 products |
| Period | 01/2025 – 06/2026, monthly |
| Tables | 3 facts (`fact_performance` 505 rows, `fact_incentive`, `fact_policy_check`) + 4 dimensions |
| Planted errors | 1 duplicate row, 2 rows with missing actual revenue |
| Generator | [`02_data/north_provinces/generate_north_sim.py`](02_data/north_provinces/generate_north_sim.py) |

**Units:** balances in billion VND; revenue and incentives in million VND. Achievement rate = total actual ÷ total plan (not the average of row-level rates).

## Approach

1. Define management questions and shared KPI definitions ([KPI dictionary](01_project_scope/kpi_dictionary/kpi_dictionary.md)).
2. Load the CSV files into PostgreSQL (schema `north`) with keys and constraints.
3. Run data quality checks: duplicates, missing values, orphan keys, and reconciliation between summary and detail tables.
4. Build a clean view (`v_perf_clean`): drop the duplicate row, flag (not delete) rows with missing revenue, so the real plan numbers are kept.
5. Analyze variance by month, branch, segment, and product with SQL views.
6. Show the results in Power BI, connected to PostgreSQL.

**KPI thresholds:** on track ≥ 100%, warning 95% – <100%, needs attention < 95%. The 30% unsecured lending limit, 3.5% commission cap, 60/40 KPI weights, and incentive formula are example assumptions, not real policy.

## Key Findings

- **Hai Phong – SME has the largest revenue gap:** about **-1.47 billion VND** over 18 months, more than 5× the gap of Hanoi – Retail (about -265 million). It tracked the plan in 2025, then both SME products fell about 9% short from 2026. The driver is fewer new customers, not price or product mix.
- **The KPI scheme rewards policy breaches.** Bac Ninh went over the unsecured lending limit in Nov and Dec 2025. Those were its two best KPI months (average 104.97 vs. 100.41 in other months), with about 43% more incentive. If breach months earned no incentive, Bac Ninh would drop from rank 1 to rank 3.
- **One duplicate row hides a 233-billion error.** The duplicate inflates Hai Phong's actual balance for 07/2025 by about 12%, but the achievement rate moves only 0.08 points. The ratio looks fine while the absolute number sent to management is wrong.
- **One missing value changes the conclusion.** If rows with missing revenue are not handled, Hanoi – Retail looks like the weakest pair instead of Hai Phong – SME.
- **Reconciliation catches both error types.** Recomputing achievement rates from detail data and comparing them with the incentive table flags 3 branch-months: the duplicate and the 2 missing values.

## How to Run

Requirements: PostgreSQL (tested on 17), Power BI Desktop.

```bash
# From the repo root: create database bank_kpi first, then build tables, data, and views
psql -U postgres -d bank_kpi -f 03_sql/north/run_all.sql
```

Then open `05_dashboard/powerbi/DashboardMienBac.pbip` and refresh. The model connects to `localhost`, database `bank_kpi`, schema `north`.

## SQL Scripts

All in [`03_sql/north/`](03_sql/north/). `run_all.sql` rebuilds everything the dashboard needs.

| Script | Purpose |
|---|---|
| `00_setup` | Tables, keys, CSV load |
| `01` – `03` | Data quality: duplicates, missing values, orphan keys |
| `04_dq_clean_view` | Clean view used by all later queries |
| `05` – `08` | Monthly revenue, branch × month heatmap, quarterly report, variance ranking |
| `09` – `11` | Deep dives: Hai Phong – SME driver, Quang Ninh card seasonality, month when variance starts |
| `12` – `13` | Policy breaches, and whether the KPI rewards them |
| `14` | Reconciliation: incentive table vs. detail data |
| `15` | Branch KPI ranking |

## Dashboard

4 pages. Labels are in Vietnamese because the target users are Vietnamese bank managers. All numbers are simulated.

### 1. Business Performance

KPI summary, actual vs. plan trends, and results by branch.

<img src="05_dashboard/exports/screenshots/01-business-performance.png" alt="Business performance dashboard: balance, revenue, monthly trends, and results by branch" width="100%">

### 2. Plan & Variance

Where the plan gap is, by branch, segment, and product.

<img src="05_dashboard/exports/screenshots/02-plan-and-variance.png" alt="Plan vs. actual revenue and variance by branch and segment" width="100%">

### 3. Compliance & Incentives

KPI results and incentive pool, shown next to policy limits.

<img src="05_dashboard/exports/screenshots/03-compliance-and-incentives.png" alt="Unsecured lending ratio, months over the limit, and incentive pool by branch" width="100%">

### 4. Data Quality

Missing or duplicate records to check before analysis.

<img src="05_dashboard/exports/screenshots/04-data-quality.png" alt="Data quality page: missing rows, duplicate keys, and detail table" width="100%">

Design spec: [dashboard_spec_north.md](05_dashboard/powerbi/dashboard_spec_north.md)

## Known Limitations and Next Steps

- **Balance mixes deposits and loans.** The balance measures in Power BI sum both product groups. They should be split, because deposits and loans can offset each other and make a branch look on plan.
- **The dashboard reads raw tables.** The SQL findings above use the clean view. The dashboard still reads `fact_performance` directly, so page 2 counts the duplicate row and treats missing revenue as 0. Next step: point the model to the clean views.
- **No daily data, cost of funds, or credit risk.** Results stop at balance and revenue. Trends are monthly only.

## Project Structure

```
bank-business-performance-dashboard/
├── 01_project_scope/         # Business questions, KPI dictionary
├── 02_data/
│   └── north_provinces/      # CSV data + generator script
├── 03_sql/
│   └── north/                # PostgreSQL scripts (see table above)
├── 05_dashboard/
│   ├── powerbi/              # DashboardMienBac.pbip, semantic model BankKPINorth, spec
│   └── exports/screenshots/  # Dashboard images
```

<details>
<summary>Earlier version (general dataset)</summary>

The first version of this project used a broader simulated dataset (6 branches across Vietnam). Its files are kept for reference but are not used by the dashboard:
`02_data/raw_simulated/`, `02_data/reference/`, `02_data/scripts/`, `03_sql/queries/`, `03_sql/data_quality_checks/`, `04_analysis/`, `06_recommendations/`, `07_presentation/`, `05_dashboard/powerbi/BankKPI.SemanticModel/`, `05_dashboard/powerbi/dashboard_spec.md`, `08_documentation/`.

</details>

## Data & Privacy

This is an independent practice project. It uses only simulated data. No customer data, internal bank data, logins, or secrets are stored here. KPI formulas, policy limits, and recommendations are examples of the method, not advice for any real organization.
