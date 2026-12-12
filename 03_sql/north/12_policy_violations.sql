-- Bài 12. Rà soát vi phạm chính sách — `12_policy_violations.sql`
-- Schema: north | PostgreSQL 17 | Spec: 08_documentation/LO_TRINH_SQL_BANK_KPI.md
-- Đề: Chi nhánh nào vi phạm hạn mức cho vay không TSBĐ (K15) hoặc trần hoa hồng (K17), vào tháng nào? Tháng đó KPI và incentive bao nhiêu? Hành động đề xuất là gì?
-- Đầu ra: `month, branch_name, unsecured_loan_ratio, unsecured_loan_limit, commission_ratio, commission_cap, vi_pham` (`'Không TSBĐ'`, `'Hoa hồng'`, `'Cả hai'`), `kpi_score, incentive_pool_mn, hanh_dong`. Chỉ các dòng vi phạm.

WITH joined AS (
SELECT
	p.month,
	b.branch_name,
	p.unsecured_loan_ratio,
	p.unsecured_loan_limit,
	p.commission_ratio,
	p.commission_cap,
	CASE
		WHEN p.unsecured_loan_ratio > p.unsecured_loan_limit
		AND p.commission_ratio > p.commission_cap THEN 'Cả hai'
		WHEN p.unsecured_loan_ratio > p.unsecured_loan_limit THEN 'Không TSBĐ'
		WHEN p.commission_ratio > p.commission_cap THEN 'Hoa hồng'
	END AS vi_pham,
	i.kpi_score,
	i.incentive_pool_mn
FROM north.fact_policy_check p
JOIN north.fact_incentive i ON i.month = p.month AND i.branch_id = p.branch_id
JOIN north.dim_branch b ON b.branch_id = p.branch_id
),
labeled AS (
SELECT
	*,
	CASE vi_pham
	    WHEN 'Cả hai'     THEN 'Giữ toàn bộ incentive, rà soát hồ sơ vay và chi hoa hồng'
	    WHEN 'Không TSBĐ' THEN 'Giữ incentive chờ rà soát hồ sơ vay tiêu dùng'
	    WHEN 'Hoa hồng'   THEN 'Thu hồi phần hoa hồng vượt trần'
	ELSE 'CHƯA CÓ HÀNH ĐỘNG - kiểm tra nhãn'
	END AS hanh_dong
	FROM joined
)
SELECT * FROM labeled        -- tên CTE chứa vi_pham và hanh_dong
WHERE vi_pham IS NOT NULL
ORDER BY month, branch_name;
/*
Kết quả: 2 dòng, đều là CN Bắc Ninh
  2025-11 | 0.3193 | 0.3000 | 0.0254 | 0.0350 | Không TSBĐ | 104.43 | 21.6
  2025-12 | 0.3170 | 0.3000 | 0.0268 | 0.0350 | Không TSBĐ | 105.50 | 23.2
Kiểm tra thêm: không có vi phạm hoa hồng (tỷ lệ cao nhất 3,22%, trần 3,5%).
Không có dòng nào đúng bằng hạn mức, nên dùng > hay >= đều ra cùng kết quả trên bộ dữ liệu này.

Kết luận:
- BN vượt hạn mức cho vay không TSBĐ 30% trong 2 tháng liên tiếp: 31,93% và 31,70%.
  Ngoài 2 tháng này, không chi nhánh nào vượt 28,3% (cao nhất là BN 2025-05: 28,26%), nên đây là bước nhảy cuối năm, không phải mức nền.
- Hai tháng vi phạm cũng là hai tháng BN có KPI và incentive cao nhất (104,43 / 21,6 và 105,50 / 23,2).
  Bài 13 sẽ kiểm chứng: KPI đang thưởng cho tăng trưởng đến từ khoản vay rủi ro hơn.
- Hành động: giữ incentive 2 tháng này chờ rà soát hồ sơ vay tiêu dùng; yêu cầu BN đưa tỷ lệ về dưới 30%;
  đề xuất thêm điều kiện tuân thủ vào công thức KPI.

Câu hỏi bảo vệ:
1. Bảng này giống bảng rà soát trigger BCP ở FPT IS ở điểm nào?
   (Khi phỏng vấn, nói "các tiêu chí rà soát dự án", không nói tên chương trình BCP.)
- Cùng một quy trình 4 bước: lấy tiêu chí có sẵn → quét toàn bộ đối tượng mỗi kỳ → gắn cờ khi vi phạm → gắn hành động và gửi người chịu trách nhiệm.
  + Ở FPT IS: rà soát khoảng 10 dự án/tuần theo 5 tiêu chí có sẵn của chương trình:
    1) vượt kế hoạch chi phí; 2) không có hợp đồng nhưng phát sinh nguồn lực; 3) không có doanh số nhưng dùng trên 5 MM/tháng;
    4) doanh số trong năm thấp hơn chi phí; 5) dự án bảo hành, bảo trì đã hết hạn hợp đồng.
    Mình tự theo dõi thêm trigger dự kiến trễ golive so với kế hoạch.
  + Ở đây: 2 tiêu chí là tỷ lệ không TSBĐ > hạn mức 30% (K15) và tỷ lệ hoa hồng > trần 3,5% (K17), quét theo tháng × chi nhánh.
- Tương ứng từng phần:
  | Bảng rà soát dự án (FPT IS)          | Bài 12 (ngân hàng)                         |
  | Dự án × tuần                         | Chi nhánh × tháng                          |
  | 5 tiêu chí trigger                   | 2 tiêu chí K15, K17                         |
  | Tiêu chí vi phạm                     | Cột vi_pham (Không TSBĐ / Hoa hồng / Cả hai) |
  | Allocate lại nhân sự để man-month    | Cột hanh_dong: giữ incentive, yêu cầu       |
  | không vượt plan nguồn lực            | đưa tỷ lệ về dưới hạn mức                   |
  | Gửi Giám đốc trung tâm               | Gửi Giám đốc chi nhánh / Quản lý rủi ro    |
- Cùng nguyên tắc:
  + Tiêu chí do chương trình hoặc chính sách đặt ra. Người rà soát không tự đặt ngưỡng, chỉ áp dụng đúng và nêu chỗ chưa rõ.
  + Danh sách chỉ hiện dòng vi phạm, nhưng phải chứng minh đã quét đủ (ở đây 72 dòng = 4 chi nhánh × 18 tháng).
  + Danh sách vi phạm phải đi kèm hành động. Một danh sách không có hành động thì không ai xử lý.
- Điểm khác, cũng là phần đi thêm trong project: ở FPT IS, mình rà soát vi phạm và xử lý từng dự án.
  Ở đây mình nối vi phạm với KPI và incentive. Kết quả cho thấy BN vi phạm đúng vào 2 tháng nhận thưởng cao nhất,
  tức là lỗi nằm ở cách thiết kế cơ chế thưởng, không chỉ ở một chi nhánh (Bài 13).
- Câu trả lời mẫu (khoảng 30 giây):
  "Ở FPT IS, mỗi tuần tôi rà soát khoảng 10 dự án theo 5 tiêu chí có sẵn, như vượt kế hoạch chi phí, hoặc không có doanh số
  nhưng dùng trên 5 man-month một tháng. Với mỗi dự án bị đánh dấu, tôi allocate lại nhân sự để không vượt plan nguồn lực,
  rồi gửi danh sách cho Giám đốc trung tâm. Bài 12 là cùng quy trình đó áp vào rủi ro tín dụng: so tỷ lệ cho vay không TSBĐ
  với hạn mức, gắn cờ, đề xuất hành động. Tôi làm thêm một bước là nối với KPI. Từ đó thấy chi nhánh vi phạm lại nhận thưởng cao nhất,
  nên đề xuất thêm điều kiện tuân thủ vào công thức KPI."

2. Vì sao dùng > mà không dùng >=? Ai quyết định điều này?
- Hạn mức 30% thường được viết là "không vượt quá 30%". Nghĩa là đúng 30% vẫn tuân thủ, chỉ trên 30% mới vi phạm. Vì vậy dùng >.
  Nếu văn bản viết "phải dưới 30%" thì đúng 30% đã là vi phạm, khi đó phải dùng >=.
- Người quyết định là đơn vị sở hữu chính sách (Quản lý rủi ro / Pháp chế – Tuân thủ), theo đúng câu chữ trong quy định nội bộ.
  Người phân tích không tự chọn. Phải hỏi lại, rồi ghi lựa chọn vào kpi_dictionary.
- Trên bộ dữ liệu này không có dòng nào đúng bằng 30%, nên kết quả như nhau. Nhưng khi dữ liệu thật có dòng 30,00%,
  chọn sai dấu sẽ thêm hoặc bớt một vi phạm, kéo theo giữ hoặc trả incentive sai.
- Cột tỷ lệ là NUMERIC nên phép so bằng là chính xác. Nếu là FLOAT, giá trị 0.3 có thể lưu thành 0.30000000000000004,
  và > sẽ báo vi phạm sai.
*/

