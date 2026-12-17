-- 00_setup.sql — Tạo 7 bảng trong schema north và nạp CSV miền Bắc
-- Chạy từ thư mục gốc repo (đường dẫn \copy tính từ đó). Thường được gọi qua run_all.sql.
-- Số dòng kỳ vọng: fact_performance 505, fact_incentive 72, fact_policy_check 72,
--                  dim_branch 4, dim_month 18, dim_product 5, dim_segment 3

-- ===== 1. Xóa bảng cũ để chạy lại được nhiều lần =====
-- Xóa fact trước, dim sau: fact có khóa ngoại trỏ vào dim.
DROP TABLE IF EXISTS north.fact_performance;
DROP TABLE IF EXISTS north.fact_incentive;
DROP TABLE IF EXISTS north.fact_policy_check;
DROP TABLE IF EXISTS north.dim_branch;
DROP TABLE IF EXISTS north.dim_month;
DROP TABLE IF EXISTS north.dim_product;
DROP TABLE IF EXISTS north.dim_segment;

-- ===== 2. Bảng dimension =====

-- dim_segment
-- Cột trong CSV: segment_id,segment_name
CREATE TABLE north.dim_segment (
    segment_id   VARCHAR(10) PRIMARY KEY,   -- CN, SME, DN
    segment_name TEXT NOT NULL
);
-- \copy đọc CSV phía máy client; thứ tự cột trong bảng phải giống CSV.
\copy north.dim_segment FROM '02_data/north_provinces/dim_segment.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

-- dim_branch
-- Cột trong CSV: branch_id,branch_name,province,economic_profile
CREATE TABLE north.dim_branch (
    branch_id        VARCHAR(10) PRIMARY KEY,
    branch_name      TEXT NOT NULL,
    province         TEXT,
    economic_profile TEXT                   -- trong CSV có dấu phẩy trong ngoặc kép, FORMAT csv tự xử lý
);
\copy north.dim_branch FROM '02_data/north_provinces/dim_branch.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

-- dim_month
-- Cột trong CSV: month,year,month_num,quarter
CREATE TABLE north.dim_month (
    month     CHAR(7) PRIMARY KEY,          -- 'YYYY-MM'
    year      INTEGER NOT NULL,
    month_num INTEGER NOT NULL,             -- 1..12
    quarter   TEXT NOT NULL                 -- 'Q1-2025'
);
\copy north.dim_month FROM '02_data/north_provinces/dim_month.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

-- dim_product
-- Cột trong CSV: product_id,product_name,product_group,net_yield_annual
-- Tiền và tỷ lệ dùng NUMERIC để tính chính xác, không dùng số thực dấu phẩy động.
CREATE TABLE north.dim_product (
    product_id       VARCHAR(10) PRIMARY KEY,
    product_name     TEXT NOT NULL,
    product_group    TEXT NOT NULL,         -- Huy động / Tín dụng / Thẻ & thanh toán
    net_yield_annual NUMERIC(8,4)           -- lợi suất ròng năm, 0.09 = 9%
);
\copy north.dim_product FROM '02_data/north_provinces/dim_product.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

-- ===== 3. Bảng fact =====

-- fact_incentive: tháng × chi nhánh
-- Cột trong CSV: month,branch_id,balance_achievement,revenue_achievement,kpi_score,incentive_pool_mn
CREATE TABLE north.fact_incentive (
    month               CHAR(7)     NOT NULL REFERENCES north.dim_month (month),
    branch_id           VARCHAR(10) NOT NULL REFERENCES north.dim_branch (branch_id),
    balance_achievement NUMERIC(8,4),       -- tỷ lệ 1.0044
    revenue_achievement NUMERIC(8,4),
    kpi_score           NUMERIC(12,2),      -- điểm 100.45
    incentive_pool_mn   NUMERIC(12,2),      -- tiền, triệu VND
    PRIMARY KEY (month, branch_id)          -- khóa ghép: mỗi chi nhánh chỉ có 1 dòng mỗi tháng
);
\copy north.fact_incentive FROM '02_data/north_provinces/fact_incentive.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

