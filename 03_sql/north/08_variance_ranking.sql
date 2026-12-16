-- Bài 8. Cặp chi nhánh–phân khúc lệch nhiều nhất — `08_variance_ranking.sql`
-- Schema: north | PostgreSQL 17 | Spec: archive/sql_walkthrough.md
-- Đề: Trong toàn kỳ 18 tháng, cặp chi nhánh × phân khúc nào hụt doanh thu so với kế hoạch nhiều nhất?
-- Đầu ra: `branch_name, segment_name, plan_revenue_mn, actual_revenue_mn, var_revenue_mn, rev_ach, hang`. 12 dòng, sắp theo var tăng dần.

CREATE OR REPLACE VIEW north.v_variance_ranking AS
WITH pair AS (
SELECT
	branch_name,
	segment_name,
	SUM(plan_revenue_mn) AS plan_revenue_mn,
	SUM(actual_revenue_mn) AS actual_revenue_mn
FROM north.v_perf_clean	
WHERE has_revenue = 1
GROUP BY 
	branch_name,
	segment_name
)

SELECT 
	branch_name,
	segment_name,
	plan_revenue_mn,
	actual_revenue_mn,
	actual_revenue_mn - plan_revenue_mn AS var_revenue_mn, --nếu số dương là vượt kế hoạch, nếu số âm --> không đạt kế hoạch --> sort theo từ âm đến dương
	ROUND(actual_revenue_mn / plan_revenue_mn * 100, 2) AS rev_ach,
	RANK() OVER (ORDER BY actual_revenue_mn - plan_revenue_mn) AS hang
FROM pair;
/*
Kết luận: 
- Phân khúc doanh nghiệp vừa và nhỏ SME của CN Hải Phòng hụt doanh thu so với kế hoạch nhiều nhất, ~1.47 tỉ VND trong toàn kỳ 18 tháng
- Cần phải xếp hạng theo số tuyệt đối vì các lãnh đạo cần biết thực sự mất bao nhiêu tiền, không phải phần trăm. Phần trăm lớn nhưng số tiền có thể rất nhỏ chỉ vài triệu, vài chục M. phần trăm nhỏ nhưng số tiền hụt có thể lên tới hàng tỷ VND
- Phân khúc SME của chi nhánh Hải Phòng có giá trị chênh lệch gấp hơn 5 lần so với phân khúc KHCN của CN Hà Nội (~265 triệu)
- Lưu ý: `has_revenue = 1` loại 2 dòng thiếu doanh thu (Bài 2: 2025-03 HN CN VTD, 2025-12 HN SME TGKH) khỏi cả kế hoạch lẫn thực tế.
  Dashboard trang 2 không loại 2 dòng này: vẫn cộng kế hoạch (3.072 triệu của dòng 2025-03) nhưng thực tế tính bằng 0,
  nên HN × Cá nhân hiện −3.338 triệu và bị xếp hụt nhiều nhất. Kết luận đúng là HP × SME; chỉ 1 dòng NULL đã làm đổi chi nhánh yếu nhất.
*/
