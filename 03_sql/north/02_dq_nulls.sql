-- 02_dq_nulls.sql — DQ01: thiếu doanh thu thực tế trong fact_performance

-- 1. Những dòng nào thiếu actual_revenue_mn?
--    Kết quả: 2 dòng, 2025-03 HN CN VTD và 2025-12 HN SME TGKH.
SELECT 
	month,
	branch_id,
	segment_id,
	product_id,
	plan_revenue_mn,
	actual_revenue_mn
FROM north.fact_performance
WHERE actual_revenue_mn IS NULL;

-- 2. Tổng số dòng, số dòng có doanh thu, số dòng thiếu.
--    Kết quả: 505 | 503 | 2. COUNT(cột) bỏ qua NULL, COUNT(*) thì không.
SELECT
	COUNT (*) AS tong_so_dong,
	COUNT (actual_revenue_mn) AS so_dong_co_doanh_thu,
	COUNT (*) - COUNT(actual_revenue_mn) AS so_dong_thieu
FROM north.fact_performance;

-- Vì sao quan trọng:
-- - SUM bỏ qua NULL. Nếu tính SUM(actual) / SUM(plan) mà không xử lý, tử số thiếu dòng nhưng mẫu số vẫn đủ,
--   nên tỷ lệ hoàn thành bị kéo thấp xuống.
-- - Cách xử lý: loại dòng thiếu ở cả tử số lẫn mẫu số (cờ has_revenue trong view sạch 04).
