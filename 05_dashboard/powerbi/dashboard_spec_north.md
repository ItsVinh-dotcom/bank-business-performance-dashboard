# Power BI Dashboard Spec - North

Semantic model: `BankKPINorth` (folder `05_dashboard\powerbi\BankKPINorth.SemanticModel`). Data: PostgreSQL, database `bank_kpi`, schema `north`; 4 branches, 01/2025 to 06/2026. All data is simulated.

> Measure names and dashboard labels are in Vietnamese, because the target users are Vietnamese bank managers. This spec gives each measure name as it appears in the model, with an English meaning.

## How to Open and Data Scope

Before opening the report, build the database with `03_sql/north/run_all.sql` (loads the 7 CSV files in `02_data/north_provinces` into schema `north`). Then open `DashboardMienBac.pbip` in Power BI Desktop and refresh. The TMDL model `BankKPINorth` reads the 7 tables through `PostgreSQL.Database("localhost", "bank_kpi")`. The model has 8 star-schema relationships, filtering one way from dimension to fact.

The shared layout has a left rail for the simulated brand and the Year / Province / Branch filters, a page title, KPI cards, and a chart/table area. The `Executive Red` theme uses red as the accent color, with dark blue and warning colors. This is a simulated portfolio project, not an official report of any bank.

## Design Standards

- **Page frame:** light 16:9 canvas; fixed left rail for the simulated brand, dropdown filters, and data notes; content on the right with title/subtitle, KPIs first, trends in the middle, detail table at the bottom.
- **Colors:** red `#A30E33` for identity and key highlights; dark blue `#173F5F` for comparison/result series; teal for good status; amber for warnings. No full red backgrounds, and no light colors for small text.
- **Typography:** Segoe UI / Segoe UI Semibold to display Vietnamese; consistent sentence case; chart and table titles in business Vietnamese, never Power BI's auto-generated English labels such as "by branch_name". Keep YTD/YoY only when the label or tooltip explains it.
- **KPI cards:** same height, white background, clear border, and even padding; the value is the focus, labels short enough not to be cut off. At most 5–6 cards per row.
- **Charts and tables:** 2-column grid where it fits; each chart has its own title and clear units; plan/actual series keep the same colors throughout; tables have short column names, widths that fit the content, and no horizontal scrolling on executive pages.
- **Meaning and integrity:** balance is a month-end snapshot; revenue is a flow/cumulative value; every page states that data is simulated and shows units. Do not create daily trends from monthly data.
- **Preview before sign-off:** check all 4 pages at Fit to page for cut-off text, overlapping visuals, horizontal scrollbars, color contrast, and synced filters; save a PDF preview in `05_dashboard/exports` when a review is needed.

To re-apply the layout without deleting existing queries or pages, close Power BI Desktop and run:

```powershell
python 05_dashboard/powerbi/apply_executive_layout.py --apply
```

Running the command without `--apply` only shows the planned changes. Then reopen `DashboardMienBac.pbip` and refresh the data.

The simulated data is monthly, from 01/2025 to 06/2026, covering 4 branches, segments, and products. Since there is no daily data, trend lines are monthly; do not read them as day-to-day changes.

When moving the project to another machine, update the server and database name in each partition's `PostgreSQL.Database(...)` if they differ from `localhost` / `bank_kpi`.

## Preview Process

- **Local:** open the PBIP in Power BI Desktop. If PBIR files are edited outside Desktop, save changes in Desktop first and choose **Apply external changes** when asked. The theme in `StaticResources/RegisteredResources` must be reloaded when Desktop starts.
- **Review with others:** export the report to PDF from Power BI Desktop, save it in `05_dashboard/exports`, and check all 4 pages before presenting.
- **Browser preview:** use the report URL in Power BI Service if the report is published to a private workspace and the browser session is signed in. Do not use **Publish to web** for this project.

## Available Measures

| Group | Measure (as in model) | Meaning |
|---|---|---|
| Plan vs. actual | `Dư nợ kế hoạch`, `Dư nợ thực tế` | Planned / actual balance |
| | `Tỷ lệ HT dư nợ`, `Chênh lệch dư nợ` | Balance achievement rate / balance variance |
| | `Doanh thu kế hoạch`, `Doanh thu thực tế` | Planned / actual revenue |
| | `Tỷ lệ HT doanh thu`, `Chênh lệch doanh thu` | Revenue achievement rate / revenue variance |
| | `KH mới kế hoạch`, `KH mới thực tế`, `Tỷ lệ HT khách hàng mới` | Planned / actual new customers, new customer achievement rate |
| Policy and incentives | `Số tháng vi phạm hạn mức không TSBĐ` | Months over the unsecured lending limit |
| | `Điểm KPI trung bình`, `Tỷ lệ tháng đạt KPI` | Average KPI score, share of months meeting KPI |
| | `Quỹ incentive`, `Quỹ có điều kiện tuân thủ` | Incentive pool, compliance-conditioned pool |
| Data quality | `Số dòng thiếu doanh thu` | Rows with missing revenue (target 0) |
| | `Số dòng trùng khóa` | Rows with duplicate keys (target 0) |

