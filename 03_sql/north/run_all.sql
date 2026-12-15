-- run_all.sql — Dựng lại toàn bộ schema north: bảng, dữ liệu CSV, các view cho dashboard.
--
-- Cách chạy (đứng ở thư mục gốc repo, vì các đường dẫn \i và \copy tính từ đó):
--   psql -U postgres -d bank_kpi -f 03_sql/north/run_all.sql
-- Trong PSQL Tool của pgAdmin:
--   \cd 'D:/03_career/Project/bank-business-performance-dashboard'
--   \i 03_sql/north/run_all.sql
--
-- Không chạy: 01–03 (kiểm tra chất lượng dữ liệu) và 09–11 (phân tích phụ, không đưa lên dashboard).

\set ON_ERROR_STOP on

-- Các file .sql lưu bằng UTF-8 (có tiếng Việt). psql trên Windows mặc định đọc file theo WIN1252,
-- nên báo lỗi "byte sequence ... has no equivalent in UTF8" và làm hỏng chữ 'Đạt', 'Cảnh báo' trong view.
\encoding UTF8

-- Xóa sạch schema rồi tạo lại.
-- CASCADE xóa luôn các view: nếu còn view đọc từ fact_performance thì DROP TABLE trong 00_setup sẽ báo lỗi.
-- Database mới chưa có schema north thì lệnh CREATE SCHEMA tạo nó.
DROP SCHEMA IF EXISTS north CASCADE;
CREATE SCHEMA north;

-- 1. Bảng và dữ liệu
\i 03_sql/north/00_setup.sql

-- 2. View làm sạch: mọi view phía sau đọc từ đây, nên phải chạy trước
\i 03_sql/north/04_dq_clean_view.sql

-- 3. View cho dashboard
\i 03_sql/north/05_monthly_revenue.sql
\i 03_sql/north/06_branch_month_heatmap.sql
\i 03_sql/north/07_quarterly.sql
\i 03_sql/north/08_variance_ranking.sql
\i 03_sql/north/12_policy_violations.sql
\i 03_sql/north/13_kpi_vs_violation.sql
\i 03_sql/north/14_dq_reconciliation.sql
\i 03_sql/north/15_kpi_ranking.sql

-- 4. Kiểm tra: danh sách view đã tạo (phải có 11 view)
SELECT table_name
FROM information_schema.views
WHERE table_schema = 'north'
ORDER BY table_name;
