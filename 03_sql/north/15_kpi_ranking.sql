-- 15_kpi_ranking.sql — Bảng xếp hạng KPI chi nhánh (K13)
-- Mục đích: Mỗi chi nhánh: có bao nhiêu tháng đạt KPI ≥ 100, tỷ lệ đạt, KPI trung bình, tổng quỹ incentive. Xếp hạng theo tỷ lệ đạt; nếu bằng nhau thì xét KPI trung bình.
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

Ghi chú:
- HP chỉ đạt 5/18 tháng nhưng quỹ vẫn bằng khoảng 85% BN: công thức MAX(KPI − 90, 0) × 1,5 tuyến tính,
  không phân biệt đạt / không đạt. Đề xuất thêm bậc tại mốc 100 (ví dụ < 95 không thưởng, 95–100 thưởng một nửa, ≥ 100 thưởng đủ).
- BN đứng số 1 không xứng đáng: số tháng đạt bằng HN (14/18), BN chỉ hơn nhờ KPI trung bình cao, mà phần cao đó đến từ
  2 tháng vi phạm (xem 13). Cắt thưởng 2 tháng đó thì BN tụt xuống hạng 3.
*/