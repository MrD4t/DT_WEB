-- Danh sach san pham: gia tu, ton theo quy cach dang hien thi.
SELECT sp.ma_san_pham, sp.ten_san_pham, sp.slug, dm.ten_danh_muc,
       MIN(qc.gia_ban) AS gia_tu, COUNT(qc.ma_quy_cach) AS so_quy_cach
FROM san_pham sp
JOIN danh_muc dm ON dm.ma_danh_muc = sp.ma_danh_muc
JOIN quy_cach qc ON qc.ma_san_pham = sp.ma_san_pham AND qc.hien_thi = 1
WHERE sp.hien_thi = 1
GROUP BY sp.ma_san_pham, sp.ten_san_pham, sp.slug, dm.ten_danh_muc
ORDER BY sp.ma_san_pham;

-- Chon quy cach: moi SKU co gia, ton va anh rieng.
SELECT qc.ma_quy_cach, qc.ma_san_pham, qc.sku, qc.ten_quy_cach,
       qc.gia_ban, qc.so_luong_ton, a.duong_dan_anh, a.thu_tu
FROM quy_cach qc
LEFT JOIN anh_quy_cach a ON a.ma_quy_cach = qc.ma_quy_cach
WHERE qc.ma_san_pham = 1 AND qc.hien_thi = 1
ORDER BY qc.thu_tu, qc.ma_quy_cach, a.thu_tu, a.ma_anh;

-- Diem sao la du lieu tinh tu danh gia that; chua co danh gia thi NULL.
SELECT sp.ma_san_pham, sp.ten_san_pham,
       COUNT(dg.ma_danh_gia) AS so_danh_gia, AVG(dg.so_sao) AS diem_trung_binh
FROM san_pham sp
LEFT JOIN danh_gia_san_pham dg ON dg.ma_san_pham = sp.ma_san_pham
GROUP BY sp.ma_san_pham, sp.ten_san_pham;
