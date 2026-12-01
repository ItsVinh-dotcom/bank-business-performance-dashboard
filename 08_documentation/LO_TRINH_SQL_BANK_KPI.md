# Lộ trình thực hành SQL trên project Bank KPI (kịch bản miền Bắc)

Ngày lập: 27/11/2026. Project: `bank-business-performance-dashboard`.
Mục tiêu: bạn tự viết lại toàn bộ SQL của project, ra đúng số, rồi dùng chính các số đó làm dashboard và README. Khi xong, bạn bảo vệ được từng câu SQL khi người phỏng vấn hỏi vặn.

---

## 0. Vì sao làm theo cách này

Lần audit 23/11 tôi thấy repo có 3 lỗi lớn:
1. SQL cũ viết cho kịch bản tổng quát (6 chi nhánh, có cột `region`), còn dashboard Power BI dùng kịch bản miền Bắc. SQL và dashboard không nói cùng một câu chuyện.
2. Kết luận trong README và `variance_analysis.md` (Huế SME, Cần Thơ vi phạm) là của kịch bản tổng quát, nhưng ảnh dashboard là miền Bắc.
3. Power BI đọc CSV theo đường dẫn cứng, sai thư mục.

Quyết định: **chỉ dùng dữ liệu miền Bắc** (`02_data/north_provinces/`). Bỏ kịch bản tổng quát khỏi README. Bạn không cần hai câu chuyện; bạn cần một câu chuyện bảo vệ được.

Nguyên tắc:
- Bạn tự gõ từng câu SQL. Tôi chỉ đưa đề, đáp số để đối chiếu và gợi ý khái niệm. Bạn viết xong thì gửi tôi review.
- Không xem file SQL cũ trong `03_sql/queries/` khi đang làm bài. Viết xong mới được mở ra so sánh.
- Ra sai số thì tự tìm nguyên nhân trước 20 phút rồi mới hỏi. Việc tìm ra vì sao sai chính là kỹ năng đi phỏng vấn.
- Mỗi bài xong thì trả lời được phần "Câu hỏi bảo vệ" thành tiếng, không nhìn tài liệu. Chưa trả lời được thì chưa sang bài sau.

---

## 1. Kết quả cuối cùng (định nghĩa "xong")

| # | Sản phẩm | Nằm ở đâu |
|---|---|---|
| 1 | 14 file SQL do bạn viết, chạy được trên PostgreSQL, mỗi file có comment: câu hỏi nghiệp vụ, đầu ra, kết luận 1–2 dòng | `03_sql/north/` |
| 2 | Một file chạy tất cả, xuất kết quả ra CSV | `03_sql/north/run_all.sql` → `04_analysis/north_outputs/*.csv` |
| 3 | Power BI đọc các CSV kết quả đó qua tham số đường dẫn (không hardcode) | `05_dashboard/powerbi/` |
| 4 | `variance_analysis.md` viết lại bằng số miền Bắc do chính bạn tính | `04_analysis/variance_drivers/` |
| 5 | README 5 mục: bài toán, dữ liệu, cách chạy, 2–3 ảnh, kết luận chính | `README.md` |
| 6 | Pin repo trên GitHub | GitHub |

Sau bước 6 thì dừng, chuyển sang project 2 (AP-TRIS). Không quay lại chỉnh màu, font.

---

## 2. Lịch làm (khoảng 2 tuần, mỗi buổi 1,5–2 giờ)

| Buổi | Việc | Bài |
|---|---|---|
| 1 | Tạo database, bảng, nạp CSV, kiểm tra dữ liệu | 0, 1, 2, 3 |
| 2 | Tạo view sạch, xu hướng doanh thu theo tháng | 4, 5 |
| 3 | Bản đồ nhiệt chi nhánh × tháng, tách nhóm sản phẩm | 6 |
| 4 | Theo quý (bẫy số dư cuối kỳ) | 7 |
| 5 | Tìm điểm lệch lớn nhất, phân tích nguyên nhân | 8, 9 |
| 6 | Mùa vụ, phát hiện thời điểm bắt đầu lệch | 10, 11 |
| 7 | Vi phạm chính sách và KPI | 12, 13 |
| 8 | Đối soát bảng tổng hợp với bảng chi tiết, xếp hạng | 14, 15 |
| 9 | View cho dashboard, `run_all.sql`, nối Power BI với Postgres | Giai đoạn 2 |
| 10 | Viết lại `variance_analysis.md` và README, chụp ảnh, push, pin | Giai đoạn 3 |

