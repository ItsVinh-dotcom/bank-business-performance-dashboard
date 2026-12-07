-- Bài 12. Rà soát vi phạm chính sách — `12_policy_violations.sql`
-- Schema: north | PostgreSQL 17 | Spec: 08_documentation/LO_TRINH_SQL_BANK_KPI.md
-- Đề: Chi nhánh nào vi phạm hạn mức cho vay không TSBĐ (K15) hoặc trần hoa hồng (K17), vào tháng nào? Tháng đó KPI và incentive bao nhiêu? Hành động đề xuất là gì?
-- Đầu ra: `month, branch_name, unsecured_loan_ratio, unsecured_loan_limit, commission_ratio, commission_cap, vi_pham` (`'Không TSBĐ'`, `'Hoa hồng'`, `'Cả hai'`), `kpi_score, incentive_pool_mn, hanh_dong`. Chỉ các dòng vi phạm.

