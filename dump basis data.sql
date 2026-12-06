-- DDL

CREATE TABLE pelanggan (
    id_pelanggan char(6)      NOT NULL,
    nama         varchar(100) NOT NULL,
    no_hp        varchar(15)  NOT NULL,
    alamat       varchar(100),
    CONSTRAINT pk_pelanggan PRIMARY KEY (id_pelanggan),
    CONSTRAINT uq_pelanggan_no_hp UNIQUE (no_hp)
);

CREATE TABLE voucher_promo (
    id_voucher    char(6)       NOT NULL,
    kode_voucher  varchar(30)   NOT NULL,
    nama_promo    varchar(50)   NOT NULL,
    persen_diskon decimal(5,2)  NOT NULL,
    maks_potongan decimal(12,2) NOT NULL,
    status_aktif  boolean       NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_voucher_promo PRIMARY KEY (id_voucher),
    CONSTRAINT uq_voucher_kode UNIQUE (kode_voucher),
    CONSTRAINT ck_voucher_persen CHECK (persen_diskon > 0 AND persen_diskon <= 100),
    CONSTRAINT ck_voucher_maks CHECK (maks_potongan >= 0)
);

CREATE TABLE pegawai (
    id_pegawai   char(6)      NOT NULL,
    nama_pegawai varchar(100) NOT NULL,
    jabatan      varchar(30)  NOT NULL,
    shift        varchar(20)  NOT NULL,
    status_kerja varchar(20)  NOT NULL DEFAULT 'Aktif',
    CONSTRAINT pk_pegawai PRIMARY KEY (id_pegawai),
    CONSTRAINT ck_pegawai_shift CHECK (shift IN ('Pagi', 'Siang', 'Malam')),
    CONSTRAINT ck_pegawai_status CHECK (status_kerja IN ('Aktif', 'Cuti', 'Nonaktif'))
);

CREATE TABLE layanan (
    id_layanan   char(6)       NOT NULL,
    nama_layanan varchar(100)  NOT NULL,
    harga_dasar  decimal(12,2) NOT NULL,
    CONSTRAINT pk_layanan PRIMARY KEY (id_layanan),
    CONSTRAINT ck_layanan_harga CHECK (harga_dasar > 0)
);

