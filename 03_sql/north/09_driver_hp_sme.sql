-- Bài 9. Nguyên nhân của HP – SME — `09_driver_hp_sme.sql`
-- Schema: north | PostgreSQL 17 | Spec: 08_documentation/LO_TRINH_SQL_BANK_KPI.md
-- Đề: HP – SME hụt từ khi nào và do đâu: số khách hàng mới, quy mô dư nợ hay lợi suất?
-- Đầu ra: `product_name, giai_doan` (`'2025'`, `'2026H1'`), `bal_ach, rev_ach, new_ach`. 4 dòng.

SELECT
	product_name,
	CASE
		WHEN month >= '2026-01' THEN '2026H1'
		ELSE '2025' END 
	AS giai_doan,
	ROUND(SUM(actual_balance_bn) / SUM(plan_balance_bn) * 100,2) AS bal_ach,
	ROUND(SUM(actual_revenue_mn) / SUM(CASE WHEN has_revenue = 1 THEN plan_revenue_mn END) * 100,2) AS rev_ach,
	ROUND(SUM(actual_new_customers)::numeric  / SUM(plan_new_customers) * 100,2) AS new_ach
FROM north.v_perf_clean 
WHERE branch_name = 'CN Hải Phòng' AND segment_name = 'SME'
GROUP BY
	giai_doan,
	product_name
ORDER BY giai_doan, product_name;
/*
Kết luận: cho riêng phân khúc SME của CN Hải Phòng
- Giai đoạn 2025 bám kế hoạch, còn GĐ 2026 bắt đầu chệch khỏi kế hoạch
- Từ 2026 cả hai dòng sản phẩm cùng hụt ở mức ~9%
- Các tỉ lệ bằng nhau là do số lượng khách hàng mới giảm đồng loạt, không phải giá hay cơ cấu sản phẩm
----> Action: xem lại kênh tiếp cận khách hàng SME ở Hải Phòng, không giảm lãi suất	
Câu hỏi bảo vệ:
1. Nguyên nhân nghiêng về giá hoặc lợi suất. "vì doanh thu ≈ dư nợ × lợi suất; dư nợ gần đạt mà doanh thu hụt nhiều thì lợi suất trên mỗi đồng dư nợ đã giảm (hạ lãi suất, miễn phí, hoặc chuyển sang sản phẩm lợi suất thấp)."
2. month là kiểu text an toàn khi cả cột có cùng một cấu trúc giá trị: yyyy-mm. nếu như không trúng thì có thể convert sang kiểu date hoặc là đổi cột so sánh, ví dụ như lấy cột year hoặc month
*/
