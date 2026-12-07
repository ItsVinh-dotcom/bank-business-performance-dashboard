-- Bài 6. Bản đồ nhiệt chi nhánh × tháng — `06_branch_month_heatmap.sql`
-- Schema: north | PostgreSQL 17 | Spec: 08_documentation/LO_TRINH_SQL_BANK_KPI.md
-- Đề: Tỷ lệ hoàn thành dư nợ (BAL_ACH) của từng chi nhánh theo từng tháng, kèm trạng thái màu.
-- Đầu ra: `month, branch_name, plan_balance_bn, actual_balance_bn, bal_ach, trang_thai` (`'Đạt'`, `'Cảnh báo'`, `'Đỏ'`). 72 dòng.
-- 6b. Tách theo nhóm sản phẩm: thêm `product_group` vào grain.

