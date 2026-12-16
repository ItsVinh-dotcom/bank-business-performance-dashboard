-- Bài 14. DQ03: đối soát bảng tổng hợp với bảng chi tiết — `14_dq_reconciliation.sql`
-- Schema: north | PostgreSQL 17 | Spec: archive/sql_walkthrough.md
-- Đề: fact_incentive có `balance_achievement` và `revenue_achievement` theo chi nhánh–tháng. Tự tính lại hai tỷ lệ này từ fact_performance rồi so sánh. Dòng nào lệch quá 0,0005?
-- Đầu ra: `month, branch_id, bal_tinh_lai, bal_bang_incentive, rev_tinh_lai, rev_bang_incentive, loai_lech`.

CREATE OR REPLACE VIEW north.v_dq_reconciliation AS
WITH 
general_table AS(
SELECT
	month,
	branch_id,
	SUM(plan_balance_bn) AS plan_balance_bn,
	SUM(actual_balance_bn) AS actual_balance_bn,
	SUM(actual_balance_bn) / SUM(plan_balance_bn) AS bal_ach,
	SUM(plan_revenue_mn) AS plan_revenue_mn,
	SUM(actual_revenue_mn) AS actual_revenue_mn,
	SUM(actual_revenue_mn) / SUM(plan_revenue_mn) AS rev_tinh_lai
FROM north.v_perf_clean	
GROUP BY month, branch_id
)
SELECT
	i.month,
	i.branch_id,
	g.bal_ach AS bal_tinh_lai,
	i.balance_achievement AS bal_bang_incentive,
	g.rev_tinh_lai,
	i.revenue_achievement AS rev_bang_incentive,
	CASE
		WHEN ABS(g.bal_ach - i.balance_achievement) > 0.0005 AND ABS(rev_tinh_lai - i.revenue_achievement) >0.0005 THEN 'Cả hai'
		WHEN ABS(g.bal_ach - i.balance_achievement) > 0.0005 THEN 'Balance'
		ELSE 'Revenue'
	END AS loai_lech
FROM general_table g 
JOIN north.fact_incentive i 
	ON g.month = i.month 
   AND g.branch_id = i.branch_id
WHERE ABS(g.bal_ach - i.balance_achievement) > 0.0005 
   OR ABS(rev_tinh_lai - i.revenue_achievement) >0.0005;

/*
=============================== KẾT LUẬN ===============================

--- Kết quả 1: dùng v_perf_clean (dữ liệu đã làm sạch) ---
Có 2 dòng lệch, đều thuộc HN, đều lệch Revenue:
  - HN 2025-03: tôi tính ra 0,8507, bảng incentive ghi 1,0190
  - HN 2025-12: tôi tính ra 0,9883, bảng incentive ghi 1,0072
Lý do: đây đúng là 2 tháng bị thiếu doanh thu thực tế (NULL) ở Bài 2.
  Kế hoạch vẫn cộng đủ, còn thực tế bị mất một dòng, nên tỷ lệ tôi tính ra bị thấp hơn.
Balance khớp 100%.

--- Kết quả 2: dùng fact_performance (dữ liệu thô) ---
Ngoài 2 dòng trên, có thêm HP 2025-07 lệch Balance (0,9969 so với 0,9961).
Lý do: bảng thô có 1 dòng bị chép 2 lần (Bài 1: HP, 2025-07, DN, TGKH).
  Dòng đó bị cộng 2 lần, nên tổng của HP tháng 7 bị sai và tỷ lệ bị lệch.
  Ví dụ đơn giản: 3 sản phẩm, kế hoạch 100/100/100, thực tế 95/95/110 → 300/300 = 1,00.
  Chép thừa dòng 110 → 410/400 = 1,025 → lệch.
  v_perf_clean đã xóa dòng chép thừa (Bài 4) nên không bị lệch.
Đã chạy lại trên bản thô (16/12/2026): đúng 3 dòng, HP 2025-07 lệch Balance 0,9969 so với 0,9961.
  Revenue của HP 2025-07 cũng lệch nhưng chỉ 0,0002 (0,98956 so với 0,9898), dưới ngưỡng 0,0005 nên không bị gắn cờ.
  2 dòng HN không đổi giữa bản thô và bản sạch: v_perf_clean chỉ xóa dòng trùng, còn dòng NULL chỉ đánh dấu (has_revenue),
  không xóa, vì xóa thì mất luôn số kế hoạch thật.

--- Kết luận chính ---
1. Bảng incentive được tính TRƯỚC khi dữ liệu doanh thu bị mất.
   Bằng chứng: bảng incentive ghi HN 2025-03 đạt 101,9%, còn dữ liệu hiện tại chỉ ra 85,1%.
   Nếu ai đó tính lại thưởng từ dữ liệu hiện tại mà không xử lý NULL,
   HN tháng 3/2025 sẽ bị tính thiếu thưởng.
2. Đối soát với bảng tổng hợp bắt được cả lỗi trùng (Bài 1) lẫn lỗi thiếu (Bài 2).
   Đây là một lớp kiểm tra thứ hai, độc lập với việc kiểm tra từng lỗi riêng lẻ.

--- Câu hỏi bảo vệ ---
1. Vì sao dùng ngưỡng 0,0005 mà không dùng dấu = ?
   Vì dùng = thì chênh lệch dù rất nhỏ cũng bị tính vào, không cần thiết. Số trong bảng incentive đã được làm tròn 4 chữ số thập phân,
   nên chỉ cần bắt những chênh lệch từ 0,0005 trở lên (tùy theo cách làm tròn số).
2. Bảng tổng hợp và bảng chi tiết lệch nhau thì tin bảng nào? Xử lý thế nào trước khi phát hành báo cáo?
   Không tin bảng nào cho tới khi tìm ra nguyên nhân lệch. Tìm nguyên nhân, sửa ở nguồn có lỗi, cuối cùng ghi lại
   và báo cáo với người phụ trách dữ liệu và người dùng báo cáo.
3. Nếu loại dòng NULL khỏi cả kế hoạch, HN 2025-03 khớp nhưng HN 2025-12 vẫn lệch nhẹ. Vì sao?
	Loại dòng NULL khỏi cả kế hoạch nghĩa là đoán dòng bị mất có tỷ lệ giống các dòng còn lại.
	HN 2025-03: dòng bị mất có tỷ lệ gần bằng mức chung → đoán đúng → khớp.
	HN 2025-12: dòng bị mất có tỷ lệ khác mức chung → đoán sai → vẫn lệch nhẹ.
	→ Loại NULL không khôi phục được số thật, chỉ là ước lượng.
*/