Nghỉ quá 3 ngày liền thì buổi tiếp theo làm lại bài gần nhất từ đầu, không mở code cũ.

---

## 3. Chuẩn bị (buổi 1, 20 phút)

**Nền tảng: PostgreSQL 17** (máy đã cài sẵn, service `postgresql-x64-17` đang chạy).

1. Tạo database `bank_kpi`, trong đó tạo schema `north`. Dùng pgAdmin hoặc psql đều được.
2. psql nằm ở `C:\Program Files\PostgreSQL\17\bin\psql.exe` và chưa có trong PATH. Hãy thêm vào PATH để gõ được `psql -U postgres -d bank_kpi -f 03_sql/north/00_setup.sql`.
3. Viết và chạy SQL bằng pgAdmin (Query Tool) hoặc VS Code (cài extension PostgreSQL). Mọi câu SQL phải lưu thành file `.sql` trong repo. Không gõ xong rồi bỏ đi.
4. Không đưa mật khẩu vào repo.

Tạo thư mục `03_sql/north/`.

Vài điểm khác LeetCode (MySQL) mà bạn sẽ gặp trên Postgres:
- **Chia số nguyên ra số nguyên:** `1975 / 2088` = `0`. Cột khách hàng mới là INTEGER, nên tính `new_ach` (Bài 9) phải ép kiểu. Bạn tự tìm cú pháp.
- **`ROUND(x, 2)` chỉ chạy với kiểu NUMERIC.** Nếu cột là `double precision` thì sẽ báo lỗi `function round(double precision, integer) does not exist`. Vì vậy cột tiền và tỷ lệ nên khai báo NUMERIC ngay từ đầu.
- Chuỗi dùng nháy đơn `'HP'`. Nháy kép `"HP"` là tên cột.
- Postgres không cho SELECT cột không nằm trong GROUP BY (MySQL đôi khi cho phép). Đây là điều tốt.


---

## 4. Bộ bài tập

Ký hiệu: **Đề** = câu hỏi của người dùng báo cáo. **Đầu ra** = cột, mỗi dòng là gì (grain), thứ tự sắp xếp. **Đáp số** = số để bạn tự đối chiếu. **Gợi ý** = khái niệm cần dùng, không phải code.

Quy ước chung (từ `kpi_dictionary.md`): tỷ lệ hoàn thành = `SUM(thực tế) / SUM(kế hoạch)`. Không lấy trung bình các tỷ lệ. Ngưỡng màu: ≥ 100% đạt, 95% đến dưới 100% cảnh báo, dưới 95% đỏ.

---

### Bài 0. Tạo bảng và nạp CSV — `00_setup.sql`

**Đề:** Trong schema `north`, tạo 7 bảng cùng tên file (`fact_performance`, `fact_incentive`, `fact_policy_check`, `dim_branch`, `dim_month`, `dim_product`, `dim_segment`), rồi nạp dữ liệu từ CSV. Chạy lại file nhiều lần vẫn phải ra cùng kết quả: xóa bảng cũ rồi tạo lại.

**Kiểu dữ liệu (bạn tự viết CREATE TABLE theo bảng này):**

| Loại cột | Kiểu |
|---|---|
| `month` | `CHAR(7)` hoặc `TEXT` (dạng `'2025-01'`) |
| Mã (`branch_id`, `segment_id`, `product_id`) | `VARCHAR(10)` |
| Tên, mô tả, quý | `TEXT` |
| `*_balance_bn`, `*_revenue_mn`, `incentive_pool_mn`, `kpi_score` | `NUMERIC(12,2)` |
| Tỷ lệ (`*_ratio`, `*_limit`, `*_cap`, `*_achievement`, `net_yield_annual`) | `NUMERIC(8,4)` |
| `*_new_customers`, `year`, `month_num` | `INTEGER` |

Khóa chính: các bảng dim có PRIMARY KEY. Các cột khóa trong 3 bảng fact có FOREIGN KEY (REFERENCES) trỏ về bảng dim tương ứng. Có khóa ngoại thì ERD của pgAdmin mới vẽ được đường nối giữa các bảng. Vì vậy phải tạo bảng dim trước rồi mới đến bảng fact. **fact_performance chưa đặt PRIMARY KEY**. Sau khi nạp xong, thử thêm khóa chính trên `(month, branch_id, segment_id, product_id)`. Lệnh sẽ báo lỗi. Đọc thông báo lỗi đó: đây là bằng chứng đầu tiên cho Bài 1.

