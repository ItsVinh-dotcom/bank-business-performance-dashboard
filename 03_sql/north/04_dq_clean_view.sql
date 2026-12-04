---------------------------------THIS IS CREATING VIEW-----------------------------------------
CREATE OR REPLACE VIEW north.v_perf_clean AS 
WITH fact_dedup AS (
	SELECT DISTINCT month, branch_id, segment_id, product_id, plan_balance_bn, actual_balance_bn, plan_revenue_mn, actual_revenue_mn, plan_new_customers, actual_new_customers
	FROM north.fact_performance
)
SELECT 
	f.month, f.branch_id, f.segment_id, f.product_id, f.plan_balance_bn, f.actual_balance_bn, f.plan_revenue_mn, f.actual_revenue_mn, f.plan_new_customers, f.actual_new_customers,
	b.branch_name,
	s.segment_name,
	p.product_name,
	p.product_group,
	m.year,
	m.month_num,
	m.quarter,
	CASE WHEN f.actual_revenue_mn IS NOT NULL THEN 1 ELSE 0 END AS has_revenue
FROM fact_dedup f
JOIN north.dim_branch b ON f.branch_id = b.branch_id 
JOIN north.dim_month m ON f.month = m.month
JOIN north.dim_product p ON f.product_id = p.product_id
JOIN north.dim_segment s ON f.segment_id = s.segment_id;
--sử dụng inner join là vì 
---------------------------------THIS IS TESTING VIEW-----------------------------------------
SELECT COUNT(*) FROM north.v_perf_clean; --result: 504

SELECT SUM(has_revenue) FROM north.v_perf_clean; --result: 502

----cách sai: không loại dòng thiếu-------
SELECT
	SUM(plan_revenue_mn) AS tong_ke_hoach,
	SUM(actual_revenue_mn) AS tong_thuc_te,
	ROUND( SUM(actual_revenue_mn) / SUM(plan_revenue_mn) * 100, 2) AS REV_ACH --result: 99.84
FROM north.v_perf_clean;
------cách A: thêm lọc has_revenue = 1----
SELECT 
	SUM(plan_revenue_mn) AS tong_ke_hoach,
	SUM(actual_revenue_mn) AS tong_thuc_te,
	ROUND( SUM(actual_revenue_mn) / SUM(plan_revenue_mn) * 100, 2) AS REV_ACH --result: 100.29
FROM north.v_perf_clean
WHERE has_revenue = 1;
------cách B: thêm lọc has_revenue = 1 trực tiếp từ plan_revenue_mn----
SELECT
	SUM(CASE WHEN has_revenue = 1 THEN plan_revenue_mn END) AS tong_ke_hoach,
	SUM(actual_revenue_mn) AS tong_thuc_te,
	ROUND( SUM(actual_revenue_mn) / SUM(CASE WHEN has_revenue = 1 THEN plan_revenue_mn END) * 100, 2) AS REV_ACH --result: 100.29
FROM north.v_perf_clean;

--câu hỏi bảo vệ 1: cách sai lệch theo hướng chưa lọc dòng không có actual_revenue --> tỉ lệ bị thay đổi (giảm xuống) do actual rev giữ nguyên còn plan_rev bị duplicate lên 1 dòng
--câu hỏi bảo vệ 2: làm view thay vì sửa csv là để tôn trọng data gốc, chỉ dựng view riêng để tiện theo dõi trực tiếp base trên original data. 

