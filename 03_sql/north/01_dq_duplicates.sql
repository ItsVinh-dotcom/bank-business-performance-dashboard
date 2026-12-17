-- 01_dq_duplicates.sql — DQ02: trùng khóa trong fact_performance
-- Khóa nghiệp vụ: (month, branch_id, segment_id, product_id)

-- 1. Khóa nào xuất hiện hơn 1 lần?
--    Kết quả: 1 khóa (2025-07, HP, DN, TGKH) xuất hiện 2 lần.
SELECT
	month,
	branch_id,
	segment_id,
	product_id,
	COUNT(*) AS solan
FROM north.fact_performance
GROUP BY
	month,
	branch_id,
	segment_id,
	product_id
HAVING COUNT(*) > 1
ORDER BY solan DESC;

-- 2. Trùng toàn bộ giá trị (chép thừa) hay chỉ trùng khóa (hai bản ghi khác nhau)?
SELECT
	month, branch_id, segment_id, product_id, plan_balance_bn, actual_balance_bn, plan_revenue_mn, actual_revenue_mn, plan_new_customers, actual_new_customers,
	COUNT(*) AS solan
FROM north.fact_performance
GROUP BY
	month, branch_id, segment_id, product_id, plan_balance_bn, actual_balance_bn, plan_revenue_mn, actual_revenue_mn, plan_new_customers, actual_new_customers
HAVING COUNT(*) > 1
ORDER BY solan DESC;
-- Kết quả: trùng toàn bộ giá trị, tức là dòng chép thừa (dư nợ thực tế 232,95 tỷ).
-- Kết luận:
-- - Số dư thực tế HP tháng 7/2025 bị thổi lên khoảng 12%, nhưng tỷ lệ hoàn thành chỉ lệch 0,08 điểm %.
-- - Lý do: dòng trùng bị cộng hai lần ở cả kế hoạch lẫn thực tế, nên khi chia thì gần như triệt tiêu nhau.
--   Tỷ lệ chỉ lệch khi tỷ lệ của chính dòng trùng khác mức chung; nếu giống mức chung thì tỷ lệ không đổi, nhưng số tuyệt đối vẫn sai.
-- - Nhìn tỷ lệ thấy ổn, nhưng con số tuyệt đối gửi lên lãnh đạo bị sai hơn 230 tỷ
--   → cần kiểm tra trùng khóa trước khi phát hành báo cáo, không chỉ nhìn tỷ lệ.