-- fact_policy_check: tháng × chi nhánh
-- Cột trong CSV: month,branch_id,unsecured_loan_ratio,unsecured_loan_limit,commission_ratio,commission_cap
CREATE TABLE north.fact_policy_check (
    month                CHAR(7)     NOT NULL REFERENCES north.dim_month (month),
    branch_id            VARCHAR(10) NOT NULL REFERENCES north.dim_branch (branch_id),
    unsecured_loan_ratio NUMERIC(8,4),      -- tỷ lệ cho vay không TSBĐ thực tế
    unsecured_loan_limit NUMERIC(8,4),      -- hạn mức 0.30
    commission_ratio     NUMERIC(8,4),      -- tỷ lệ hoa hồng thực tế
    commission_cap       NUMERIC(8,4),      -- trần 0.035
    PRIMARY KEY (month, branch_id)
);
\copy north.fact_policy_check FROM '02_data/north_provinces/fact_policy_check.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

-- fact_performance: tháng × chi nhánh × phân khúc × sản phẩm
-- Cột trong CSV: month,branch_id,segment_id,product_id,plan_balance_bn,actual_balance_bn,plan_revenue_mn,actual_revenue_mn,plan_new_customers,actual_new_customers
-- Cố ý không đặt PRIMARY KEY và cho phép NULL ở actual_revenue_mn: dữ liệu gốc có 1 dòng trùng
-- và 2 dòng thiếu doanh thu. Nạp nguyên trạng để kiểm tra chất lượng (01, 02), xử lý ở view sạch (04).
CREATE TABLE north.fact_performance (
    month                CHAR(7)     NOT NULL REFERENCES north.dim_month (month),
    branch_id            VARCHAR(10) NOT NULL REFERENCES north.dim_branch (branch_id),
    segment_id           VARCHAR(10) NOT NULL REFERENCES north.dim_segment (segment_id),
    product_id           VARCHAR(10) NOT NULL REFERENCES north.dim_product (product_id),
    plan_balance_bn      NUMERIC(12,2),     -- tỷ VND, số dư cuối tháng (chỉ tiêu THỜI ĐIỂM)
    actual_balance_bn    NUMERIC(12,2),
    plan_revenue_mn      NUMERIC(12,2),     -- triệu VND, phát sinh trong tháng (chỉ tiêu THỜI KỲ)
    actual_revenue_mn    NUMERIC(12,2),     -- cho phép NULL
    plan_new_customers   INTEGER,
    actual_new_customers INTEGER            -- INTEGER / INTEGER cho ra số nguyên: ép kiểu trước khi chia
);
\copy north.fact_performance FROM '02_data/north_provinces/fact_performance.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

-- ===== 4. Kiểm tra số dòng sau khi nạp (so với số kỳ vọng ở đầu file) =====
SELECT 
	'dim_segment' AS ten_bang,
	COUNT(*) AS so_dong
FROM north.dim_segment

UNION ALL

SELECT 
	'dim_product' AS ten_bang,
	COUNT(*) AS so_dong
FROM north.dim_product

UNION ALL

SELECT 
	'dim_month' AS ten_bang,
	COUNT(*) AS so_dong
FROM north.dim_month

UNION ALL

SELECT 
	'dim_branch' AS ten_bang,
	COUNT(*) AS so_dong
FROM north.dim_branch

UNION ALL

SELECT 
	'fact_performance' AS ten_bang,
	COUNT(*) AS so_dong
FROM north.fact_performance

UNION ALL

SELECT 
	'fact_incentive' AS ten_bang,
	COUNT(*) AS so_dong
FROM north.fact_incentive

UNION ALL

SELECT 
	'fact_policy_check' AS ten_bang,
	COUNT(*) AS so_dong
FROM north.fact_policy_check


