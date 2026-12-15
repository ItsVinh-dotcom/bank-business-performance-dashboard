-- Bài 12. Rà soát vi phạm chính sách — `12_policy_violations.sql`
-- Schema: north | PostgreSQL 17 | Spec: archive/sql_walkthrough.md
-- Đề: Chi nhánh nào vi phạm hạn mức cho vay không TSBĐ (K15) hoặc trần hoa hồng (K17), vào tháng nào? Tháng đó KPI và incentive bao nhiêu? Hành động đề xuất là gì?
-- Đầu ra: `month, branch_name, unsecured_loan_ratio, unsecured_loan_limit, commission_ratio, commission_cap, vi_pham` (`'Không TSBĐ'`, `'Hoa hồng'`, `'Cả hai'`), `kpi_score, incentive_pool_mn, hanh_dong`. Chỉ các dòng vi phạm.

CREATE OR REPLACE VIEW north.v_policy_violations AS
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
WHERE vi_pham IS NOT NULL;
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
1. Vì sao dùng > mà không dùng >=? Ai quyết định điều này?
- Hạn mức 30% thường được viết là "không vượt quá 30%". Nghĩa là đúng 30% vẫn tuân thủ, chỉ trên 30% mới vi phạm. Vì vậy dùng >.
  Nếu văn bản viết "phải dưới 30%" thì đúng 30% đã là vi phạm, khi đó phải dùng >=.
- Người quyết định là đơn vị sở hữu chính sách (Quản lý rủi ro / Pháp chế – Tuân thủ), theo đúng câu chữ trong quy định nội bộ.
  Người phân tích không tự chọn. Phải hỏi lại, rồi ghi lựa chọn vào kpi_dictionary.
- Trên bộ dữ liệu này không có dòng nào đúng bằng 30%, nên kết quả như nhau. Nhưng khi dữ liệu thật có dòng 30,00%,
  chọn sai dấu sẽ thêm hoặc bớt một vi phạm, kéo theo giữ hoặc trả incentive sai.
- Cột tỷ lệ là NUMERIC nên phép so bằng là chính xác. Nếu là FLOAT, giá trị 0.3 có thể lưu thành 0.30000000000000004,
  và > sẽ báo vi phạm sai.
*/

