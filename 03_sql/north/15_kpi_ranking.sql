-- Bài 15. Bảng xếp hạng KPI chi nhánh (K13) — `15_kpi_ranking.sql`
-- Schema: north | PostgreSQL 17 | Spec: archive/sql_walkthrough.md
-- Đề: Mỗi chi nhánh: có bao nhiêu tháng đạt KPI ≥ 100, tỷ lệ đạt, KPI trung bình, tổng quỹ incentive. Xếp hạng theo tỷ lệ đạt; nếu bằng nhau thì xét KPI trung bình.
-- Đầu ra: `hang, branch_name, so_thang_dat, ty_le_dat, kpi_tb, tong_incentive_mn`.

CREATE OR REPLACE VIEW north.v_kpi_ranking AS
WITH kpi AS (
SELECT
	branch_id,
	SUM(
		CASE
			WHEN kpi_score >=100
			THEN 1 ELSE 0 END
	) 
	AS so_thang_dat,
	COUNT(*) AS tong_thang,
	AVG(kpi_score) AS kpi_tb,
	SUM(incentive_pool_mn) AS tong_incentive_mn
FROM north.fact_incentive
GROUP BY branch_id
)

SELECT
	RANK() OVER (ORDER BY (so_thang_dat *1.0 / tong_thang) desc, kpi_tb desc ) AS hang,
	b.branch_name,
	k.so_thang_dat,
	ROUND(so_thang_dat*100.0/tong_thang, 1) AS ty_le_dat,
	ROUND(k.kpi_tb, 2) AS kpi_tb,
	k.tong_incentive_mn
FROM kpi k
JOIN north.dim_branch b ON b.branch_id = k.branch_id;

/*
Kết quả:
  hang | branch_name   | so_thang_dat | ty_le_dat | kpi_tb | tong_incentive_mn
     1 | CN Bắc Ninh   |           14 |      77.8 | 100.92 |            294.70
     2 | CN Hà Nội     |           14 |      77.8 | 100.51 |            283.70
     3 | CN Quảng Ninh |            9 |      50.0 | 100.32 |            278.60
     4 | CN Hải Phòng  |            5 |      27.8 |  99.23 |            249.30

Câu hỏi bảo vệ:
1. HP chỉ đạt 5/18 tháng nhưng quỹ vẫn bằng ~85% BN. Công thức MAX(KPI − 90, 0) × 1,5 có tạo đủ khác biệt không? Đề xuất gì?
- Công thức tuyến tính, không phân biệt đạt / không đạt
- Đề xuất: Thêm bậc tại mốc 100. ví dụ KPI < 95 thì không thưởng. 95-100 thì thưởng 1 nửa. >=100 thì thưởng đủ; tùy theo ngưỡng thưởng tự đặt ra

2. Kết hợp với Bài 13: BN đứng số 1 có xứng đáng không?
- Không xứng đáng. Nếu cắt thưởng 2 tháng vi phạm (11–12/2025, vượt hạn mức vay không TSBĐ), quỹ BN giảm từ 294,7 xuống 249,9 và BN tụt xuống hạng 3.
- Số tháng đạt của BN bằng HN (14/18). BN đứng trên HN chỉ nhờ KPI TB cao hơn, mà KPI TB cao hơn lại đến từ 2 tháng vi phạm đó (KPI 104,97).
- Kết luận: bảng xếp hạng hiện tại thưởng cho rủi ro. Cần đưa điều kiện tuân thủ vào KPI.
*/