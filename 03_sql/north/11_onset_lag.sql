-- Bài 11. Tháng bắt đầu lệch — `11_onset_lag.sql`
-- Schema: north | PostgreSQL 17 | Spec: 08_documentation/LO_TRINH_SQL_BANK_KPI.md
-- Đề: Với từng chi nhánh, theo BAL_ACH tháng (cộng tất cả sản phẩm như Bài 6), tháng nào lần đầu tiên rơi xuống dưới 98%? So với tháng trước giảm bao nhiêu điểm %?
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
- Mốc này khớp Bài 9: HP – SME (Vay SME, Tiền gửi có kỳ hạn) bám kế hoạch cả năm 2025 và bắt đầu hụt khoảng 9% từ đầu 2026.
- Đề xuất: theo dõi HP hằng tháng từ 2026-01, tập trung vào kênh tiếp cận khách hàng SME.

Câu hỏi bảo vệ:
1. PARTITION BY trong LAG để làm gì? Bỏ đi thì dòng đầu tiên của HN lấy giá trị của ai?
- PARTITION BY chia 72 dòng thành 4 nhóm độc lập, mỗi chi nhánh một nhóm. LAG chỉ nhìn ngược lên trong nhóm của chính nó.
  Vì vậy tháng 2025-01 của mỗi chi nhánh có bal_ach_thang_truoc = NULL (đúng, vì không có tháng trước),
  và không bao giờ lấy nhầm số của chi nhánh khác.
- Nếu xóa PARTITION BY, còn LAG(bal_ach) OVER (ORDER BY month):
  + 72 dòng thành một chuỗi duy nhất, chỉ xếp theo tháng.
  + Tháng 2025-01 có 4 dòng trùng giá trị sắp xếp (BN, HN, HP, QN). Postgres không cam kết thứ tự giữa 4 dòng này.
  + Dòng HN 2025-01 nhận BAL_ACH 2025-01 của chi nhánh đứng ngay trước nó (ví dụ BN 100,44%), hoặc NULL nếu HN đứng đầu.
    Kết quả không cố định, chạy lại có thể khác.
  + Các tháng sau cũng sai: HP 2026-01 có thể nhận số của QN 2025-12 (99,79%) thay vì HP 2025-12 (99,11%),
    chênh lệch thành khoảng -1,97 thay vì -1,28.
- Nếu đổi thành ORDER BY branch_name, month: dòng HN 2025-01 nhận số của BN 2026-06 (99,93%),
  là tháng cuối của chi nhánh đứng trước. Số đó không liên quan gì đến HN.
- Ý chính: thiếu PARTITION BY thì câu lệnh không báo lỗi, vẫn ra số trông hợp lý. Lỗi âm thầm là nguy hiểm nhất.
  Cách tự kiểm tra: dòng đầu tiên của mỗi chi nhánh phải là NULL.

2. Viết lại không dùng LAG, bằng self-join tháng t với tháng t-1. Khi nào cách self-join dễ sai?
- Câu lệnh (thay CTE with_lag, phần còn lại giữ nguyên):
    with_prev AS (
    SELECT
        cur.branch_name,
        cur.month,
        cur.bal_ach,
        prev.bal_ach AS bal_ach_thang_truoc
    FROM monthly cur
    LEFT JOIN monthly prev
      ON prev.branch_name = cur.branch_name
     AND prev.month = TO_CHAR(TO_DATE(cur.month, 'YYYY-MM') - INTERVAL '1 month', 'YYYY-MM')
    )
  Kết quả giống cách LAG: HP | 2026-01 | 97.82 | 99.11 | -1.28
- Những chỗ dễ sai:
  + Tính tháng t-1 trên chuỗi text: tự cắt chuỗi rồi trừ 1 thì 2026-01 thành '2026-00', không khớp dòng nào.
    Đúng ngay tháng của đáp án (HP 2026-01) sẽ mất giá trị tháng trước. Phải đổi sang kiểu ngày (TO_DATE + INTERVAL).
  + Dùng INNER JOIN thay LEFT JOIN: tháng 2025-01 không có tháng trước nên bị mất khỏi kết quả thay vì hiện NULL.
  + Quên điều kiện cùng chi nhánh: mỗi tháng ghép với tháng trước của cả 4 chi nhánh, số dòng nhân lên 4 lần.
  + Dữ liệu thiếu tháng: self-join trả NULL, còn LAG lấy tháng gần nhất có dữ liệu (ví dụ t-2).
    Hai cách khác nhau, phải chọn có chủ đích: "tháng liền kề theo lịch" thì self-join, "lần quan sát gần nhất" thì LAG.
  + Bảng monthly có dòng trùng (quên GROUP BY, chưa loại trùng như Bài 1): self-join nhân bản dòng.
- Ý chính: LAG gọn và không nhân dòng nhưng phụ thuộc thứ tự dòng.
  Self-join nói rõ "tháng trước là tháng nào" nhưng có nhiều chỗ để sai hơn: cách tính tháng, kiểu JOIN, điều kiện khóa.
*/