**Nạp dữ liệu:** dùng `\copy` trong psql (tham số `FORMAT csv`, `HEADER true`, `ENCODING 'UTF8'`), đường dẫn tương đối tính từ thư mục repo. Đừng dùng nút Import của pgAdmin, vì làm bằng tay thì người khác không chạy lại được. File CSV có BOM ở đầu, nhưng BOM nằm ở dòng tiêu đề và `HEADER true` bỏ qua dòng này nên không ảnh hưởng.

**Đáp số (số dòng):** fact_performance 505 · fact_incentive 72 · fact_policy_check 72 · dim_branch 4 · dim_month 18 · dim_product 5 · dim_segment 3.

**Câu hỏi bảo vệ:**
- `COPY` khác `\copy` thế nào? File nằm trên máy ai thì dùng lệnh nào?
- Vì sao chọn NUMERIC cho tiền mà không chọn FLOAT?
- `actual_revenue_mn` có NOT NULL không? Nếu đặt NOT NULL thì lúc nạp chuyện gì xảy ra?
- 72 dòng trong fact_incentive đến từ đâu? (4 chi nhánh × 18 tháng.)
- Nếu dữ liệu đúng thì fact_performance phải có bao nhiêu dòng? Lấy số tổ hợp phân khúc–sản phẩm hợp lệ nhân với số chi nhánh và số tháng. Thực tế có 505 dòng thì thừa mấy dòng?

---

### Bài 1. DQ02: trùng khóa — `01_dq_duplicates.sql`

**Đề:** Có dòng nào bị trùng khóa `(month, branch_id, segment_id, product_id)` không?

**Đầu ra:** các cột khóa và `so_lan`. Chỉ lấy khóa xuất hiện từ 2 lần trở lên.

**Đáp số:** có 1 khóa: `2025-07, HP, DN, TGKH`, xuất hiện 2 lần. Hai dòng giống hệt nhau ở mọi cột.

**Gợi ý:** GROUP BY và HAVING. Muốn kiểm tra hai dòng có giống hệt nhau không, so `COUNT(*)` với `COUNT(DISTINCT ...)` trên toàn bộ cột, hoặc GROUP BY đủ cả 10 cột.

**Câu hỏi bảo vệ:**
- Ở bài này dùng `SELECT DISTINCT *` để khử trùng là an toàn. Vì sao? Nếu hai dòng trùng khóa nhưng `actual_balance_bn` khác nhau thì bạn xử lý thế nào, và bạn hỏi ai?
- Không khử trùng thì số dư HP tháng 7/2025 sai theo hướng nào?

---

### Bài 2. DQ01: thiếu doanh thu thực tế — `02_dq_nulls.sql`

**Đề:** Dòng nào thiếu `actual_revenue_mn`?

**Đầu ra:** các cột khóa và `plan_revenue_mn`.

**Đáp số:** 2 dòng: `2025-03, HN, CN, VTD` (kế hoạch 3.072,4) và `2025-12, HN, SME, TGKH` (kế hoạch 380,1).

**Gợi ý:** `IS NULL`. Viết thêm một câu khác đếm `COUNT(*)` và `COUNT(actual_revenue_mn)` trên cùng một dòng kết quả.

**Câu hỏi bảo vệ:**
- `COUNT(*)` khác `COUNT(cột)` thế nào? `SUM` xử lý NULL ra sao?
- `WHERE actual_revenue_mn = NULL` trả về gì, vì sao?

---

### Bài 3. DQ04: khóa tham chiếu — `03_dq_orphans.sql`

**Đề:** Có `branch_id`, `segment_id`, `product_id`, `month` nào trong fact_performance không tồn tại trong bảng dim tương ứng không?

**Đầu ra:** một bảng gồm `loai_khoa` và `so_dong_loi`, đủ 4 dòng kể cả khi bằng 0.

**Đáp số:** cả 4 loại đều bằng 0.

**Gợi ý:** LEFT JOIN rồi lọc `dim.key IS NULL`. Ghép 4 câu bằng UNION ALL.

**Câu hỏi bảo vệ:**
- Kết quả bằng 0 thì vì sao vẫn phải chạy và đưa lên báo cáo?
- Nếu có khóa lạ mà bạn dùng INNER JOIN với dim thì số tổng bị ảnh hưởng thế nào? Bạn có nhận ra không?

---

### Bài 4. View dữ liệu sạch — `04_clean_view.sql`

**Đề:** Tạo view `v_perf_clean`: đã khử trùng, gắn tên chi nhánh, phân khúc, sản phẩm, nhóm sản phẩm, quý. Thêm cột cờ `has_revenue` (1/0). Mọi bài sau đều dùng view này.

