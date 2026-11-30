-- Câu 1: những dòng nào có actual_revenue_mn bị NULL? Đầu ra gồm 4 cột khóa và plan_revenue_mn. Đáp số: 2 dòng, 2025-03 HN CN VTD và 2025-12 HN SME TGKH.
SELECT 
	month,
	branch_id,
	segment_id,
	product_id,
	plan_revenue_mn,
	actual_revenue_mn
FROM north.fact_performance
WHERE actual_revenue_mn IS NULL; -- đây là điều kiện để lọc ra những dòng có actual_revenue_mn bị NULL
-- Câu 2: một dòng kết quả gồm tong_so_dong | so_dong_co_doanh_thu | so_dong_thieu. Đáp số: 505 | 503 | 2.
SELECT
	COUNT (*) AS tong_so_dong,
	COUNT (actual_revenue_mn) AS so_dong_co_doanh_thu,
	COUNT (*) - COUNT(actual_revenue_mn) AS so_dong_thieu
FROM north.fact_performance;
-- count bỏ qua null quan trọng vì tự động bỏ qua các giá trị rỗng
-- nếu thiếu một dòng như bạn nói thì sum(actual) / sum(plan) --> tỉ lệ sẽ thấp xuống do duplicate một dòng sum(plan) doanh số
-- (chấm bài): COUNT, SUM bỏ qua null --> khi tính tỷ lệ, tử số và mẫu số maybe bị tính trên hai tập dòng khác nhau
-- (chấm bài): tỷ lệ là sum(actual) / sum(plan) --> thiếu actual, cộng đủ plan thì tỷ lệ bị thấp xuống --> sai
-- (chấm bài): cách xử lý: loại dòng thiếu ở CẢ TỈ SỐ LẪN MẪU SỐ
