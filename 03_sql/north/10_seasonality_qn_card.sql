-- 10_seasonality_qn_card.sql — Mùa vụ: thẻ tín dụng Quảng Ninh
-- Mục đích: Thẻ tín dụng ở Quảng Ninh vượt kế hoạch vào tháng nào? Đó là xu hướng hay mùa vụ?
-- Đầu ra: `month, plan_balance_bn, actual_balance_bn, bal_ach, la_thang_vuot_110` (1/0). 18 dòng.

SELECT
	month,
	SUM(plan_balance_bn) AS plan_balance_bn,
	SUM(actual_balance_bn) AS actual_balance_bn,
	round(SUM(actual_balance_bn) / SUM(plan_balance_bn) * 100,2) AS bal_ach,
	CASE
		WHEN SUM(actual_balance_bn) / SUM(plan_balance_bn) * 100 > 110 THEN 1
		ELSE 0 END 
	AS la_thang_vuot_110
FROM north.v_perf_clean
WHERE product_name = 'Thẻ tín dụng'
  AND branch_id = 'QN'
GROUP BY month
ORDER BY month;
/*
Kết luận:
- Hè 2025 (tháng 6-8) bal_ach 117-120%: số dư thực tăng vọt từ 97 tỷ (T5) lên 125-130 tỷ, rồi rơi về ~101 tỷ ở T9.
  Tăng rồi giảm lại -> giống chi tiêu theo mùa du lịch rồi trả nợ, không phải tăng trưởng bền. Cần thêm dữ liệu để khẳng định.
- Nửa đầu 2026 bal_ach 97,8-99,6% nhưng KHÔNG phải chi nhánh làm kém:
  số dư thực T3-T5/2026 tăng 10-13% so với cùng kỳ 2025, còn kế hoạch tăng ~15,4% đều mọi tháng.
  -> Tỷ lệ đạt thấp vì kế hoạch tăng nhanh hơn thực tế.
- Đề xuất: đặt kế hoạch theo mùa vụ (hè cao, ngoài hè thấp) thay vì cộng một tỷ lệ cố định cho mọi tháng. 
  Kế hoạch đang tăng nhanh hơn so với thực tế. Số thực tế của 2026 cùng kỳ vẫn đang cao hơn so với 2025. 
Ghi chú:
- Không nên đặt kế hoạch 2026 theo mức hè 2025: nếu hè 2025 là do một chiến dịch thì kế hoạch sẽ quá cao,
  chi nhánh không đạt và bị đánh giá sai.
- Muốn khẳng định là mùa vụ cần dữ liệu ít nhất 3 mùa hè, và so với thẻ tín dụng ở các chi nhánh khác cùng thời điểm.
*/