**Đáp số:**
- 504 dòng.
- Tính trên các dòng có doanh thu thực tế: tổng kế hoạch doanh thu 765.984,1 · tổng thực tế 768.191,0 · REV_ACH toàn kỳ **100,29%**.

**Gợi ý:** Tạo bằng `CREATE OR REPLACE VIEW north.v_perf_clean`. Dùng CTE hoặc subquery khử trùng, sau đó JOIN dim. Khi tính REV_ACH, dòng thiếu thực tế phải bị loại **khỏi cả tử số lẫn mẫu số**. Có hai cách: lọc bằng WHERE, hoặc `SUM(CASE WHEN ... THEN plan_revenue_mn END)`. Biết làm cả hai.

**Câu hỏi bảo vệ:**
- Nếu chỉ để NULL tự bị bỏ qua trong `SUM(actual)` mà vẫn cộng đủ `SUM(plan)` thì tỷ lệ lệch theo hướng nào?
- Vì sao làm view thay vì sửa file CSV?

---

### Bài 5. Xu hướng doanh thu theo tháng — `05_monthly_revenue.sql`

**Đề:** Toàn miền Bắc, mỗi tháng doanh thu đạt bao nhiêu % kế hoạch?

**Đầu ra:** `month, plan_revenue_mn, actual_revenue_mn, var_revenue_mn, rev_ach`. 18 dòng, sắp theo tháng.

**Đáp số:**
- 2025-03: **101,25%**. Nếu không xử lý NULL đúng cách ở Bài 4, bạn sẽ ra 93,33%.
- Tháng cao nhất là 2025-11 (101,76%). Tháng thấp nhất là 2026-05 (99,14%).
- Từ 2026-02 trở đi, cả 5 tháng đều dưới 100%.

**Gợi ý:** GROUP BY tháng. Làm tròn ở bước SELECT cuối, không làm tròn trước khi chia.

**Câu hỏi bảo vệ:**
- Lấy `AVG(actual/plan)` của từng dòng sẽ sai thế nào? Ví dụ: dòng thẻ 100 triệu đạt 150% và dòng vay 3.000 triệu đạt 95% thì toàn bộ đạt bao nhiêu %?
- Nhìn tổng thì tháng nào cũng quanh 99–102%. Vậy có vấn đề gì không? (Câu trả lời nằm ở Bài 6 và Bài 8.)

---

### Bài 6. Bản đồ nhiệt chi nhánh × tháng — `06_branch_month_heatmap.sql`

**Đề:** Tỷ lệ hoàn thành dư nợ (BAL_ACH) của từng chi nhánh theo từng tháng, kèm trạng thái màu.

**Đầu ra:** `month, branch_name, plan_balance_bn, actual_balance_bn, bal_ach, trang_thai` (`'Đạt'`, `'Cảnh báo'`, `'Đỏ'`). 72 dòng.

**Đáp số (cộng tất cả sản phẩm):**
- 43 ô Đạt, 29 ô Cảnh báo, 0 ô Đỏ.
- HP dưới 98% liên tục từ 2026-01 đến 2026-06 (97,8% · 98,0% · 97,4% · 98,2% · 97,2% · 97,5%).
- Ô cao nhất: BN 2025-12, 104,5%.

**6b. Tách theo nhóm sản phẩm:** thêm `product_group` vào grain.
- Chỉ Tín dụng: 44 Đạt, 28 Cảnh báo.
- Chỉ Huy động: 35 Đạt, 37 Cảnh báo.

**Gợi ý:** CASE WHEN có thứ tự điều kiện. Chú ý mốc 95% và 100% thuộc nhóm nào.

**Câu hỏi bảo vệ:**
- Cộng số dư tiền gửi (huy động) với dư nợ cho vay thành một con số "dư nợ" có hợp lý không? Ngân hàng có báo cáo như vậy không? (Không. Huy động là nguồn vốn, cho vay là tài sản. Đây là câu người phỏng vấn ngân hàng chắc chắn hỏi. Dashboard nên tách hai chỉ tiêu này.)
- Thứ tự WHEN trong CASE có quan trọng không? Thử đảo thứ tự rồi xem kết quả.

---

### Bài 7. Báo cáo theo quý — `07_quarterly.sql` (bẫy quan trọng nhất)

**Đề:** Theo quý và chi nhánh: doanh thu đạt bao nhiêu % kế hoạch, dư nợ cuối quý bao nhiêu và đạt bao nhiêu % kế hoạch.

