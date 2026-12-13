# Bank Business Performance & KPI Dashboard

**Plan vs. actual analysis for bank branches: KPI design, data quality checks, variance drivers, and a Power BI dashboard.**

![SQL](https://img.shields.io/badge/SQL-4479A1?logo=postgresql&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?logo=python&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?logo=powerbi&logoColor=black)
![Domain](https://img.shields.io/badge/Domain-Banking%20Performance-blue)

> [!NOTE]
> **All data is simulated.** Branch names, sizes, policies, and results are made up. They do not represent any real bank or region. Scripts use a fixed seed, so the data can be recreated.

---

## Overview

This project follows the work of a business performance analyst at a bank: define the management questions, agree on KPIs, check the data, compare plan vs. actual, build a dashboard, and turn the findings into actions.

The goal is to turn monthly numbers into information that managers can use to track branch performance, spot risks, and make decisions.

## Business Questions

- Which branches, segments, and products are on plan or off plan? Does the gap come from loan balance, revenue, or new customers?
- Does the KPI and incentive scheme reward the right growth, while respecting policy limits?
- How do missing values, duplicate keys, or broken reference keys change the reported numbers?
- What should managers do first, which metric should they track, and by when?

Full list: [01_project_scope/business_questions/business_questions.md](01_project_scope/business_questions/business_questions.md)

## Data

The repo has two simulated datasets. Read them separately:

| Dataset | Scope | Purpose |
|---|---|---|
| **General** | 6 branches, 3 segments, 5 products; 01/2025 – 06/2026 | Full business story: variance, KPIs, incentives, data quality |
| **North** | 4 branches in Hanoi, Hai Phong, Quang Ninh, Bac Ninh; 01/2025 – 06/2026 | Province-level dashboard with local features and its own findings |

- General data: `02_data/scripts/generate_simulated_data.py`
- North data: `02_data/north_provinces/generate_north_sim.py`

**Units:** loans and deposits in billion VND; revenue and incentives in million VND. Reporting period is monthly. Total achievement rate = total actual ÷ total plan (not the average of row-level rates).

## Approach

1. Define management questions and shared KPI definitions.
2. Organize data into facts and dimensions. Check keys, missing values, and consistency between tables.
3. Use SQL to build plan vs. actual, check policy limits, and create analysis metrics.
4. Analyze variance by month, branch, segment, and product. Load the results into Power BI.
5. Turn findings into recommendations with tracking metrics, and write down all assumptions and data limits.

**KPI thresholds:** on track ≥ 100%, warning 95% – <100%, needs attention < 95%. The 30% unsecured lending limit, 3.5% commission cap, 60/40 KPI weights, and the incentive formula are example assumptions, not real policy. See the [KPI dictionary](01_project_scope/kpi_dictionary/kpi_dictionary.md) and [assumptions](08_documentation/assumptions.md).

## Key Findings

**General dataset**

- **The total looks fine, but branch-segment level does not.** Hue branch – SME has the largest gap: about **-7,328 million VND** in revenue. The main driver is a low number of new customers.
- **Incentives are not linked to compliance.** Can Tho branch broke the unsecured lending limit in the last 4 months of 2025, but still hit its KPI in some of those months.
- **Campaign effect vs. base growth.** Da Nang branch – credit cards beat the plan in Q4/2025. The next plan should separate normal growth from the campaign effect.
- **Data quality matters.** Missing and duplicate rows were planted on purpose to show how DQ checks change the reported numbers.

**North dataset** (from the dashboard below)

- Hai Phong is the weakest branch: 97.5% of loan plan and 97.8% of revenue plan.
- Bac Ninh had 2 months over the unsecured lending limit, but still has the highest KPI score (100.9). This is the same incentive issue as above.

Details: [variance analysis](04_analysis/variance_drivers/variance_analysis.md) · [recommendations](06_recommendations/recommendations.md) · [North dashboard spec](05_dashboard/powerbi/dashboard_spec_north.md)

## Dashboard

4 pages, built on the North dataset. All numbers are simulated.

> Dashboard labels are in Vietnamese, because the target users are Vietnamese bank managers.

### 1. Business Performance

KPI summary, actual vs. plan trends, and results by branch.

<img src="05_dashboard/exports/screenshots/01-business-performance.png" alt="Business performance dashboard: loan balance, revenue, monthly trends, and results by branch" width="100%">

### 2. Plan & Variance

Where the plan gap is, by branch, segment, and product.

<img src="05_dashboard/exports/screenshots/02-plan-and-variance.png" alt="Plan vs. actual revenue and variance by branch and segment" width="100%">

### 3. Compliance & Incentives

KPI results and incentive pool, shown next to policy limits.

<img src="05_dashboard/exports/screenshots/03-compliance-and-incentives.png" alt="Unsecured lending ratio, months over the limit, and incentive pool by branch" width="100%">

### 4. Data Quality

Missing or duplicate records to check before analysis.

<img src="05_dashboard/exports/screenshots/04-data-quality.png" alt="Data quality page: missing rows, duplicate keys, and detail table" width="100%">

## Project Structure

```
bank-business-performance-dashboard/
├── 01_project_scope/
│   ├── business_questions/   # Management questions
│   └── kpi_dictionary/       # KPI definitions and thresholds
├── 02_data/
│   ├── raw_simulated/        # General dataset (facts)
│   ├── reference/            # General dataset (dimensions)
│   ├── north_provinces/      # North dataset + generator script
│   └── scripts/              # General dataset generator
├── 03_sql/
│   ├── queries/              # Plan vs. actual, policy compliance, incentive KPI
│   ├── data_quality_checks/  # DQ checks (general dataset)
│   └── north/                # 15 step-by-step queries for the North dataset
├── 04_analysis/
│   ├── variance_drivers/     # Variance analysis by branch and segment
│   └── forecast/             # Balance trend forecast for H2/2026
├── 05_dashboard/
│   ├── powerbi/              # PBIP project, TMDL semantic model, dashboard specs
│   └── exports/screenshots/  # Dashboard images
├── 06_recommendations/       # Actions for managers
├── 07_presentation/          # Presentation outline
├── 08_documentation/         # Assumptions and limits
└── archive/                  # Personal working notes
```

## Where to Start

| If you want to... | Go to |
|---|---|
| Understand the problem | `01_project_scope/` |
| Check the data logic | `02_data/`, then `03_sql/` (DQ checks in `03_sql/data_quality_checks/`) |
| See the results | `04_analysis/variance_drivers/` and `06_recommendations/` |
| See the report design | `05_dashboard/powerbi/dashboard_spec.md` (general) or `dashboard_spec_north.md` (North) |

> Detailed documents are currently in Vietnamese.

## Data & Privacy

This is an independent practice project. It uses only simulated data. No customer data, internal bank data, logins, or secrets are stored here. KPI formulas, policy limits, forecasts, and recommendations are only examples of the method, not advice for any real organization.
