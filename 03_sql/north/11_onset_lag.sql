-- 11_onset_lag.sql — Tháng bắt đầu lệch
-- Mục đích: Với từng chi nhánh, theo BAL_ACH tháng (cộng tất cả sản phẩm như 06), tháng nào lần đầu tiên rơi xuống dưới 98%? So với tháng trước giảm bao nhiêu điểm %?
-- Đầu ra: `branch_name, thang_dau_tien, bal_ach, bal_ach_thang_truoc, chenh_lech_diem`. Chi nhánh không có tháng nào dưới 98% thì không hiện.

WITH monthly AS(
SELECT
	month,
	branch_name,
	SUM(plan_balance_bn) AS plan_balance_bn,
	SUM(actual_balance_bn) AS actual_balance_bn,
	SUM(actual_balance_bn) / SUM(plan_balance_bn) *100 AS bal_ach
FROM north.v_perf_clean
GROUP BY month, branch_name
),
with_lag AS(
SELECT
	branch_name,
	month,
	bal_ach,
	LAG(bal_ach) OVER (PARTITION BY branch_name ORDER BY month) AS bal_ach_thang_truoc
FROM monthly
),
below AS(
SELECT
	*,
	ROW_NUMBER() OVER (PARTITION BY branch_name ORDER BY month) AS rn
FROM with_lag
WHERE bal_ach < 98
)
SELECT
	branch_name,
	month AS thang_dau_tien,
	ROUND(bal_ach, 2) AS bal_ach,
	ROUND(bal_ach_thang_truoc, 2) AS bal_ach_thang_truoc,
	ROUND(bal_ach - bal_ach_thang_truoc, 2) AS chenh_lech_diem
FROM below
WHERE rn = 1
ORDER BY branch_name;
/*
Kết quả: 1 dòng — CN Hải Phòng | 2026-01 | 97.82 | 99.11 | -1.28

Kết luận:
- HP là chi nhánh duy nhất có tháng BAL_ACH dưới 98%. Lần đầu là 2026-01: từ 99,11% (T12/2025) xuống 97,82%, giảm 1,28 điểm %.
- Mốc này khớp 09: HP – SME (Vay SME, Tiền gửi có kỳ hạn) bám kế hoạch cả năm 2025 và bắt đầu hụt khoảng 9% từ đầu 2026.
- Đề xuất: theo dõi HP hằng tháng từ 2026-01, tập trung vào kênh tiếp cận khách hàng SME.

Ghi chú kỹ thuật:
- PARTITION BY branch_name là bắt buộc. Thiếu nó, LAG lấy nhầm số của chi nhánh khác mà không báo lỗi.
  Tự kiểm tra: tháng đầu tiên (2025-01) của mỗi chi nhánh phải có bal_ach_thang_truoc = NULL.
- Có thể thay LAG bằng self-join tháng t với t-1 (tính t-1 bằng TO_DATE + INTERVAL, dùng LEFT JOIN, ghép cùng chi nhánh).
  LAG lấy lần quan sát gần nhất; self-join lấy đúng tháng liền kề theo lịch. Chọn theo ý nghĩa nghiệp vụ.
*/
