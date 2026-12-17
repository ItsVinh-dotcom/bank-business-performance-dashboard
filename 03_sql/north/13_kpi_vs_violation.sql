-- 13_kpi_vs_violation.sql — KPI có thưởng cho vi phạm không?
-- Mục đích: Ở chi nhánh BN, so sánh các tháng vi phạm với các tháng không vi phạm. Sau đó mô phỏng: nếu tháng vi phạm bị cắt incentive về 0 thì tổng quỹ và thứ hạng thay đổi thế nào?
-- Đầu ra 13a: `co_vi_pham, so_thang, kpi_tb, incentive_tb, rev_ach_tb`. 2 dòng.
-- Đầu ra 13b: `branch_name, quy_hien_tai, quy_sau_dieu_kien, hang_truoc, hang_sau`. 4 dòng.
--
-- Định nghĩa vi phạm giống 12: vượt hạn mức không TSBĐ (K15) HOẶC vượt trần hoa hồng (K17).

-- ===== 13a. BN: tháng vi phạm so với tháng không vi phạm =====
CREATE OR REPLACE VIEW north.v_bn_violation_compare AS
WITH flagged AS (
SELECT
	i.month,
	i.branch_id,
	i.kpi_score,
	i.incentive_pool_mn,
	i.revenue_achievement,
	(p.unsecured_loan_ratio > p.unsecured_loan_limit
	 OR p.commission_ratio > p.commission_cap) AS vi_pham
FROM north.fact_incentive i
JOIN north.fact_policy_check p ON p.month = i.month AND p.branch_id = i.branch_id
)
SELECT
	CASE WHEN vi_pham THEN 'Có' ELSE 'Không' END AS co_vi_pham,
	COUNT(*) AS so_thang,
	ROUND(AVG(kpi_score), 2) AS kpi_tb,
	ROUND(AVG(incentive_pool_mn), 2) AS incentive_tb,
	ROUND(AVG(revenue_achievement) * 100, 2) AS rev_ach_tb
FROM flagged
WHERE branch_id = 'BN'
GROUP BY vi_pham;


-- ===== 13b. Mô phỏng: tháng vi phạm bị cắt incentive về 0 =====
CREATE OR REPLACE VIEW north.v_incentive_simulation AS
WITH flagged AS (
SELECT
	i.month,
	i.branch_id,
	i.incentive_pool_mn,
	(p.unsecured_loan_ratio > p.unsecured_loan_limit
	 OR p.commission_ratio > p.commission_cap) AS vi_pham
FROM north.fact_incentive i
JOIN north.fact_policy_check p ON p.month = i.month AND p.branch_id = i.branch_id
),
fund AS (
SELECT
	branch_id,
	SUM(incentive_pool_mn) AS quy_hien_tai,
	SUM(CASE WHEN vi_pham THEN 0 ELSE incentive_pool_mn END) AS quy_sau_dieu_kien
FROM flagged
GROUP BY branch_id
)
SELECT
	b.branch_name,
	f.quy_hien_tai,
	f.quy_sau_dieu_kien,
	RANK() OVER (ORDER BY f.quy_hien_tai DESC) AS hang_truoc,
	RANK() OVER (ORDER BY f.quy_sau_dieu_kien DESC) AS hang_sau
FROM fund f
JOIN north.dim_branch b ON b.branch_id = f.branch_id;

