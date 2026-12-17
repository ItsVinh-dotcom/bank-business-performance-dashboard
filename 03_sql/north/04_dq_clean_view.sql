-- 04_dq_clean_view.sql — View sạch v_perf_clean, mọi view phân tích phía sau đọc từ đây
-- - Bỏ dòng chép thừa (DISTINCT trên toàn bộ cột, xem 01).
-- - Giữ dòng thiếu doanh thu nhưng gắn cờ has_revenue = 0 (xem 02): xóa thì mất luôn số kế hoạch thật.
-- - Ghép tên chi nhánh, phân khúc, sản phẩm, năm, quý để phân tích.
-- - Không sửa CSV gốc: dữ liệu gốc giữ nguyên, phần làm sạch nằm trong view để kiểm tra lại được.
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
/*
Kiểm tra view (chạy tay khi cần):
SELECT COUNT(*) FROM north.v_perf_clean; --result: 504

SELECT SUM(has_revenue) FROM north.v_perf_clean; --result: 502

-- Không loại dòng thiếu: tỷ lệ bị kéo thấp
SELECT
	SUM(plan_revenue_mn) AS tong_ke_hoach,
	SUM(actual_revenue_mn) AS tong_thuc_te,
	ROUND( SUM(actual_revenue_mn) / SUM(plan_revenue_mn) * 100, 2) AS REV_ACH --result: 99.84
FROM north.v_perf_clean;
-- Cách A: lọc has_revenue = 1
SELECT 
	SUM(plan_revenue_mn) AS tong_ke_hoach,
	SUM(actual_revenue_mn) AS tong_thuc_te,
	ROUND( SUM(actual_revenue_mn) / SUM(plan_revenue_mn) * 100, 2) AS REV_ACH --result: 100.29
FROM north.v_perf_clean
WHERE has_revenue = 1;
-- Cách B: chỉ loại phần kế hoạch của dòng thiếu, kết quả giống cách A
SELECT
	SUM(CASE WHEN has_revenue = 1 THEN plan_revenue_mn END) AS tong_ke_hoach,
	SUM(actual_revenue_mn) AS tong_thuc_te,
	ROUND( SUM(actual_revenue_mn) / SUM(CASE WHEN has_revenue = 1 THEN plan_revenue_mn END) * 100, 2) AS REV_ACH --result: 100.29
FROM north.v_perf_clean;

-- Kết luận: không loại dòng thiếu thì toàn miền Bắc đạt 99,84%; loại đúng thì 100,29%.
-- Chỉ 2 dòng NULL đã đổi kết luận từ "hụt kế hoạch" sang "vượt kế hoạch".
*/