**Đầu ra:** `quarter, branch_name, rev_ach, actual_balance_end_bn, bal_ach_end`. 24 dòng.

**Đáp số (chọn vài ô):**

| Quý | Chi nhánh | rev_ach | Dư nợ cuối quý (tỷ) | bal_ach cuối quý |
|---|---|---|---|---|
| Q1-2025 | HN | 100,53% | 4.141,89 | 101,11% |
| Q4-2025 | BN | 104,71% | 1.578,04 | 104,49% |
| Q1-2026 | HP | 97,61% | 2.071,83 | 97,40% |
| Q2-2026 | HP | 97,92% | 2.149,60 | 97,50% |

Nếu bạn ra dư nợ HN Q1-2025 là **12.320,89** thì bạn đã cộng số dư của 3 tháng. Sai.

**Gợi ý:** Doanh thu là số phát sinh nên được cộng qua các tháng. Số dư là số tại một thời điểm, nên lấy tháng cuối quý. Dùng `dim_month.month_num` hoặc `MAX(month)` theo quý để xác định tháng cuối quý.

**Câu hỏi bảo vệ:**
- Khác nhau giữa chỉ tiêu thời điểm (stock) và chỉ tiêu thời kỳ (flow)? Kể 2 ví dụ mỗi loại trong ngân hàng.
- Ngoài số dư cuối kỳ còn cách nào khác để báo cáo dư nợ theo quý? (Số dư bình quân.) Khi nào dùng cách nào?
- Trong Power BI, nếu kéo `actual_balance_bn` vào visual theo quý thì mặc định nó tính gì? Sửa thế nào?

---

### Bài 8. Cặp chi nhánh–phân khúc lệch nhiều nhất — `08_variance_ranking.sql`

**Đề:** Trong toàn kỳ 18 tháng, cặp chi nhánh × phân khúc nào hụt doanh thu so với kế hoạch nhiều nhất?

**Đầu ra:** `branch_name, segment_name, plan_revenue_mn, actual_revenue_mn, var_revenue_mn, rev_ach, hang`. 12 dòng, sắp theo var tăng dần.

**Đáp số:**
- Hạng 1: **HP – SME: −1.474,3 triệu, 96,85%**.
- Hạng 2: HN – CN: −265,9 triệu (99,76%).
- Cao nhất (vượt nhiều nhất): BN – CN: +1.255,9 triệu (102,61%).

**Gợi ý:** GROUP BY 2 chiều. Dùng `RANK()` hoặc `ROW_NUMBER()` (bạn đã gặp trong LeetCode).

**Câu hỏi bảo vệ:**
- Vì sao xếp hạng theo số tuyệt đối (triệu VND) thay vì theo %? Khi nào nên dùng %?
- RANK, DENSE_RANK và ROW_NUMBER khác nhau khi có hai dòng bằng giá trị thế nào?

---

### Bài 9. Nguyên nhân của HP – SME — `09_driver_hp_sme.sql`

**Đề:** HP – SME hụt từ khi nào và do đâu: số khách hàng mới, quy mô dư nợ hay lợi suất?

**Đầu ra:** `product_name, giai_doan` (`'2025'`, `'2026H1'`), `bal_ach, rev_ach, new_ach`. 4 dòng.

**Đáp số:**

| Sản phẩm | Giai đoạn | bal_ach | rev_ach | new_ach |
|---|---|---|---|---|
| Vay SME | 2025 | 100,38% | 100,27% | 99,26% |
| Vay SME | 2026H1 | 91,24% | 90,64% | 89,78% |
| Tiền gửi có kỳ hạn | 2025 | 100,16% | 100,12% | 99,94% |
| Tiền gửi có kỳ hạn | 2026H1 | 91,44% | 91,36% | 90,99% |

Kết luận bạn phải tự nói được: 2025 bám kế hoạch. Từ 2026 cả hai sản phẩm cùng hụt khoảng 9%. Ba tỷ lệ gần bằng nhau nên nguyên nhân là khối lượng (ít khách hàng mới), không phải giá hay cơ cấu sản phẩm. Hành động: xem lại kênh tiếp cận khách SME ở Hải Phòng, không phải giảm lãi suất.

**Gợi ý:** `CASE WHEN month >= '2026-01' THEN ... END` để tạo cột giai đoạn, rồi GROUP BY theo cột đó.

**Câu hỏi bảo vệ:**
- Nếu `rev_ach` thấp hơn hẳn `bal_ach` (ví dụ 85% so với 98%) thì nguyên nhân nghiêng về đâu?
- So sánh chuỗi `month >= '2026-01'` khi month là kiểu text thì có an toàn không? Khi nào sẽ sai?

