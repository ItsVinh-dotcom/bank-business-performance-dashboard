-- Bài 7. Báo cáo theo quý — `07_quarterly.sql` (bẫy quan trọng nhất)
-- Schema: north | PostgreSQL 17 | Spec: 08_documentation/LO_TRINH_SQL_BANK_KPI.md
-- Đề: Theo quý và chi nhánh: doanh thu đạt bao nhiêu % kế hoạch, dư nợ cuối quý bao nhiêu và đạt bao nhiêu % kế hoạch.
-- Đầu ra: `quarter, branch_name, rev_ach, actual_balance_end_bn, bal_ach_end`. 24 dòng.

WITH flow AS (
SELECT
	quarter,
	branch_name,
	SUM(actual_revenue_mn) / SUM(plan_revenue_mn) * 100 AS rev_ach
FROM north.v_perf_clean
WHERE has_revenue = 1
GROUP BY quarter, branch_name
),
stock AS (
SELECT
	quarter,
	MAX(month) AS quarter_end_month,
	branch_name,
	SUM(actual_balance_bn) AS actual_balance_end_bn,
	SUM(actual_balance_bn) / SUM(plan_balance_bn) * 100 AS bal_ach_end
FROM north.v_perf_clean
WHERE month_num IN (3,6,9,12)
GROUP BY quarter, branch_name
)

SELECT
	f.quarter,
	f.branch_name,
	ROUND(f.rev_ach, 2) AS rev_ach,
	s.actual_balance_end_bn,
	ROUND(s.bal_ach_end, 2) AS bal_ach_end
FROM flow f
JOIN stock s ON f.quarter = s.quarter AND f.branch_name = s.branch_name
ORDER BY quarter_end_month, branch_name
/*
Kết luận chung
- Không có chi nhánh x quý nào ở mức đỏ về cả doanh số lẫn dư nợ
- rev_ach dưới 100% ở 8/24 ô, bal_ach_end dưới 100% ở 11/24 ô. Phần lớn các ô dưới 100% chỉ hụt nhẹ (99% trở lên)
- Hải Phòng là chi nhánh duy nhất chỉ đạt cả 2 chỉ tiêu dưới 98% 
*/