/*
Kết quả 13a (BN):
  co_vi_pham | so_thang | kpi_tb | incentive_tb | rev_ach_tb
  Có         |        2 | 104.97 |        22.40 |     106.37
  Không      |       16 | 100.41 |        15.62 |     100.53

Kết quả 13b:
  branch_name     | quy_hien_tai | quy_sau_dieu_kien | hang_truoc | hang_sau
  CN Hà Nội       |        283.7 |             283.7 |          2 |        1
  CN Quảng Ninh   |        278.6 |             278.6 |          3 |        2
  CN Bắc Ninh     |        294.7 |             249.9 |          1 |        3
  CN Hải Phòng    |        249.3 |             249.3 |          4 |        4
Kết luận:
- Ở BN, 2 tháng vi phạm có KPI trung bình 104,97 và incentive 22,40 triệu/tháng.
  16 tháng không vi phạm chỉ có 100,41 và 15,62. Incentive tháng vi phạm cao hơn khoảng 43%.
- Doanh thu tháng vi phạm đạt 106,4% kế hoạch, so với 100,5% ở các tháng khác.
  Phần tăng thêm đến từ việc cho vay không TSBĐ vượt hạn mức, tức là tăng trưởng đi kèm rủi ro cao hơn.
- Nếu cắt incentive của 2 tháng vi phạm về 0: quỹ BN giảm từ 294,7 xuống 249,9 triệu (giảm 44,8),
  BN tụt từ hạng 1 xuống hạng 3, chỉ hơn HP 0,6 triệu. HN lên hạng 1.
  Nghĩa là vị trí số 1 của BN hoàn toàn nhờ 2 tháng vi phạm.
- KPI hiện tại chỉ đo kết quả (dư nợ, doanh thu), không đo tuân thủ. Vì vậy nó trả thưởng cao nhất
  đúng vào lúc chi nhánh vượt hạn mức rủi ro.
- Đề xuất: thêm điều kiện tuân thủ vào công thức KPI (các phương án ở cuối file).

Ghi chú: ở đây dùng AVG của tỷ lệ tháng, khác quy ước SUM(thực tế) / SUM(kế hoạch) ở 05.
- Ở 05, các dòng có quy mô rất khác nhau (thẻ 100 triệu, vay 3.000 triệu). Lấy AVG thì dòng nhỏ có trọng số ngang dòng lớn, nên kết quả sai.
- Ở đây, đơn vị phân tích là một tháng của cùng một chi nhánh. Cần biết "tháng vi phạm khác tháng thường thế nào",
  nên mỗi tháng có trọng số như nhau. Quy mô kế hoạch của BN cũng không chênh nhiều giữa các tháng.
- kpi_score và incentive_pool_mn là số của từng tháng, không có tử số và mẫu số riêng, nên AVG là cách tự nhiên.
- Nếu cần chính xác tuyệt đối cho rev_ach, phải lấy SUM(actual)/SUM(plan) từ v_perf_clean theo nhóm tháng.
  Kết quả sẽ lệch rất ít so với AVG, vì quy mô các tháng gần bằng nhau.

Nguồn của vi phạm (v_perf_clean, BN – Cá nhân – Vay tiêu dùng):
    tháng   | bal_ach | rev_ach
    2025-10 |  100,7% |  100,5%
    2025-11 |  124,7% |  124,5%
    2025-12 |  124,9% |  126,8%
    2026-01 |  101,4% |  101,2%
- Vay tiêu dùng (không TSBĐ, lợi suất cao) vọt lên khoảng 125% đúng 2 tháng vi phạm rồi về lại khoảng 100%.
  Vi phạm hạn mức và doanh thu vượt kế hoạch đến từ cùng một sản phẩm.
- Doanh thu này chưa trừ chi phí rủi ro; nợ xấu vay tiêu dùng thường xuất hiện sau 6–12 tháng.
  Vì vậy nên giữ thưởng chờ rà soát thay vì trả ngay.

Các phương án đưa tuân thủ vào KPI:
- Cắt thưởng tháng vi phạm về 0 (cách đang mô phỏng): rõ ràng, dễ tính, nhưng quá nặng nếu chỉ vượt ít (BN vượt 1,7–1,9 điểm %).
- Giảm theo mức độ vượt: công bằng hơn, cần thống nhất hệ số với Quản lý rủi ro.
- Giữ thưởng chờ rà soát 1–3 tháng: không phạt oan, nhưng cần quy trình duyệt rõ ràng.
- Nhân điểm KPI với hệ số tuân thủ (ví dụ 1 nếu đạt, 0,8 nếu vi phạm): ảnh hưởng cả thứ hạng, cần phê duyệt cấp cao.
- Đề xuất cho BN: giữ incentive 2 tháng vi phạm chờ rà soát hồ sơ vay tiêu dùng, đưa hệ số tuân thủ vào KPI từ kỳ sau.
*/