---

### Bài 10. Mùa vụ: thẻ tín dụng Quảng Ninh — `10_seasonality_qn_card.sql`

**Đề:** Thẻ tín dụng ở Quảng Ninh vượt kế hoạch vào tháng nào? Đó là xu hướng hay mùa vụ?

**Đầu ra:** `month, plan_balance_bn, actual_balance_bn, bal_ach, la_thang_vuot_110` (1/0). 18 dòng.

**Đáp số:** các tháng 2025-06, 2025-07, 2025-08 có bal_ach lần lượt 117,3% · 119,7% · 117,3%. Từ tháng 9 trở lại khoảng 100%. Nửa đầu 2026 lại dưới kế hoạch (97,8–99,6%).

**Câu hỏi bảo vệ:**
- Nếu đặt kế hoạch hè 2026 theo mức hè 2025 thì có rủi ro gì?
- Muốn khẳng định đây là mùa vụ thì cần thêm dữ liệu gì? (Ít nhất 2 mùa hè.)

---

### Bài 11. Tháng bắt đầu lệch — `11_onset_lag.sql`

**Đề:** Với từng chi nhánh, theo BAL_ACH tháng (cộng tất cả sản phẩm như Bài 6), tháng nào lần đầu tiên rơi xuống dưới 98%? So với tháng trước giảm bao nhiêu điểm %?

**Đầu ra:** `branch_name, thang_dau_tien, bal_ach, bal_ach_thang_truoc, chenh_lech_diem`. Chi nhánh không có tháng nào dưới 98% thì không hiện.

**Đáp số:** chỉ HP: tháng **2026-01**, 97,8%. Tháng trước là 99,1%, giảm khoảng 1,3 điểm %.

**Gợi ý:** CTE từ Bài 6, sau đó dùng `LAG()` theo từng chi nhánh, rồi chọn tháng nhỏ nhất thỏa điều kiện (dùng `MIN` hoặc `ROW_NUMBER`).

**Câu hỏi bảo vệ:**
- `PARTITION BY` trong LAG để làm gì? Bỏ đi thì dòng đầu tiên của HN lấy giá trị của ai?
- Viết lại không dùng LAG, bằng self-join tháng t với tháng t−1. Khi nào cách self-join dễ sai?

---

### Bài 12. Rà soát vi phạm chính sách — `12_policy_violations.sql`

**Đề:** Chi nhánh nào vi phạm hạn mức cho vay không TSBĐ (K15) hoặc trần hoa hồng (K17), vào tháng nào? Tháng đó KPI và incentive bao nhiêu? Hành động đề xuất là gì?

**Đầu ra:** `month, branch_name, unsecured_loan_ratio, unsecured_loan_limit, commission_ratio, commission_cap, vi_pham` (`'Không TSBĐ'`, `'Hoa hồng'`, `'Cả hai'`), `kpi_score, incentive_pool_mn, hanh_dong`. Chỉ các dòng vi phạm.

**Đáp số:**
- 2 dòng, đều là **BN**: 2025-11 (31,93% so với hạn mức 30%; KPI 104,43; incentive 21,6) và 2025-12 (31,70%; KPI 105,50; incentive 23,2).
- Không có vi phạm hoa hồng. Tỷ lệ hoa hồng cao nhất là 3,22%, dưới trần 3,5%.

**Gợi ý:** JOIN fact_policy_check với fact_incentive theo `(month, branch_id)`. CASE WHEN gán nhãn vi phạm. Cột `hanh_dong` là chữ do bạn tự đặt, ví dụ "Giữ incentive chờ rà soát hồ sơ vay tiêu dùng".

**Câu hỏi bảo vệ:**
- Bảng này giống bảng rà soát trigger BCP bạn làm ở FPT IS ở điểm nào? (Đây là câu nối kinh nghiệm thật với project, chuẩn bị sẵn 2 câu trả lời.)
- Vì sao dùng `>` mà không dùng `>=`? Ai quyết định điều này?

---

### Bài 13. KPI có thưởng cho vi phạm không? — `13_kpi_vs_violation.sql`

**Đề:** Ở chi nhánh BN, so sánh các tháng vi phạm với các tháng không vi phạm. Sau đó mô phỏng: nếu tháng vi phạm bị cắt incentive về 0 thì tổng quỹ và thứ hạng thay đổi thế nào?

