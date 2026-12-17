-- 06_branch_month_heatmap.sql — Bản đồ nhiệt chi nhánh × tháng
-- Mục đích: Tỷ lệ hoàn thành dư nợ (BAL_ACH) của từng chi nhánh theo từng tháng, kèm trạng thái màu.
-- Đầu ra: `month, branch_name, plan_balance_bn, actual_balance_bn, bal_ach, trang_thai` (`'Đạt'`, `'Cảnh báo'`, `'Đỏ'`). 72 dòng.

/*
Kết luận:
- Không có ô nào ở mức "Đỏ" (dưới 95%).
- CN Hải Phòng ở mức Cảnh báo liên tục 7 tháng: T12/2025 và 6 tháng đầu 2026 (T11/2025 vẫn Đạt).
*/
CREATE OR REPLACE VIEW north.v_branch_month_heatmap AS
WITH general_table AS(
SELECT
	month,
	branch_name,
	SUM(plan_balance_bn) AS plan_balance_bn,
	SUM(actual_balance_bn) AS actual_balance_bn,
	SUM(actual_balance_bn) / SUM(plan_balance_bn) *100 AS bal_ach 
FROM north.v_perf_clean
GROUP BY month, branch_name
)
,
heatmap AS (
SELECT
	month,
	branch_name,
	plan_balance_bn,
	actual_balance_bn,
	ROUND(bal_ach, 1) AS bal_ach,
	CASE
		WHEN bal_ach >= 100 THEN 'Đạt'
		WHEN bal_ach >= 95 THEN 'Cảnh báo'
		ELSE 'Đỏ'
	END AS trang_thai
FROM general_table
)
SELECT * FROM heatmap;


/*
-- Kiểm tra (chạy tay):
SELECT trang_thai, COUNT(*) AS soluong
FROM north.v_branch_month_heatmap
GROUP BY trang_thai; -- kết quả: 43 đạt, 29 cảnh báo
SELECT 
	branch_name,
	month,
	bal_ach
FROM north.v_branch_month_heatmap
ORDER BY bal_ach DESC -- kết quả: CN Bắc Ninh 2025-12 . bal_ach = 104.5%
LIMIT 1;
*/

-- 6b. Tách theo nhóm sản phẩm: thêm `product_group` vào grain.
CREATE OR REPLACE VIEW north.v_branch_month_product_heatmap AS
WITH general_table AS (
SELECT
	month,
	branch_name,
	product_group,
	SUM(plan_balance_bn) AS plan_balance_bn,
	SUM(actual_balance_bn) AS actual_balance_bn,
	SUM(actual_balance_bn) / SUM(plan_balance_bn) *100 AS bal_ach
FROM north.v_perf_clean
GROUP BY month, branch_name, product_group
),
heatmap AS (
SELECT
	month,
	branch_name,
	product_group,
	plan_balance_bn,
	actual_balance_bn,
	ROUND(bal_ach, 1) AS bal_ach,
	CASE
		WHEN bal_ach >= 100 THEN 'Đạt'
		WHEN bal_ach >= 95 THEN 'Cảnh báo'
		ELSE 'Đỏ'
	END AS trang_thai
FROM general_table
)
SELECT * FROM heatmap;

/*
-- Kiểm tra 6b (ra số trong phần kết luận bên dưới):
SELECT
	product_group,
	trang_thai,
	COUNT(*) AS so_luong
FROM north.v_branch_month_product_heatmap
GROUP BY product_group, trang_thai
ORDER BY product_group, trang_thai DESC;
*/

/*
Kết luận:
- Có 3 nhóm bao gồm Huy động, Thẻ & thanh toán, Tín dụng
	+ Huy động: 35 đạt, 37 cảnh báo
	+ Thẻ & thanh toán: 32 đạt, 40 cảnh báo
	+ Tín dụng: 44 đạt, 28 cảnh báo
- Nhóm thẻ & thanh toán kéo xuống nhiều nhất (nhiều ô cảnh báo nhất)
- Không nên gộp Huy động và Tín dụng vào một tỷ lệ:
	+ Huy động: tiền khách gửi, là nợ của ngân hàng phải trả khách.
	+ Tín dụng: tiền ngân hàng cho vay, là nợ của khách phải trả ngân hàng.
	+ Gộp lại thì hai nhóm bù trừ nhau, báo cáo trông đẹp và che mất chỉ số xấu.
*/