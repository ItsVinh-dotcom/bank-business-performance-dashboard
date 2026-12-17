-- 09_driver_hp_sme.sql — Nguyên nhân của HP – SME
-- Mục đích: HP – SME hụt từ khi nào và do đâu: số khách hàng mới, quy mô dư nợ hay lợi suất?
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
Ghi chú kỹ thuật:
- So sánh month >= '2026-01' trên kiểu text an toàn vì cả cột cùng định dạng 'YYYY-MM'.
*/