## Page 1: North Executive Summary

Summary page for regional and branch directors. The left rail has Year, Province, and Branch filters; select a branch in the table to drill down. With no filter, the latest year with data is the default.

Five cards at the top: month-end balance, balance growth year-to-date, balance growth year-over-year, cumulative revenue, and revenue growth year-over-year. Two line charts show planned/actual balance and planned/actual revenue by month, separately. The branch table focuses on month-end balance achievement, balance growth quarter-to-date, cumulative revenue achievement, revenue growth year-over-year, KPI score, and months over the limit.

Conventions: balance is the value at the reporting month, compared with January, the first month of the quarter, and the same month last year; revenue is a flow, compared year-to-date against plan and the same period last year. If 2025 is selected, year-over-year growth is blank because there is no 2024 data.

## Page 2: Plan vs. Actual

Clustered column chart: x-axis is dim_branch[branch_name], values are `Doanh thu kế hoạch` and `Doanh thu thực tế`.

Matrix: rows are dim_branch[branch_name], columns are dim_segment[segment_name], value is `Chênh lệch doanh thu`. Conditional formatting: red for negative values. Expected: the Hai Phong × SME cell is clearly negative.

Table: dim_segment[segment_name], dim_product[product_name], `Tỷ lệ HT dư nợ`, `Tỷ lệ HT doanh thu`, `Chênh lệch doanh thu`. Used to drill down to product.

Note: the model reads the raw table, so the 2 rows with missing revenue (Hanoi branch, 2025-03 and 2025-12) still count toward plan but have actual revenue of 0. As a result, the Hanoi × Retail cell shows the largest shortfall, while the cleaned numbers (`03_sql/north/08_variance_ranking.sql`) show that Hai Phong × SME is the pair with the largest shortfall. Page 4 lists these 2 rows. Next step: point the model to the clean view.

## Page 3: Policy and Incentives

Line chart: x-axis is dim_month[month], value is the average of fact_policy_check[unsecured_loan_ratio], legend is dim_branch[branch_name]. Add a reference line for the 30% limit (from fact_policy_check[unsecured_loan_limit]). Expected: Bac Ninh branch goes over the limit in November and December 2025.

Matrix: rows are dim_branch[branch_name], columns are dim_month[quarter], value is `Số tháng vi phạm hạn mức không TSBĐ`. Red when greater than 0.

Clustered column chart: x-axis is dim_branch[branch_name], values are `Quỹ incentive` and `Quỹ có điều kiện tuân thủ`. The gap between the two columns is the bonus affected by breaches, used to support the recommendation.

Scatter chart: one point per branch. X-axis is `Tỷ lệ HT doanh thu`, y-axis is `Điểm KPI trung bình`, details is dim_branch[branch_name]. Used to discuss branches that meet KPI but breach policy.

## Page 4: Data Quality

Card row: `Số dòng thiếu doanh thu`, `Số dòng trùng khóa`. Expected: 2 and 1.

Table "Các dòng dữ liệu cần kiểm tra" (rows to check): month, branch_id, segment_id, product_id, plus two measures `Vấn đề dữ liệu` (labels "Thiếu doanh thu" = missing revenue / "Trùng khóa" = duplicate key) and `Doanh thu dòng lỗi` (revenue of the error row). Both measures return blank for valid rows, so the table shows only error rows (expected 3 rows: 2 missing, 1 duplicate). Turn off the total row.

Card "Quy tắc kiểm tra" (check rules) at the bottom: defines DQ01 and DQ02 and how missing and duplicate rows are handled. These rules are defined in section 4 of the [KPI dictionary](../../01_project_scope/kpi_dictionary/kpi_dictionary.md#4-data-quality-checks).

## Checks Before Presenting

Total balance achievement is about 100.6%. Average KPI score is about 100. Months over the unsecured lending limit = 2 (Bac Ninh branch, November and December 2025). Rows with missing revenue = 2. Rows with duplicate keys = 1. If a number differs, check filters and relationships before trusting it.

## Limitations and Next Steps

The dashboard currently covers plan vs. actual by branch, segment, and product, plus KPI, incentives, compliance, and data quality. The data does not yet include a detailed budget, daily balances, customer-level profit, or branch-level forecasts; do not infer these metrics. Daily trends would need a daily fact table clearly labeled as simulated, or suitable public data.