**Đầu ra 13a:** `co_vi_pham, so_thang, kpi_tb, incentive_tb, rev_ach_tb`. 2 dòng.
**Đầu ra 13b:** `branch_name, quy_hien_tai, quy_sau_dieu_kien, hang_truoc, hang_sau`. 4 dòng.

**Đáp số:**
- 13a: tháng vi phạm có KPI trung bình 104,97, incentive 22,40, rev_ach 106,4%. Tháng không vi phạm: 100,41 · 15,62 · 100,5%.
- 13b: quỹ BN 294,7 → **249,9**. Thứ hạng BN từ 1 xuống **3** (HN 283,7 · QN 278,6 · BN 249,9 · HP 249,3).

Kết luận bạn phải tự nói: KPI hiện tại trả thưởng cao nhất đúng vào hai tháng chi nhánh vượt hạn mức rủi ro. Đề xuất: thêm điều kiện tuân thủ vào công thức KPI.

**Gợi ý:** 13a: CASE WHEN tạo cờ rồi GROUP BY cờ. Ở đây dùng AVG của tỷ lệ tháng là chấp nhận được vì mỗi tháng có trọng số như nhau. Hãy nói được vì sao trường hợp này khác Bài 5. 13b: `SUM(CASE WHEN vi_pham THEN 0 ELSE incentive_pool_mn END)`, rồi RANK hai lần.

**Câu hỏi bảo vệ:**
- Ngoài cắt về 0, còn cách thiết kế điều kiện tuân thủ nào mềm hơn? (Giảm 50%, hoặc giữ lại chờ rà soát.) Ưu và nhược điểm của từng cách?
- Vì sao rev_ach tháng vi phạm cao hơn? Liên hệ: vay tiêu dùng là sản phẩm không TSBĐ.

---

### Bài 14. DQ03: đối soát bảng tổng hợp với bảng chi tiết — `14_dq_reconciliation.sql`

**Đề:** fact_incentive có `balance_achievement` và `revenue_achievement` theo chi nhánh–tháng. Tự tính lại hai tỷ lệ này từ fact_performance rồi so sánh. Dòng nào lệch quá 0,0005?

**Đầu ra:** `month, branch_id, bal_tinh_lai, bal_bang_incentive, rev_tinh_lai, rev_bang_incentive, loai_lech`.

**Đáp số:**
- Dùng dữ liệu thô (chưa khử trùng): lệch balance 1 dòng (HP 2025-07: 0,9969 so với 0,9961). Đây là dòng trùng ở Bài 1.
- Dùng `v_perf_clean`: balance khớp 100%.
- Revenue lệch 2 dòng, đúng 2 tháng có NULL ở Bài 2:
  - Nếu cộng plan đủ mà actual thiếu: HN 2025-03 ra **85,07%** so với 101,90%; HN 2025-12 ra 98,83% so với 100,72%.
  - Nếu loại dòng NULL khỏi cả plan: HN 2025-03 ra 101,91% (khớp); HN 2025-12 ra 100,64% (vẫn lệch nhẹ, vì dòng bị thiếu có tỷ lệ riêng khác trung bình).

Kết luận: bảng incentive được tính **trước** khi dữ liệu doanh thu bị mất. Nếu tính lại incentive từ dữ liệu hiện tại mà không xử lý NULL, HN tháng 3/2025 sẽ bị tính thiếu thưởng.

**Gợi ý:** CTE tính lại theo `(month, branch_id)`, JOIN với fact_incentive, lọc bằng `ABS(a - b) > 0.0005`.

**Câu hỏi bảo vệ:**
- Khi bảng tổng hợp và bảng chi tiết không khớp, bạn tin bảng nào? Quy trình xử lý thế nào trước khi phát hành báo cáo? (Liên hệ việc đối soát timesheet, kế hoạch và kế toán ở công ty.)
- Vì sao cần ngưỡng 0,0005 mà không so sánh bằng `=`?

---

### Bài 15. Bảng xếp hạng KPI chi nhánh (K13) — `15_kpi_ranking.sql`

**Đề:** Mỗi chi nhánh: có bao nhiêu tháng đạt KPI ≥ 100, tỷ lệ đạt, KPI trung bình, tổng quỹ incentive. Xếp hạng theo tỷ lệ đạt; nếu bằng nhau thì xét KPI trung bình.

**Đầu ra:** `hang, branch_name, so_thang_dat, ty_le_dat, kpi_tb, tong_incentive_mn`.

**Đáp số:**

