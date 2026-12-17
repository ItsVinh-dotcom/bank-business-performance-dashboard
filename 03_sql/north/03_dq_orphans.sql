-- 03_dq_orphans.sql — DQ04: khóa trong fact_performance không có trong bảng dim
-- Kết quả: cả 4 khóa đều có so_dong_loi = 0.

SELECT
	'branch_id' AS loai_khoa,
	COUNT(*) AS so_dong_loi
FROM north.fact_performance fp
LEFT JOIN north.dim_branch b ON fp.branch_id = b.branch_id
WHERE b.branch_id IS NULL

UNION ALL

SELECT
	'product_id' AS loai_khoa,
	COUNT(*) AS so_dong_loi
FROM north.fact_performance fp
LEFT JOIN north.dim_product p ON fp.product_id = p.product_id
WHERE p.product_id IS NULL

UNION ALL

SELECT
	'segment_id' AS loai_khoa,
	COUNT(*) AS so_dong_loi
FROM north.fact_performance fp
LEFT JOIN north.dim_segment s ON fp.segment_id = s.segment_id
WHERE s.segment_id IS NULL

UNION ALL

SELECT
	'month' AS loai_khoa,
	COUNT(*) AS so_dong_loi
FROM north.fact_performance fp
LEFT JOIN north.dim_month m ON fp.month = m.month
WHERE m.month IS NULL;

-- Ghi chú:
-- - Kết quả 0 là bằng chứng dữ liệu hiện tại sạch, nhưng vẫn phải chạy lại mỗi lần nạp dữ liệu mới.
-- - Vì sao cần kiểm tra: nếu có mã lạ mà báo cáo dùng INNER JOIN, các dòng đó bị loại không cảnh báo,
--   tổng dư nợ và doanh thu thấp hơn thực tế.
-- - Cách phát hiện nhanh: so tổng trước và sau INNER JOIN; tổng giảm nghĩa là có dòng bị rơi.
