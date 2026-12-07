-- Bài 15. Bảng xếp hạng KPI chi nhánh (K13) — `15_kpi_ranking.sql`
-- Schema: north | PostgreSQL 17 | Spec: 08_documentation/LO_TRINH_SQL_BANK_KPI.md
-- Đề: Mỗi chi nhánh: có bao nhiêu tháng đạt KPI ≥ 100, tỷ lệ đạt, KPI trung bình, tổng quỹ incentive. Xếp hạng theo tỷ lệ đạt; nếu bằng nhau thì xét KPI trung bình.
-- Đầu ra: `hang, branch_name, so_thang_dat, ty_le_dat, kpi_tb, tong_incentive_mn`.

