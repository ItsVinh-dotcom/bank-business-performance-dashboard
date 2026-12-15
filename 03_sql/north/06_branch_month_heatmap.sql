-- Bài 6. Bản đồ nhiệt chi nhánh × tháng — `06_branch_month_heatmap.sql`
-- Schema: north | PostgreSQL 17 | Spec: archive/sql_walkthrough.md
-- Đề: Tỷ lệ hoàn thành dư nợ (BAL_ACH) của từng chi nhánh theo từng tháng, kèm trạng thái màu.
-- Đầu ra: `month, branch_name, plan_balance_bn, actual_balance_bn, bal_ach, trang_thai` (`'Đạt'`, `'Cảnh báo'`, `'Đỏ'`). 72 dòng.

/*
Kết luận 1: Không có ô nào bị đỏ
Kết luận 2: Không có ô nào đạt mức "Đỏ" tức dưới 95%, nhưng chi nhánh Hải Phòng đạt mức cảnh báo liên tục trong 7 tháng, bao gồm T12-25 và 6 tháng đầu năm 2026
HP tháng 11/2025 là Đạt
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
--check 1--
SELECT trang_thai, COUNT(*) AS soluong
FROM north.v_branch_month_heatmap
GROUP BY trang_thai; -- kết quả: 43 đạt, 29 cảnh báo
--check 2--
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
--check 6b-- (ra số trong phần kết luận bên dưới)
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
- Không thể gộp 2 nhóm vì bản chất huy động và tín dụng là hai hình thức kinh doanh khác nhau
	+ huy động: khách hàng gửi tiền vào ngân hàng. đứng ở view ngân hàng, khoản tiền này dc coi là nợ của ngân hàng phải trả cho khách hàng 
	+ tín dụng: mua trước trả sau. đứng ở view ngân hàng, khoản tiền này dc coi là nợ của khách hàng phải trả cho ngân hàng
--> hai hình thức này nếu gộp vào nhau sẽ bù trừ lẫn nhau và cho ra kết quả báo cáo đẹp. --> khó phát hiện được các chỉ số xấu hoặc có vấn đề
*/