CREATE TABLE pesanan (
    id_pesanan             char(6)       NOT NULL,
    tanggal_masuk          timestamp     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tanggal_diambil        timestamp,
    metode_pembayaran      varchar(30),
    status_pesanan         varchar(20)   NOT NULL DEFAULT 'Diterima',
    status_bayar           varchar(20)   NOT NULL DEFAULT 'Belum Bayar',
    total_biaya            decimal(12,2) NOT NULL DEFAULT 0,
    tanggal_selesai        timestamp,
    pelanggan_id_pelanggan char(6)       NOT NULL,
    pegawai_id_pegawai     char(6)       NOT NULL,
    voucher_promo_id_voucher char(6),
    CONSTRAINT pk_pesanan PRIMARY KEY (id_pesanan),
    CONSTRAINT ck_pesanan_status_bayar CHECK (status_bayar IN ('Belum Bayar', 'DP', 'Lunas')),
    CONSTRAINT ck_pesanan_status_pesanan CHECK (status_pesanan IN ('Diterima', 'Diproses', 'Selesai', 'Diambil', 'Dibatalkan')),
    CONSTRAINT ck_pesanan_metode CHECK (metode_pembayaran IS NULL OR metode_pembayaran IN ('Tunai', 'Transfer', 'QRIS', 'E-Wallet')),
    CONSTRAINT ck_pesanan_total CHECK (total_biaya >= 0),
    CONSTRAINT ck_pesanan_selesai CHECK (tanggal_selesai IS NULL OR tanggal_selesai >= tanggal_masuk),
    CONSTRAINT ck_pesanan_diambil CHECK (tanggal_diambil IS NULL OR tanggal_diambil >= tanggal_masuk),
    CONSTRAINT fk_pesanan_pelanggan FOREIGN KEY (pelanggan_id_pelanggan)
        REFERENCES pelanggan (id_pelanggan) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_pesanan_pegawai FOREIGN KEY (pegawai_id_pegawai)
        REFERENCES pegawai (id_pegawai) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_pesanan_voucher FOREIGN KEY (voucher_promo_id_voucher)
        REFERENCES voucher_promo (id_voucher) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE detail_layanan (
    pesanan_id_pesanan char(6)       NOT NULL,
    layanan_id_layanan char(6)       NOT NULL,
    jumlah             decimal(6,2)  NOT NULL,
    subtotal           decimal(12,2) NOT NULL,
    CONSTRAINT pk_detail_layanan PRIMARY KEY (pesanan_id_pesanan, layanan_id_layanan),
    CONSTRAINT ck_detail_jumlah CHECK (jumlah > 0),
    CONSTRAINT ck_detail_subtotal CHECK (subtotal >= 0),
    CONSTRAINT fk_detail_pesanan FOREIGN KEY (pesanan_id_pesanan)
        REFERENCES pesanan (id_pesanan) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_detail_layanan FOREIGN KEY (layanan_id_layanan)
        REFERENCES layanan (id_layanan) ON UPDATE CASCADE ON DELETE CASCADE
);


-- DML

INSERT INTO pelanggan (id_pelanggan, nama, no_hp, alamat) VALUES
('PLG001', 'Siti Rahmawati', '081234560101', 'Jl. Darmo Permai Selatan 12, Surabaya'),
('PLG002', 'Budi Santoso', '081234560102', 'Jl. Kertajaya Indah 45, Surabaya'),
('PLG003', 'Dewi Lestari', '081234560103', 'Jl. Ngagel Jaya 8, Surabaya'),
('PLG004', 'Ahmad Fauzi', '081234560104', 'Jl. Rungkut Asri 21, Surabaya'),
('PLG005', 'Rina Kusumawati', '081234560105', 'Jl. Manyar Kertoarjo 17, Surabaya'),
('PLG006', 'Eko Prasetyo', '081234560106', 'Jl. Gubeng Kertajaya 3, Surabaya'),
('PLG007', 'Nur Aini', '081234560107', 'Jl. Wonokromo 99, Surabaya'),
('PLG008', 'Hendra Wijaya', '081234560108', 'Jl. Mulyosari Prima 14, Surabaya'),
('PLG009', 'Fitriani Putri', '081234560109', 'Jl. Keputih Tegal 6, Surabaya'),
('PLG010', 'Yoga Pratama', '081234560110', 'Jl. Dukuh Kupang 31, Surabaya'),
('PLG011', 'Lilis Suryani', '081234560111', 'Jl. Tenggilis Mejoyo 22, Surabaya'),
('PLG012', 'Rizky Ramadhan', '081234560112', 'Jl. Pucang Anom 5, Surabaya'),
('PLG013', 'Maya Anggraini', '081234560113', 'Jl. Klampis Ngasem 10, Surabaya'),
('PLG014', 'Andi Kurniawan', '081234560114', 'Jl. Jemursari 77, Surabaya'),
('PLG015', 'Indah Permatasari', '081234560115', 'Jl. Gayungsari Timur 9, Surabaya'),
('PLG016', 'Agus Setiawan', '081234560116', 'Jl. Sukolilo Dian Regency 18, Surabaya'),
('PLG017', 'Tri Wulandari', '081234560117', 'Jl. Bratang Binangun 40, Surabaya'),
('PLG018', 'Bayu Nugroho', '081234560118', 'Jl. Menur Pumpungan 25, Surabaya'),
('PLG019', 'Putri Handayani', '081234560119', 'Jl. Karang Menjangan 13, Surabaya'),
('PLG020', 'Dimas Aryo Saputra', '081234560120', 'Jl. Raya Darmo 150, Surabaya');

-- voucher_promo
INSERT INTO voucher_promo (id_voucher, kode_voucher, nama_promo, persen_diskon, maks_potongan, status_aktif) VALUES
('VCR001', 'PROMOBARU10', 'Diskon Pelanggan Baru', 10, 15000, TRUE),
('VCR002', 'HEMAT15', 'Diskon Hemat 15 Persen', 15, 25000, TRUE),
('VCR003', 'LAUNDRYDAY', 'Hari Laundry Nasional', 20, 30000, FALSE),
('VCR004', 'GAJIAN25', 'Promo Gajian Akhir Bulan', 25, 40000, TRUE),
('VCR005', 'KILOAN5', 'Potongan Kiloan', 5, 10000, TRUE),
('VCR006', 'SEPATU20', 'Spesial Cuci Sepatu', 20, 20000, TRUE),
('VCR007', 'RAMADAN30', 'Promo Ramadan', 30, 50000, FALSE),
('VCR008', 'MEMBER10', 'Diskon Member', 10, 20000, TRUE),
('VCR009', 'WEEKEND12', 'Promo Akhir Pekan', 12, 18000, TRUE),
('VCR010', 'BEDCOVER15', 'Promo Bed Cover', 15, 22000, TRUE),
('VCR011', 'HARIBESAR20', 'Promo Hari Besar', 20, 35000, FALSE),
('VCR012', 'KAMPUS8', 'Diskon Mahasiswa', 8, 12000, TRUE),
('VCR013', 'EXPRESS10', 'Diskon Layanan Express', 10, 15000, TRUE),
('VCR014', 'PAKETHEMAT', 'Paket Hemat Keluarga', 18, 30000, TRUE),
('VCR015', 'NATAL15', 'Promo Natal', 15, 25000, TRUE),
('VCR016', 'NEWYEAR20', 'Promo Tahun Baru', 20, 30000, TRUE),
('VCR017', 'AGUSTUS17', 'Merdeka Laundry', 17, 17000, FALSE),
('VCR018', 'SELASAHEMAT', 'Selasa Hemat', 10, 15000, TRUE),
('VCR019', 'REFERRAL10', 'Ajak Teman', 10, 15000, TRUE),
('VCR020', 'LOYAL30', 'Hadiah Pelanggan Setia', 30, 60000, TRUE);

-- pegawai
INSERT INTO pegawai (id_pegawai, nama_pegawai, jabatan, shift, status_kerja) VALUES
('PGW001', 'Slamet Riyadi', 'Kasir', 'Pagi', 'Aktif'),
('PGW002', 'Ratna Sari', 'Kasir', 'Siang', 'Aktif'),
('PGW003', 'Wawan Hermawan', 'Kasir', 'Malam', 'Aktif'),
('PGW004', 'Yuni Astuti', 'Kasir', 'Pagi', 'Aktif'),
('PGW005', 'Doni Setiawan', 'Kasir', 'Siang', 'Cuti'),
('PGW006', 'Bambang Irawan', 'Supervisor', 'Pagi', 'Aktif'),
('PGW007', 'Lia Marlina', 'Supervisor', 'Siang', 'Aktif'),
('PGW008', 'Tono Suharto', 'Operator Cuci', 'Pagi', 'Aktif'),
('PGW009', 'Joko Widodo', 'Operator Cuci', 'Siang', 'Aktif'),
('PGW010', 'Sri Mulyani', 'Operator Cuci', 'Malam', 'Aktif'),
('PGW011', 'Rudi Hartono', 'Operator Cuci', 'Pagi', 'Nonaktif'),
('PGW012', 'Endang Susilowati', 'Operator Setrika', 'Pagi', 'Aktif'),
('PGW013', 'Nina Oktaviani', 'Operator Setrika', 'Siang', 'Aktif'),
('PGW014', 'Fajar Nugraha', 'Operator Setrika', 'Malam', 'Aktif'),
('PGW015', 'Heri Purnomo', 'Kurir', 'Pagi', 'Aktif'),
('PGW016', 'Anto Wibowo', 'Kurir', 'Siang', 'Aktif'),
('PGW017', 'Dina Mariana', 'Admin', 'Pagi', 'Aktif'),
('PGW018', 'Galih Permana', 'Operator Dry Cleaning', 'Siang', 'Aktif'),
('PGW019', 'Wati Kurniasih', 'Operator Dry Cleaning', 'Pagi', 'Aktif'),
('PGW020', 'Ferry Gunawan', 'Kasir', 'Malam', 'Nonaktif');

-- layanan
INSERT INTO layanan (id_layanan, nama_layanan, harga_dasar) VALUES
('LYN001', 'Cuci Kiloan Reguler (per kg)', 7000),
('LYN002', 'Cuci Kiloan Express (per kg)', 12000),
('LYN003', 'Cuci Setrika Kiloan (per kg)', 9000),
('LYN004', 'Setrika Saja (per kg)', 6000),
('LYN005', 'Cuci Handuk (per kg)', 8000),
('LYN006', 'Cuci Seprai dan Sarung Bantal (per kg)', 8500),
('LYN007', 'Cuci Bed Cover (per pcs)', 45000),
('LYN008', 'Cuci Selimut (per pcs)', 30000),
('LYN009', 'Cuci Karpet (per m2)', 15000),
('LYN010', 'Cuci Gorden (per lembar)', 20000),
('LYN011', 'Cuci Sepatu (per pasang)', 40000),
('LYN012', 'Cuci Tas (per pcs)', 50000),
('LYN013', 'Cuci Topi (per pcs)', 15000),
('LYN014', 'Cuci Boneka (per pcs)', 25000),
('LYN015', 'Cuci Jaket (per pcs)', 25000),
('LYN016', 'Cuci Kemeja Satuan (per pcs)', 10000),
('LYN017', 'Dry Cleaning Jas (per pcs)', 35000),
('LYN018', 'Dry Cleaning Gaun (per pcs)', 60000),
('LYN019', 'Cuci Sleeping Bag (per pcs)', 40000),
('LYN020', 'Cuci Helm (per pcs)', 20000);

-- pesanan (80 baris)
INSERT INTO pesanan (id_pesanan, tanggal_masuk, tanggal_diambil, metode_pembayaran, status_pesanan, status_bayar, total_biaya, tanggal_selesai, pelanggan_id_pelanggan, pegawai_id_pegawai, voucher_promo_id_voucher) VALUES
('PSN001', '2026-08-06 12:20:00', '2026-08-13 02:20:00', 'E-Wallet', 'Diambil', 'Lunas', 156000, '2026-08-09 12:20:00', 'PLG017', 'PGW002', NULL),
('PSN002', '2026-08-06 14:15:00', '2026-08-10 12:15:00', 'Tunai', 'Diambil', 'Lunas', 50500, '2026-08-08 14:15:00', 'PLG006', 'PGW004', NULL),
('PSN003', '2026-08-08 08:00:00', '2026-08-14 05:00:00', 'QRIS', 'Diambil', 'Lunas', 96000, '2026-08-11 08:00:00', 'PLG007', 'PGW004', 'VCR016'),
('PSN004', '2026-08-11 10:50:00', '2026-08-17 22:50:00', 'Transfer', 'Diambil', 'Lunas', 32000, '2026-08-14 10:50:00', 'PLG016', 'PGW001', 'VCR003'),
('PSN005', '2026-08-14 17:35:00', '2026-08-19 18:35:00', 'QRIS', 'Diambil', 'Lunas', 7200, '2026-08-16 17:35:00', 'PLG010', 'PGW007', 'VCR006'),
('PSN006', '2026-08-14 20:40:00', '2026-08-19 22:40:00', 'Transfer', 'Diambil', 'Lunas', 95400, '2026-08-16 20:40:00', 'PLG015', 'PGW002', 'VCR019'),
('PSN007', '2026-08-15 15:25:00', '2026-08-18 06:25:00', 'QRIS', 'Diambil', 'Lunas', 84460, '2026-08-17 15:25:00', 'PLG004', 'PGW006', 'VCR014'),
('PSN008', '2026-08-16 11:20:00', '2026-08-20 00:20:00', 'QRIS', 'Diambil', 'Lunas', 42000, '2026-08-18 11:20:00', 'PLG014', 'PGW007', NULL),
('PSN009', '2026-08-16 19:35:00', '2026-08-21 02:35:00', 'E-Wallet', 'Diambil', 'Lunas', 48790, '2026-08-18 19:35:00', 'PLG001', 'PGW003', 'VCR014'),
('PSN010', '2026-08-17 15:40:00', NULL, NULL, 'Dibatalkan', 'Belum Bayar', 22050, NULL, 'PLG001', 'PGW002', 'VCR018'),
('PSN011', '2026-08-26 20:35:00', '2026-08-30 01:35:00', 'Transfer', 'Diambil', 'Lunas', 40000, '2026-08-27 20:35:00', 'PLG010', 'PGW003', NULL),
('PSN012', '2026-08-27 20:30:00', '2026-09-02 23:30:00', 'Transfer', 'Diambil', 'Lunas', 240000, '2026-08-31 20:30:00', 'PLG003', 'PGW004', NULL),
('PSN013', '2026-08-28 16:50:00', '2026-09-02 08:50:00', 'QRIS', 'Diambil', 'Lunas', 48000, '2026-08-31 16:50:00', 'PLG016', 'PGW001', 'VCR011'),
('PSN014', '2026-08-29 08:20:00', '2026-08-31 06:20:00', 'QRIS', 'Diambil', 'Lunas', 46000, '2026-08-30 08:20:00', 'PLG005', 'PGW001', NULL),
('PSN015', '2026-08-31 13:35:00', '2026-09-05 21:35:00', 'QRIS', 'Diambil', 'Lunas', 163000, '2026-09-03 13:35:00', 'PLG002', 'PGW002', NULL),
('PSN016', '2026-08-31 20:05:00', '2026-09-03 14:05:00', 'Tunai', 'Diambil', 'Lunas', 10000, '2026-09-02 20:05:00', 'PLG005', 'PGW004', NULL),
('PSN017', '2026-09-04 15:55:00', '2026-09-07 11:55:00', 'Tunai', 'Diambil', 'Lunas', 93000, '2026-09-06 15:55:00', 'PLG001', 'PGW007', NULL),
('PSN018', '2026-09-09 19:40:00', '2026-09-11 14:40:00', 'E-Wallet', 'Diambil', 'Lunas', 83750, '2026-09-10 19:40:00', 'PLG001', 'PGW006', NULL),
('PSN019', '2026-09-12 12:35:00', '2026-09-19 23:35:00', 'QRIS', 'Diambil', 'Lunas', 135000, '2026-09-16 12:35:00', 'PLG011', 'PGW002', NULL),
('PSN020', '2026-09-16 10:30:00', '2026-09-19 19:30:00', 'E-Wallet', 'Diambil', 'Lunas', 49000, '2026-09-19 10:30:00', 'PLG014', 'PGW001', NULL),
('PSN021', '2026-09-18 09:50:00', '2026-09-24 06:50:00', 'E-Wallet', 'Diambil', 'Lunas', 140000, '2026-09-22 09:50:00', 'PLG013', 'PGW002', NULL),
('PSN022', '2026-09-18 19:35:00', '2026-09-21 21:35:00', 'Tunai', 'Diambil', 'Lunas', 60000, '2026-09-20 19:35:00', 'PLG005', 'PGW004', NULL),
('PSN023', '2026-09-21 12:35:00', '2026-09-24 18:35:00', 'QRIS', 'Diambil', 'Lunas', 28000, '2026-09-24 12:35:00', 'PLG006', 'PGW004', NULL),
('PSN024', '2026-09-22 13:05:00', '2026-09-26 11:05:00', 'Tunai', 'Diambil', 'Lunas', 69000, '2026-09-23 13:05:00', 'PLG001', 'PGW003', 'VCR004'),
('PSN025', '2026-09-25 11:55:00', '2026-10-01 06:55:00', 'Tunai', 'Diambil', 'Lunas', 30000, '2026-09-28 11:55:00', 'PLG017', 'PGW006', NULL),
('PSN026', '2026-09-26 14:10:00', '2026-09-29 12:10:00', 'E-Wallet', 'Diambil', 'Lunas', 127500, '2026-09-28 14:10:00', 'PLG002', 'PGW004', 'VCR002'),
('PSN027', '2026-09-27 09:00:00', '2026-10-02 19:00:00', 'Tunai', 'Diambil', 'Lunas', 25000, '2026-09-29 09:00:00', 'PLG004', 'PGW003', NULL),
('PSN028', '2026-09-27 15:00:00', '2026-10-01 15:00:00', 'Transfer', 'Diambil', 'Lunas', 120000, '2026-09-30 15:00:00', 'PLG011', 'PGW004', NULL),
('PSN029', '2026-09-28 15:45:00', '2026-10-01 16:45:00', 'Tunai', 'Diambil', 'Lunas', 94500, '2026-09-29 15:45:00', 'PLG002', 'PGW001', NULL),
('PSN030', '2026-09-28 16:05:00', '2026-10-03 08:05:00', 'Tunai', 'Diambil', 'Lunas', 69750, '2026-09-30 16:05:00', 'PLG004', 'PGW006', 'VCR004'),
('PSN031', '2026-09-29 11:05:00', '2026-10-02 09:05:00', 'QRIS', 'Diambil', 'Lunas', 20000, '2026-09-30 11:05:00', 'PLG016', 'PGW001', NULL),
('PSN032', '2026-09-29 17:15:00', NULL, NULL, 'Dibatalkan', 'Belum Bayar', 111000, NULL, 'PLG009', 'PGW006', NULL),
('PSN033', '2026-10-02 17:00:00', '2026-10-06 04:00:00', 'QRIS', 'Diambil', 'Lunas', 17500, '2026-10-04 17:00:00', 'PLG007', 'PGW006', 'VCR020'),
('PSN034', '2026-10-03 12:50:00', '2026-10-09 17:50:00', 'Transfer', 'Diambil', 'Lunas', 180000, '2026-10-07 12:50:00', 'PLG003', 'PGW003', NULL),
('PSN035', '2026-10-03 20:40:00', '2026-10-08 02:40:00', 'E-Wallet', 'Diambil', 'Lunas', 80000, '2026-10-05 20:40:00', 'PLG003', 'PGW004', NULL),
('PSN036', '2026-10-06 20:50:00', '2026-10-11 05:50:00', 'Tunai', 'Diambil', 'Lunas', 103000, '2026-10-08 20:50:00', 'PLG010', 'PGW002', NULL),
('PSN037', '2026-10-07 08:25:00', '2026-10-12 04:25:00', 'E-Wallet', 'Diambil', 'Lunas', 54000, '2026-10-10 08:25:00', 'PLG016', 'PGW003', 'VCR018'),
('PSN038', '2026-10-07 13:10:00', '2026-10-11 17:10:00', 'QRIS', 'Diambil', 'Lunas', 60000, '2026-10-11 13:10:00', 'PLG010', 'PGW001', NULL),
('PSN039', '2026-10-08 17:35:00', '2026-10-15 09:35:00', 'E-Wallet', 'Diambil', 'Lunas', 50000, '2026-10-11 17:35:00', 'PLG005', 'PGW004', NULL),
('PSN040', '2026-10-08 18:45:00', '2026-10-11 03:45:00', 'E-Wallet', 'Diambil', 'Lunas', 59500, '2026-10-10 18:45:00', 'PLG020', 'PGW007', NULL),
('PSN041', '2026-10-10 19:55:00', NULL, 'E-Wallet', 'Selesai', 'DP', 90000, '2026-10-14 19:55:00', 'PLG014', 'PGW001', NULL),
('PSN042', '2026-10-17 10:40:00', '2026-10-22 00:40:00', 'E-Wallet', 'Diambil', 'Lunas', 45000, '2026-10-18 10:40:00', 'PLG016', 'PGW004', 'VCR008'),
('PSN043', '2026-10-18 11:35:00', '2026-10-20 23:35:00', 'QRIS', 'Diambil', 'Lunas', 80000, '2026-10-20 11:35:00', 'PLG004', 'PGW001', NULL),
('PSN044', '2026-10-20 16:20:00', '2026-10-24 05:20:00', 'Tunai', 'Diambil', 'Lunas', 27000, '2026-10-21 16:20:00', 'PLG003', 'PGW001', 'VCR008'),
('PSN045', '2026-10-20 17:10:00', NULL, 'Tunai', 'Selesai', 'DP', 30000, '2026-10-23 17:10:00', 'PLG013', 'PGW007', NULL),
('PSN046', '2026-10-20 17:55:00', '2026-10-26 14:55:00', 'Transfer', 'Diambil', 'Lunas', 215000, '2026-10-24 17:55:00', 'PLG006', 'PGW002', NULL),
('PSN047', '2026-10-23 09:30:00', '2026-10-29 00:30:00', 'QRIS', 'Diambil', 'Lunas', 45000, '2026-10-26 09:30:00', 'PLG004', 'PGW003', NULL),
('PSN048', '2026-10-25 10:45:00', '2026-10-30 02:45:00', 'Tunai', 'Diambil', 'Lunas', 49000, '2026-10-28 10:45:00', 'PLG004', 'PGW004', NULL),
('PSN049', '2026-10-25 18:10:00', '2026-10-30 09:10:00', 'QRIS', 'Diambil', 'Lunas', 72000, '2026-10-27 18:10:00', 'PLG001', 'PGW004', NULL),
('PSN050', '2026-10-27 12:40:00', '2026-10-29 23:40:00', 'E-Wallet', 'Diambil', 'Lunas', 34000, '2026-10-29 12:40:00', 'PLG020', 'PGW006', 'VCR015'),
('PSN051', '2026-10-28 14:30:00', '2026-11-03 03:30:00', 'Tunai', 'Diambil', 'Lunas', 128500, '2026-10-31 14:30:00', 'PLG002', 'PGW003', NULL),
('PSN052', '2026-10-31 20:10:00', '2026-11-06 17:10:00', 'QRIS', 'Diambil', 'Lunas', 75000, '2026-11-02 20:10:00', 'PLG007', 'PGW006', NULL),
('PSN053', '2026-11-01 14:00:00', NULL, 'QRIS', 'Selesai', 'DP', 100000, '2026-11-03 14:00:00', 'PLG010', 'PGW003', NULL),
('PSN054', '2026-11-01 16:15:00', NULL, NULL, 'Selesai', 'Belum Bayar', 102500, '2026-11-02 16:15:00', 'PLG014', 'PGW002', NULL),
('PSN055', '2026-11-06 09:30:00', '2026-11-09 03:30:00', 'QRIS', 'Diambil', 'Lunas', 13500, '2026-11-08 09:30:00', 'PLG004', 'PGW003', 'VCR018'),
('PSN056', '2026-11-08 09:00:00', '2026-11-14 08:00:00', 'E-Wallet', 'Diambil', 'Lunas', 29400, '2026-11-11 09:00:00', 'PLG003', 'PGW001', 'VCR020'),
('PSN057', '2026-11-09 13:50:00', '2026-11-13 08:50:00', 'Tunai', 'Diambil', 'Lunas', 61500, '2026-11-11 13:50:00', 'PLG004', 'PGW006', 'VCR014'),
('PSN058', '2026-11-12 13:00:00', NULL, NULL, 'Dibatalkan', 'Belum Bayar', 9450, NULL, 'PLG009', 'PGW004', 'VCR019'),
('PSN059', '2026-11-13 08:40:00', '2026-11-16 21:40:00', 'Transfer', 'Diambil', 'Lunas', 90000, '2026-11-16 08:40:00', 'PLG016', 'PGW007', NULL),
('PSN060', '2026-11-13 15:25:00', '2026-11-15 20:25:00', 'Transfer', 'Diambil', 'Lunas', 100000, '2026-11-14 15:25:00', 'PLG007', 'PGW002', NULL),
('PSN061', '2026-11-19 18:20:00', NULL, 'E-Wallet', 'Selesai', 'DP', 120000, '2026-11-23 18:20:00', 'PLG010', 'PGW004', NULL),
('PSN062', '2026-11-21 15:25:00', '2026-11-23 03:25:00', 'Transfer', 'Diambil', 'Lunas', 27000, '2026-11-22 15:25:00', 'PLG010', 'PGW004', NULL),
('PSN063', '2026-11-27 09:35:00', NULL, 'Tunai', 'Selesai', 'DP', 31160, '2026-11-30 09:35:00', 'PLG013', 'PGW007', 'VCR014'),
('PSN064', '2026-11-27 15:45:00', '2026-12-04 11:45:00', 'QRIS', 'Diambil', 'Lunas', 60000, '2026-12-01 15:45:00', 'PLG020', 'PGW007', NULL),
('PSN065', '2026-11-28 10:45:00', NULL, 'Transfer', 'Selesai', 'Lunas', 67500, '2026-12-02 10:45:00', 'PLG004', 'PGW003', NULL),
('PSN066', '2026-11-28 16:15:00', '2026-12-04 14:15:00', 'QRIS', 'Diambil', 'Lunas', 120000, '2026-12-02 16:15:00', 'PLG012', 'PGW001', NULL),
('PSN067', '2026-11-28 17:10:00', '2026-12-02 14:10:00', 'E-Wallet', 'Diambil', 'Lunas', 35700, '2026-11-29 17:10:00', 'PLG015', 'PGW006', 'VCR002'),
('PSN068', '2026-11-30 13:35:00', '2026-12-04 07:35:00', 'Tunai', 'Diambil', 'Lunas', 60000, '2026-12-02 13:35:00', 'PLG010', 'PGW004', NULL),
('PSN069', '2026-11-30 14:45:00', NULL, 'QRIS', 'Selesai', 'Lunas', 65875, '2026-12-01 14:45:00', 'PLG002', 'PGW001', 'VCR002'),
('PSN070', '2026-11-30 17:15:00', NULL, 'QRIS', 'Selesai', 'Lunas', 76500, '2026-12-03 17:15:00', 'PLG005', 'PGW002', 'VCR015'),
('PSN071', '2026-12-01 09:40:00', NULL, 'QRIS', 'Selesai', 'Lunas', 135000, '2026-12-02 09:40:00', 'PLG006', 'PGW004', NULL),
('PSN072', '2026-12-01 14:00:00', NULL, 'Tunai', 'Diproses', 'Lunas', 35000, NULL, 'PLG005', 'PGW006', NULL),
('PSN073', '2026-12-01 18:55:00', NULL, NULL, 'Selesai', 'Belum Bayar', 110700, '2026-12-04 18:55:00', 'PLG007', 'PGW002', 'VCR014'),
('PSN074', '2026-12-02 08:35:00', NULL, 'Transfer', 'Selesai', 'DP', 44550, '2026-12-05 08:35:00', 'PLG010', 'PGW002', 'VCR013'),
('PSN075', '2026-12-02 10:00:00', NULL, 'E-Wallet', 'Selesai', 'Lunas', 31500, '2026-12-04 10:00:00', 'PLG001', 'PGW002', NULL),
('PSN076', '2026-12-02 11:50:00', NULL, NULL, 'Selesai', 'Belum Bayar', 21000, '2026-12-03 11:50:00', 'PLG001', 'PGW002', NULL),
('PSN077', '2026-12-02 18:40:00', NULL, 'Tunai', 'Selesai', 'DP', 60000, '2026-12-05 18:40:00', 'PLG005', 'PGW007', NULL),
('PSN078', '2026-12-02 20:50:00', NULL, NULL, 'Selesai', 'Belum Bayar', 26775, '2026-12-04 20:50:00', 'PLG001', 'PGW007', 'VCR010'),
('PSN079', '2026-12-03 11:35:00', NULL, NULL, 'Selesai', 'Belum Bayar', 52500, '2026-12-04 11:35:00', 'PLG001', 'PGW007', NULL),
('PSN080', '2026-12-04 19:50:00', NULL, NULL, 'Diproses', 'Belum Bayar', 51425, NULL, 'PLG010', 'PGW002', 'VCR002');

-- detail_layanan (111 baris)
INSERT INTO detail_layanan (pesanan_id_pesanan, layanan_id_layanan, jumlah, subtotal) VALUES
('PSN001', 'LYN001', 3.00, 21000),
('PSN001', 'LYN007', 3.00, 135000),
('PSN002', 'LYN003', 4.50, 40500),
('PSN002', 'LYN016', 1.00, 10000),
('PSN003', 'LYN007', 2.00, 90000),
('PSN003', 'LYN008', 1.00, 30000),
('PSN004', 'LYN011', 1.00, 40000),
('PSN005', 'LYN004', 1.50, 9000),
('PSN006', 'LYN001', 6.00, 42000),
('PSN006', 'LYN005', 8.00, 64000),
('PSN007', 'LYN003', 2.00, 18000),
('PSN007', 'LYN006', 10.00, 85000),
('PSN008', 'LYN004', 7.00, 42000),
('PSN009', 'LYN003', 3.50, 31500),
('PSN009', 'LYN005', 3.50, 28000),
('PSN010', 'LYN001', 3.50, 24500),
('PSN011', 'LYN010', 2.00, 40000),
('PSN012', 'LYN018', 4.00, 240000),
('PSN013', 'LYN018', 1.00, 60000),
('PSN014', 'LYN003', 4.00, 36000),
('PSN014', 'LYN016', 1.00, 10000),
('PSN015', 'LYN001', 4.00, 28000),
('PSN015', 'LYN007', 3.00, 135000),
('PSN016', 'LYN016', 1.00, 10000),
('PSN017', 'LYN003', 7.00, 63000),
('PSN017', 'LYN016', 3.00, 30000),
('PSN018', 'LYN002', 4.50, 54000),
('PSN018', 'LYN006', 3.50, 29750),
('PSN019', 'LYN017', 1.00, 35000),
('PSN019', 'LYN015', 4.00, 100000),
('PSN020', 'LYN001', 7.00, 49000),
('PSN021', 'LYN017', 4.00, 140000),
('PSN022', 'LYN020', 3.00, 60000),
('PSN023', 'LYN001', 4.00, 28000),
('PSN024', 'LYN003', 8.00, 72000),
('PSN024', 'LYN016', 2.00, 20000),
('PSN025', 'LYN009', 2.00, 30000),
('PSN026', 'LYN012', 3.00, 150000),
('PSN027', 'LYN014', 1.00, 25000),
('PSN028', 'LYN018', 2.00, 120000),
('PSN029', 'LYN001', 5.50, 38500),
('PSN029', 'LYN005', 7.00, 56000),
('PSN030', 'LYN001', 6.00, 42000),
('PSN030', 'LYN006', 6.00, 51000),
('PSN031', 'LYN016', 2.00, 20000),
('PSN032', 'LYN001', 3.00, 21000),
('PSN032', 'LYN007', 2.00, 90000),
('PSN033', 'LYN014', 1.00, 25000),
('PSN034', 'LYN018', 3.00, 180000),
('PSN035', 'LYN011', 2.00, 80000),
('PSN036', 'LYN001', 5.00, 35000),
('PSN036', 'LYN006', 8.00, 68000),
('PSN037', 'LYN008', 2.00, 60000),
('PSN038', 'LYN008', 2.00, 60000),
('PSN039', 'LYN012', 1.00, 50000),
('PSN040', 'LYN003', 5.50, 49500),
('PSN040', 'LYN016', 1.00, 10000),
('PSN041', 'LYN008', 3.00, 90000),
('PSN042', 'LYN012', 1.00, 50000),
('PSN043', 'LYN011', 2.00, 80000),
('PSN044', 'LYN002', 2.50, 30000),
('PSN045', 'LYN009', 2.00, 30000),
('PSN046', 'LYN017', 4.00, 140000),
('PSN046', 'LYN015', 3.00, 75000),
('PSN047', 'LYN007', 1.00, 45000),
('PSN048', 'LYN001', 4.00, 28000),
('PSN048', 'LYN004', 3.50, 21000),
('PSN049', 'LYN003', 8.00, 72000),
('PSN050', 'LYN010', 2.00, 40000),
('PSN051', 'LYN001', 5.50, 38500),
('PSN051', 'LYN007', 2.00, 90000),
('PSN052', 'LYN003', 5.50, 49500),
('PSN052', 'LYN006', 3.00, 25500),
('PSN053', 'LYN015', 4.00, 100000),
('PSN054', 'LYN001', 2.50, 17500),
('PSN054', 'LYN006', 10.00, 85000),
('PSN055', 'LYN004', 2.50, 15000),
('PSN056', 'LYN004', 7.00, 42000),
('PSN057', 'LYN015', 3.00, 75000),
('PSN058', 'LYN001', 1.50, 10500),
('PSN059', 'LYN007', 2.00, 90000),
('PSN060', 'LYN011', 1.00, 40000),
('PSN060', 'LYN013', 4.00, 60000),
('PSN061', 'LYN018', 2.00, 120000),
('PSN062', 'LYN003', 3.00, 27000),
('PSN063', 'LYN003', 2.00, 18000),
('PSN063', 'LYN005', 2.50, 20000),
('PSN064', 'LYN008', 2.00, 60000),
('PSN065', 'LYN003', 2.50, 22500),
('PSN065', 'LYN007', 1.00, 45000),
('PSN066', 'LYN017', 2.00, 70000),
('PSN066', 'LYN015', 2.00, 50000),
('PSN067', 'LYN002', 3.50, 42000),
('PSN068', 'LYN020', 3.00, 60000),
('PSN069', 'LYN003', 5.50, 49500),
('PSN069', 'LYN005', 3.50, 28000),
('PSN070', 'LYN009', 6.00, 90000),
('PSN071', 'LYN011', 3.00, 120000),
('PSN071', 'LYN013', 1.00, 15000),
('PSN072', 'LYN001', 5.00, 35000),
('PSN073', 'LYN007', 1.00, 45000),
('PSN073', 'LYN008', 3.00, 90000),
('PSN074', 'LYN003', 5.50, 49500),
('PSN075', 'LYN003', 3.50, 31500),
('PSN076', 'LYN001', 3.00, 21000),
('PSN077', 'LYN020', 3.00, 60000),
('PSN078', 'LYN003', 3.50, 31500),
('PSN079', 'LYN003', 2.50, 22500),
('PSN079', 'LYN016', 3.00, 30000),
('PSN080', 'LYN003', 4.50, 40500),
('PSN080', 'LYN016', 2.00, 20000);



------- QUERY VITAL--------

-- layanan paling menguntungkan (naufal)

SELECT l.nama_layanan, SUM(d.jumlah * l.harga_dasar) AS estimasi_pendapatan
FROM detail_layanan d
JOIN layanan l ON l.id_layanan = d.layanan_id_layanan
GROUP BY l.nama_layanan
ORDER BY estimasi_pendapatan DESC;

-- pesanan belum diambil lebih dari 7 hari (naufal)

SELECT o.id_pesanan, p.nama, o.tanggal_selesai,
       CURRENT_DATE - o.tanggal_selesai::date AS hari_menunggu
FROM pesanan o
JOIN pelanggan p ON p.id_pelanggan = o.pelanggan_id_pelanggan
WHERE o.tanggal_selesai IS NOT NULL
  AND o.tanggal_diambil IS NULL
  AND CURRENT_DATE - o.tanggal_selesai::date > 7;

-- Beban kerja dan pendapatan per shift (wildan)

SELECT g.Shift, COUNT(o.ID_Pesanan) AS jumlah_pesanan, SUM(o.Total_Biaya) AS total_biaya
FROM Pegawai g
JOIN Pesanan o ON o.Pegawai_ID_Pegawai = g.ID_Pegawai
WHERE g.Status_Kerja = 'Aktif'
GROUP BY g.Shift;

-- Metode pembayaran dominan dan kontribusinya per bulan (wildan)

SELECT TO_CHAR(Tanggal_Masuk, 'YYYY-MM') AS bulan, Metode_Pembayaran,
       COUNT(*) AS jumlah, SUM(Total_Biaya) AS total
FROM Pesanan
GROUP BY bulan, Metode_Pembayaran
ORDER BY bulan, total DESC;

-- Rata-rata durasi pengerjaan per layanan (fatih)

SELECT l.Nama_Layanan,
       COUNT(p.ID_Pesanan) AS Jumlah_Pesanan,
       AVG(p.Tanggal_Selesai - p.Tanggal_Masuk) AS Rata_Rata_Durasi
FROM Layanan l
JOIN Detail_Layanan d ON d.Layanan_ID_Layanan = l.ID_Layanan
JOIN Pesanan p ON p.ID_Pesanan = d.Pesanan_ID_Pesanan
WHERE p.Tanggal_Selesai IS NOT NULL
GROUP BY l.Nama_Layanan
ORDER BY Rata_Rata_Durasi DESC;

-- Pemakaian voucher dan diskon yang diberikan (fatih)

SELECT v.Kode_Voucher, v.Nama_Promo, COUNT(p.ID_Pesanan) AS Jumlah_Pemakaian, SUM(t.Total_Kotor - p.Total_Biaya) AS Total_Diskon
FROM Voucher_Promo v
JOIN Pesanan p ON p.Voucher_Promo_ID_Voucher = v.ID_Voucher
JOIN (SELECT Pesanan_ID_Pesanan, SUM(Subtotal) AS Total_Kotor FROM Detail_Layanan
    GROUP BY Pesanan_ID_Pesanan) t ON t.Pesanan_ID_Pesanan = p.ID_Pesanan
GROUP BY v.Kode_Voucher, v.Nama_Promo
ORDER BY Jumlah_Pemakaian DESC;

-- Cucian yang udah selesai tapi belum lunas (aqil)

SELECT pl.id_pelanggan, pl.nama, pl.no_hp,
       COUNT(*)                                                    AS jml_pesanan_belum_lunas,
       SUM(p.total_biaya)                                          AS total_tagihan,
       MAX(DATE '2026-12-06' - p.tanggal_selesai::date)            AS hari_tertunggak_terlama
FROM pesanan p
JOIN pelanggan pl ON pl.id_pelanggan = p.pelanggan_id_pelanggan
WHERE p.status_pesanan = 'Selesai'
  AND p.status_bayar IN ('Belum Bayar','DP')
GROUP BY pl.id_pelanggan, pl.nama, pl.no_hp
HAVING SUM(p.total_biaya) > 0
ORDER BY total_tagihan DESC;


-- Pelanggan tidak aktif lebih dari 30 hari (aqil)

SELECT pl.id_pelanggan, pl.nama, pl.no_hp,
       COUNT(p.id_pesanan)                                   AS total_pernah_order,
       MAX(p.tanggal_masuk)                                  AS order_terakhir,
       DATE '2026-12-06' - MAX(p.tanggal_masuk)::date        AS hari_tidak_aktif
FROM pelanggan pl
LEFT JOIN pesanan p ON p.pelanggan_id_pelanggan = pl.id_pelanggan
GROUP BY pl.id_pelanggan, pl.nama, pl.no_hp
HAVING MAX(p.tanggal_masuk) IS NULL
    OR DATE '2026-12-06' - MAX(p.tanggal_masuk)::date > 30
ORDER BY hari_tidak_aktif DESC;


-- Total biaya layanan dalam setiap pesanan (mato)

SELECT
    TO_CHAR(p.Tanggal_Masuk, 'Day') AS hari,
    SUM(dl.Jumlah) AS total_layanan,
    SUM(dl.Subtotal) AS total_biaya
FROM Pesanan p
JOIN Detail_Layanan dl
    ON p.ID_Pesanan = dl.Pesanan_ID_Pesanan
GROUP BY TO_CHAR(p.Tanggal_Masuk, 'Day')
ORDER BY total_layanan DESC;

-- Total transaksi berdasarkan status pembayaran (mato)

SELECT
    Status_Bayar,
    COUNT(ID_Pesanan) AS jumlah_pesanan,
    SUM(Total_Biaya) AS total_transaksi
FROM Pesanan
GROUP BY Status_Bayar
ORDER BY total_transaksi DESC;

