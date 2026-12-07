-- Bài 11. Tháng bắt đầu lệch — `11_onset_lag.sql`
-- Schema: north | PostgreSQL 17 | Spec: 08_documentation/LO_TRINH_SQL_BANK_KPI.md
-- Đề: Với từng chi nhánh, theo BAL_ACH tháng (cộng tất cả sản phẩm như Bài 6), tháng nào lần đầu tiên rơi xuống dưới 98%? So với tháng trước giảm bao nhiêu điểm %?
-- Đầu ra: `branch_name, thang_dau_tien, bal_ach, bal_ach_thang_truoc, chenh_lech_diem`. Chi nhánh không có tháng nào dưới 98% thì không hiện.

