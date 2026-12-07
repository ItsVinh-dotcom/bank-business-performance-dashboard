-- Bài 14. DQ03: đối soát bảng tổng hợp với bảng chi tiết — `14_dq_reconciliation.sql`
-- Schema: north | PostgreSQL 17 | Spec: 08_documentation/LO_TRINH_SQL_BANK_KPI.md
-- Đề: fact_incentive có `balance_achievement` và `revenue_achievement` theo chi nhánh–tháng. Tự tính lại hai tỷ lệ này từ fact_performance rồi so sánh. Dòng nào lệch quá 0,0005?
-- Đầu ra: `month, branch_id, bal_tinh_lai, bal_bang_incentive, rev_tinh_lai, rev_bang_incentive, loai_lech`.

