-- Bài 11. Tháng bắt đầu lệch — `11_onset_lag.sql`
-- Schema: north | PostgreSQL 17 | Spec: 08_documentation/LO_TRINH_SQL_BANK_KPI.md
-- Đề: Với từng chi nhánh, theo BAL_ACH tháng (cộng tất cả sản phẩm như Bài 6), tháng nào lần đầu tiên rơi xuống dưới 98%? So với tháng trước giảm bao nhiêu điểm %?
-- Đầu ra: `branch_name, thang_dau_tien, bal_ach, bal_ach_thang_truoc, chenh_lech_diem`. Chi nhánh không có tháng nào dưới 98% thì không hiện.

WITH monthly AS(
SELECT
	month,
	branch_name,
	SUM(plan_balance_bn) AS plan_balance_bn,
	SUM(actual_balance_bn) AS actual_balance_bn,
	SUM(actual_balance_bn) / SUM(plan_balance_bn) *100 AS bal_ach
FROM north.v_perf_clean
GROUP BY month, branch_name
),
with_lag AS(
SELECT
	branch_name,
	month,
	bal_ach,
	LAG(bal_ach) OVER (PARTITION BY branch_name ORDER BY month) AS bal_ach_thang_truoc
FROM monthly
),
below AS(
SELECT
	*,
	ROW_NUMBER() OVER (PARTITION BY branch_name ORDER BY month) AS rn
FROM with_lag
WHERE bal_ach < 98
)
SELECT
	branch_name,
	month AS thang_dau_tien,
	ROUND(bal_ach, 2) AS bal_ach,
	ROUND(bal_ach_thang_truoc, 2) AS bal_ach_thang_truoc,
	ROUND(bal_ach - bal_ach_thang_truoc, 2) AS chenh_lech
FROM below
WHERE rn = 1
ORDER BY branch_name;
/*
Câu hỏi bảo vệ
- Tác dụng của partition by: chia 72 dòng thành 4 nhóm độc lập, mỗi chi nhánh 1 nhóm --> để LAG nhìn
- 
*/