-- Bài 3. DQ04: kiểm tra khóa tham chiếu fact_performance -> 4 bảng dim
-- Đáp số: 4 dòng, so_dong_loi = 0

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

-- Khi chạy ra 0 --> bằng chứng cho thấy dữ liệu sạch. tuy nhiên không vì thế mà bỏ qua. dữ liệu được update hàng ngày do đó phải liên tục chạy để đảm bảo các dữ liệu mới không bị lỗi
-- Có mã lạ mà dùng INNER JOIN --> Các dòng có mã lạ bị loại mà không có cảnh báo, nên tổng dư nợ và doanh thu bị thấp hơn thực tế.
-- Cách phát hiện: Sum kêt quả trước và sau khi sử dụng inner join. nếu số tổng thấp hơn chứng tỏ đã có dòng bị thụt