| Hạng | Chi nhánh | Tháng đạt | Tỷ lệ | KPI TB | Quỹ |
|---|---|---|---|---|---|
| 1 | BN | 14/18 | 77,8% | 100,92 | 294,7 |
| 2 | HN | 14/18 | 77,8% | 100,51 | 283,7 |
| 3 | QN | 9/18 | 50,0% | 100,32 | 278,6 |
| 4 | HP | 5/18 | 27,8% | 99,23 | 249,3 |

**Gợi ý:** `SUM(CASE WHEN kpi_score >= 100 THEN 1 ELSE 0 END)`. Có thể sort theo nhiều cột, hoặc dùng `ORDER BY` với hai cột bên trong `RANK() OVER (...)`.

**Câu hỏi bảo vệ:**
- HP chỉ đạt 5 tháng nhưng quỹ vẫn được 249,3, chỉ kém BN 15%. Công thức `MAX(KPI − 90, 0) × 1,5` có tạo đủ khác biệt không? Bạn đề xuất gì?
- Kết hợp với Bài 13: BN đứng số 1 có xứng đáng không?

---

## 5. Giai đoạn 2: nối SQL với dashboard (buổi 9)

1. Đổi các bài dashboard cần (5, 6/6b, 7, 8, 12, 13b, 14, 15) thành **VIEW** trong schema `north` (ví dụ `north.v_monthly_revenue`). Viết `03_sql/north/run_all.sql` gọi lần lượt các file bằng `\i`. Một lệnh `psql -f run_all.sql` dựng lại toàn bộ.
2. Power BI: Get Data → PostgreSQL database → server `localhost`, database `bank_kpi` → chọn các view `north.v_*`. Bỏ toàn bộ nguồn CSV có đường dẫn cứng `D:\Documents\...`. Nếu Power BI báo thiếu driver thì cài Npgsql. Không dùng câu SQL dán thẳng trong Power BI: logic phải nằm trong view, để bạn chỉ có một chỗ cần bảo vệ.
3. Xuất thêm mỗi view ra CSV vào `04_analysis/north_outputs/` bằng `\copy (SELECT * FROM north.v_...) TO ...`. Người xem GitHub không có Postgres vẫn xem được kết quả.
4. Đối chiếu: KPI card trên dashboard phải ra đúng số ở Bài 4, 5, 7. Lệch thì sửa measure, không sửa số.
5. Tách "Huy động" và "Dư nợ tín dụng" thành hai chỉ tiêu riêng trên dashboard (xem Bài 6).

---

## 6. Giai đoạn 3: viết lại câu chuyện (buổi 10)

`variance_analysis.md` viết lại hoàn toàn bằng số miền Bắc. Khung gợi ý, bạn tự viết chữ:
1. Tổng thể: doanh thu toàn kỳ 100,29%, nhưng từ 2026-02 trở đi tháng nào cũng dưới kế hoạch (Bài 4, 5).
2. Điểm nóng: HP – SME từ 2026-01, hụt khoảng 9%, do khách hàng mới (Bài 8, 9, 11).
3. Rủi ro thiết kế KPI: BN vi phạm hạn mức không TSBĐ tháng 11–12/2025 lại nhận thưởng cao nhất (Bài 12, 13).
4. Mùa vụ: thẻ Quảng Ninh hè 2025 (Bài 10).
5. Chất lượng dữ liệu: 1 dòng trùng, 2 dòng thiếu, ảnh hưởng gì đến số và đến thưởng (Bài 1, 2, 14).
6. Giới hạn: dữ liệu mô phỏng, chỉ 18 tháng, không có kế hoạch cho nửa cuối 2026.

README 5 mục. Mục "Cách chạy" chỉ cần 3 dòng: tạo database `bank_kpi` → `psql -d bank_kpi -f 03_sql/north/run_all.sql` → mở PBIP và trỏ tới `localhost/bank_kpi`.

Xóa hoặc chuyển vào thư mục `archive/`: SQL cũ, `raw_simulated/`, `reference/` của kịch bản tổng quát, `BankKPI.SemanticModel`. Repo chỉ còn một câu chuyện.

---

## 7. Cách gửi bài cho tôi review

Mỗi lần gửi: tên file, câu SQL, kết quả bạn ra (5 dòng đầu hoặc số kiểm tra), và câu trả lời ngắn cho phần "Câu hỏi bảo vệ". Tôi sẽ:
- chỉ ra chỗ sai logic và chỗ dễ bị hỏi vặn,
- hỏi thêm 1–2 câu như người phỏng vấn,
- không viết lại SQL giúp bạn.

Ra đúng đáp số chưa phải là xong. Xong là khi bạn giải thích được vì sao nó đúng.
