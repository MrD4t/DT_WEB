CREATE TABLE danh_muc (
    ma_danh_muc BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    ten_danh_muc VARCHAR(150) NOT NULL UNIQUE,
    mo_ta TEXT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;

CREATE TABLE san_pham (
    -- Ma noi bo de lien ket anh, khuyen mai va chi tiet don hang.
    ma_san_pham BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    -- Moi quy cach ban co SKU rieng, vi du DT-YDP70 (hu le), DT-YDP70HQ (hop qua).
    sku VARCHAR(32) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL UNIQUE
        CHECK (CHAR_LENGTH(TRIM(sku)) > 0 AND CHAR_LENGTH(sku) = CHAR_LENGTH(TRIM(sku))),
    -- Danh muc chinh cua san pham.
    ma_danh_muc BIGINT UNSIGNED NOT NULL,
    ten_san_pham VARCHAR(255) NOT NULL,
    thuong_hieu VARCHAR(150),
    mo_ta TEXT,
    quy_cach VARCHAR(150),
    thanh_phan TEXT,
    cach_dung TEXT,
    khong_duong TINYINT CHECK (khong_duong IN (0, 1)),
    danh_gia DECIMAL(3,2) CHECK (danh_gia BETWEEN 1.00 AND 5.00),
    gia_ban BIGINT UNSIGNED NOT NULL CHECK (gia_ban > 0),
    so_luong_ton INT UNSIGNED NOT NULL DEFAULT 0,
    hien_thi TINYINT NOT NULL DEFAULT 1 CHECK (hien_thi IN (0, 1)),
    FOREIGN KEY (ma_danh_muc) REFERENCES danh_muc(ma_danh_muc)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;

-- Danh muc bo sung cua san pham.
CREATE TABLE san_pham_danh_muc (
    ma_san_pham BIGINT UNSIGNED NOT NULL,
    ma_danh_muc BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (ma_san_pham, ma_danh_muc),
    INDEX idx_san_pham_danh_muc_theo_danh_muc (ma_danh_muc, ma_san_pham),
    FOREIGN KEY (ma_san_pham) REFERENCES san_pham(ma_san_pham),
    FOREIGN KEY (ma_danh_muc) REFERENCES danh_muc(ma_danh_muc)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;

CREATE TABLE anh_san_pham (
    ma_anh BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    ma_san_pham BIGINT UNSIGNED NOT NULL,
    duong_dan_anh TEXT NOT NULL,
    FOREIGN KEY (ma_san_pham) REFERENCES san_pham(ma_san_pham)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;

CREATE TABLE banner (
    ma_banner BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    tieu_de VARCHAR(150),
    duong_dan_anh TEXT NOT NULL CHECK (CHAR_LENGTH(TRIM(duong_dan_anh)) > 0),
    duong_dan_lien_ket TEXT,
    thu_tu INT UNSIGNED NOT NULL DEFAULT 0,
    hien_thi TINYINT NOT NULL DEFAULT 1 CHECK (hien_thi IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;

CREATE TABLE khuyen_mai (
    ma_khuyen_mai BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    ten_khuyen_mai VARCHAR(255) NOT NULL CHECK (CHAR_LENGTH(TRIM(ten_khuyen_mai)) > 0),
    phan_tram_giam TINYINT UNSIGNED NOT NULL CHECK (phan_tram_giam BETWEEN 1 AND 99),
    ngay_bat_dau DATE NOT NULL,
    ngay_ket_thuc DATE NOT NULL,
    CHECK (ngay_bat_dau <= ngay_ket_thuc)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;

CREATE TABLE san_pham_khuyen_mai (
    ma_san_pham BIGINT UNSIGNED NOT NULL,
    ma_khuyen_mai BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (ma_san_pham, ma_khuyen_mai),
    FOREIGN KEY (ma_san_pham) REFERENCES san_pham(ma_san_pham),
    FOREIGN KEY (ma_khuyen_mai) REFERENCES khuyen_mai(ma_khuyen_mai)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;

CREATE TABLE khach_hang (
    ma_khach_hang BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    ho_ten VARCHAR(150),
    so_dien_thoai VARCHAR(10) NOT NULL UNIQUE
        CHECK (CHAR_LENGTH(so_dien_thoai) = 10 AND so_dien_thoai NOT REGEXP '[^0-9]'),
    xac_minh_so_dien_thoai_luc DATETIME,
    email VARCHAR(254),
    dia_chi TEXT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;

-- Thoi diem OTP dung Unix timestamp tinh bang giay.
-- Moi so dien thoai chi co mot yeu cau hien tai, ke ca truoc khi co ho so.
CREATE TABLE xac_thuc_otp (
    so_dien_thoai VARCHAR(10) NOT NULL PRIMARY KEY
        CHECK (CHAR_LENGTH(so_dien_thoai) = 10 AND so_dien_thoai NOT REGEXP '[^0-9]'),
    ma_yeu_cau VARCHAR(128) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE
        CHECK (CHAR_LENGTH(TRIM(ma_yeu_cau)) > 0),
    ma_otp_hmac VARCHAR(255) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
        CHECK (CHAR_LENGTH(TRIM(ma_otp_hmac)) > 0),
    tao_luc BIGINT UNSIGNED NOT NULL,
    het_han_luc BIGINT UNSIGNED NOT NULL,
    so_lan_thu INT UNSIGNED NOT NULL DEFAULT 0,
    da_dung_luc BIGINT UNSIGNED,
    CHECK (het_han_luc > tao_luc),
    CHECK (da_dung_luc IS NULL OR (da_dung_luc >= tao_luc AND da_dung_luc < het_han_luc))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;

CREATE TABLE quan_tri_vien (
    ma_quan_tri_vien BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    ten_dang_nhap VARCHAR(100) NOT NULL UNIQUE
        CHECK (CHAR_LENGTH(TRIM(ten_dang_nhap)) > 0 AND ten_dang_nhap = TRIM(ten_dang_nhap)),
    mat_khau_bam VARCHAR(255) NOT NULL CHECK (CHAR_LENGTH(TRIM(mat_khau_bam)) > 0),
    dang_hoat_dong TINYINT NOT NULL DEFAULT 1 CHECK (dang_hoat_dong IN (0, 1)),
    ngay_tao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;

-- Luong COD: cho xac nhan -> da xac nhan -> dang giao -> hoan tat.
-- Backend kiem tra thu tu trang thai va cap nhat don cung voi tru/hoan ton trong mot giao dich.
CREATE TABLE don_hang (
    ma_don_hang BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    ma_tra_cuu VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
    ma_khach_hang BIGINT UNSIGNED,
    ten_nguoi_nhan VARCHAR(150) NOT NULL,
    so_dien_thoai_nhan VARCHAR(10) NOT NULL
        CHECK (CHAR_LENGTH(so_dien_thoai_nhan) = 10 AND so_dien_thoai_nhan NOT REGEXP '[^0-9]'),
    dia_chi_giao TEXT NOT NULL,
    ghi_chu TEXT,
    phi_giao_hang BIGINT UNSIGNED NOT NULL DEFAULT 0,
    trang_thai VARCHAR(20) COLLATE utf8mb4_bin NOT NULL DEFAULT 'cho_xac_nhan',
    thu_cod_luc DATETIME,
    ngay_dat DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ma_khach_hang) REFERENCES khach_hang(ma_khach_hang),
    CHECK (trang_thai IN ('cho_xac_nhan', 'da_xac_nhan', 'dang_giao', 'hoan_tat', 'da_huy')),
    CHECK (trang_thai <> 'hoan_tat' OR thu_cod_luc IS NOT NULL)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;

CREATE TABLE chi_tiet_don_hang (
    ma_don_hang BIGINT UNSIGNED NOT NULL,
    ma_san_pham BIGINT UNSIGNED NOT NULL,
    ten_san_pham_luc_dat VARCHAR(255) NOT NULL,
    so_luong INT UNSIGNED NOT NULL CHECK (so_luong > 0),
    don_gia_luc_dat BIGINT UNSIGNED NOT NULL CHECK (don_gia_luc_dat > 0),
    PRIMARY KEY (ma_don_hang, ma_san_pham),
    FOREIGN KEY (ma_don_hang) REFERENCES don_hang(ma_don_hang),
    FOREIGN KEY (ma_san_pham) REFERENCES san_pham(ma_san_pham)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_520_ci;
