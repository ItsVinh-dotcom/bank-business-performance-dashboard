--- Toàn miền Bắc mỗi tháng doanh thu đạt bao nhiêu % kế hoạch ---
CREATE OR REPLACE VIEW north.v_monthly_revenue AS 
SELECT 
	month,
	SUM(plan_revenue_mn) AS plan_rev,
	SUM(actual_revenue_mn) AS actual_rev,
	SUM(actual_revenue_mn) - SUM(plan_revenue_mn) AS var_revenue_mn,
	ROUND( SUM(actual_revenue_mn) / SUM(plan_revenue_mn) * 100, 2) AS rev_ach
FROM north.v_perf_clean
WHERE has_revenue = 1
GROUP BY month;
-- Kết luận: Toàn miền Bắc đạt 99–102% kế hoạch doanh thu mỗi tháng (cao nhất 2025-11: 101,76%; thấp nhất 2026-05: 99,14%),
-- nhưng từ 2026-02 trở đi cả 5 tháng đều dưới 100% → xu hướng đi xuống, cần tách theo chi nhánh/sản phẩm để tìm nguồn hụt.
-- AVG của tỷ lệ cho mỗi dòng trọng số bằng nhau, nên sản phẩm nhỏ đạt cao sẽ che sản phẩm lớn đạt thấp. Tỷ lệ hoàn thành phải là tổng thực tế chia tổng kế hoạch, để dòng lớn có trọng số lớn