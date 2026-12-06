-- DDL

-- 1. voucher_promo

CREATE TABLE voucher_promo (
    id_voucher     CHAR(6)       NOT NULL,
    kode_voucher   VARCHAR(30)   NOT NULL,
    nama_promo     VARCHAR(50)   NOT NULL,
    persen_diskon  DECIMAL(5,2)  NOT NULL DEFAULT 0,
    maks_potongan  DECIMAL(12,2) NOT NULL DEFAULT 0,
    status_aktif   BOOLEAN       NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_voucher_promo PRIMARY KEY (id_voucher),
    CONSTRAINT uq_voucher_kode  UNIQUE (kode_voucher),
    CONSTRAINT ck_voucher_persen CHECK (persen_diskon BETWEEN 0 AND 100),
    CONSTRAINT ck_voucher_maks   CHECK (maks_potongan >= 0)
);


-- 2. pelanggan

CREATE TABLE pelanggan (
    id_pelanggan CHAR(6)      NOT NULL,
    nama         VARCHAR(100) NOT NULL,
    no_hp        VARCHAR(15)  NOT NULL,
    alamat       VARCHAR(100) NULL,
    CONSTRAINT pk_pelanggan PRIMARY KEY (id_pelanggan),
    CONSTRAINT uq_pelanggan_no_hp UNIQUE (no_hp)
);


-- 3. pegawai

CREATE TABLE pegawai (
    id_pegawai   CHAR(6)      NOT NULL,
    nama_pegawai VARCHAR(100) NOT NULL,
    jabatan      VARCHAR(30)  NOT NULL,
    shift        VARCHAR(20)  NOT NULL,
    status_kerja VARCHAR(20)  NOT NULL DEFAULT 'Aktif',
    CONSTRAINT pk_pegawai PRIMARY KEY (id_pegawai),
    CONSTRAINT ck_pegawai_shift  CHECK (shift IN ('Pagi','Siang','Malam')),
    CONSTRAINT ck_pegawai_status CHECK (status_kerja IN ('Aktif','Cuti','Nonaktif'))
);


-- 4. layanan

CREATE TABLE layanan (
    id_layanan    CHAR(6)       NOT NULL,
    nama_layanan  VARCHAR(100)  NOT NULL,
    harga_dasar   DECIMAL(12,2) NOT NULL,
    estimasi_jam  INT           NOT NULL DEFAULT 24,
    CONSTRAINT pk_layanan PRIMARY KEY (id_layanan),
    CONSTRAINT ck_layanan_harga    CHECK (harga_dasar > 0),
    CONSTRAINT ck_layanan_estimasi CHECK (estimasi_jam > 0)
);


-- 5. pesanan  (FK ke pelanggan, pegawai, voucher_promo)

CREATE TABLE pesanan (
    id_pesanan               CHAR(6)       NOT NULL,
    tanggal_masuk            TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tanggal_diambil          TIMESTAMP     DEFAULT NULL,
    metode_pembayaran        VARCHAR(30)   DEFAULT NULL,
    status_pesanan           VARCHAR(20)   NOT NULL DEFAULT 'Diterima',
    status_bayar             VARCHAR(20)   NOT NULL DEFAULT 'Belum Bayar',
    total_biaya              DECIMAL(12,2) NOT NULL DEFAULT 0,
    tanggal_selesai          TIMESTAMP     DEFAULT NULL,
    pelanggan_id_pelanggan   CHAR(6)       NOT NULL,
    pegawai_id_pegawai       CHAR(6)       NOT NULL,
    voucher_promo_id_voucher CHAR(6)       NULL,
    CONSTRAINT pk_pesanan PRIMARY KEY (id_pesanan),
    CONSTRAINT ck_pesanan_status_bayar
        CHECK (status_bayar IN ('Belum Bayar','DP','Lunas')),
    CONSTRAINT ck_pesanan_status_pesanan
        CHECK (status_pesanan IN ('Diterima','Diproses','Selesai','Diambil','Dibatalkan')),
    CONSTRAINT ck_pesanan_metode
        CHECK (metode_pembayaran IS NULL OR metode_pembayaran IN ('Tunai','QRIS','Transfer','E-Wallet')),
    CONSTRAINT ck_pesanan_total   CHECK (total_biaya >= 0),
    CONSTRAINT ck_pesanan_selesai CHECK (tanggal_selesai IS NULL OR tanggal_selesai >= tanggal_masuk),
    CONSTRAINT fk_pesanan_pelanggan FOREIGN KEY (pelanggan_id_pelanggan)
        REFERENCES pelanggan (id_pelanggan) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_pesanan_pegawai FOREIGN KEY (pegawai_id_pegawai)
        REFERENCES pegawai (id_pegawai) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_pesanan_voucher FOREIGN KEY (voucher_promo_id_voucher)
        REFERENCES voucher_promo (id_voucher) ON UPDATE CASCADE ON DELETE CASCADE
);


-- 6. detail_layanan  (tabel hasil relasi many-to-many pesanan <-> layanan)
CREATE TABLE detail_layanan (
    pesanan_id_pesanan  CHAR(6)       NOT NULL,
    layanan_id_layanan  CHAR(6)       NOT NULL,
    subtotal            DECIMAL(12,2) NOT NULL,
    jumlah              DECIMAL(6,2)  NOT NULL DEFAULT 1,
    CONSTRAINT pk_detail_layanan PRIMARY KEY (pesanan_id_pesanan, layanan_id_layanan),
    CONSTRAINT ck_detail_jumlah   CHECK (jumlah > 0),
    CONSTRAINT ck_detail_subtotal CHECK (subtotal >= 0),
    CONSTRAINT fk_detail_pesanan FOREIGN KEY (pesanan_id_pesanan)
        REFERENCES pesanan (id_pesanan) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_detail_layanan FOREIGN KEY (layanan_id_layanan)
        REFERENCES layanan (id_layanan) ON UPDATE CASCADE ON DELETE CASCADE
);


-- DML

INSERT INTO voucher_promo (id_voucher, kode_voucher, nama_promo, persen_diskon, maks_potongan, status_aktif) VALUES
('VCR001','HEMAT10','Hemat 10 Persen',10.00,15000.00,TRUE),
('VCR002','LAUNDRY15','Diskon Laundry 15',15.00,20000.00,TRUE),
('VCR003','NEWUSER20','Pelanggan Baru',20.00,25000.00,TRUE),
('VCR004','PAYDAY25','Promo Gajian',25.00,30000.00,TRUE),
('VCR005','MERDEKA17','Promo Kemerdekaan',17.00,20000.00,FALSE),
('VCR006','NATARU12','Promo Natal Tahun Baru',12.00,25000.00,TRUE),
('VCR007','WEEKEND10','Weekend Bersih',10.00,10000.00,TRUE),
('VCR008','BEDCOVER20','Spesial Bedcover',20.00,30000.00,TRUE),
('VCR009','SEPATU15','Sepatu Kinclong',15.00,15000.00,TRUE),
('VCR010','KILAT10','Express Hemat',10.00,12000.00,TRUE),
('VCR011','LOYAL5','Member Setia',5.00,10000.00,TRUE),
('VCR012','RAMADAN30','Promo Ramadan',30.00,40000.00,FALSE),
('VCR013','HUTSBY','Hari Jadi Surabaya',18.00,20000.00,FALSE),
('VCR014','AKHIRTAHUN','Diskon Akhir Tahun',22.00,35000.00,TRUE),
('VCR015','BLACKFRI','Black Friday Laundry',30.00,50000.00,FALSE),
('VCR016','SINGLES11','Promo 11.11',11.00,15000.00,FALSE),
('VCR017','DESEMBER','Ceria Desember',15.00,20000.00,TRUE),
('VCR018','CUCI50K','Potongan Besar',35.00,50000.00,TRUE),
('VCR019','GRATISONGKIR','Antar Jemput Hemat',8.00,8000.00,TRUE),
('VCR020','MEMBER10','Member Gold',10.00,20000.00,FALSE);

INSERT INTO pelanggan (id_pelanggan, nama, no_hp, alamat) VALUES
('PLG001','Budi Santoso','081234560101','Jl. Ngagel Jaya Selatan No. 12, Surabaya'),
('PLG002','Siti Rahmawati','081234560102','Jl. Darmo Permai Selatan III/8, Surabaya'),
('PLG003','Agus Prasetyo','081234560103','Jl. Rungkut Asri Timur No. 21, Surabaya'),
('PLG004','Dewi Lestari','081234560104','Jl. Gubeng Kertajaya IX No. 5, Surabaya'),
('PLG005','Rizky Ramadhan','081234560105','Jl. Kenjeran No. 310, Surabaya'),
('PLG006','Ayu Anggraini','081234560106','Jl. Manyar Kertoarjo No. 17, Surabaya'),
('PLG007','Hendra Wijaya','081234560107','Jl. Mulyosari Prima Blok C-9, Surabaya'),
('PLG008','Nur Fadilah','081234560108','Jl. Wiyung Indah No. 44, Surabaya'),
('PLG009','Bambang Suharto','081234560109','Jl. Tenggilis Mejoyo No. 3, Surabaya'),
('PLG010','Putri Maharani','081234560110','Jl. Klampis Aji II No. 15, Surabaya'),
('PLG011','Yoga Pratama','081234560111','Jl. Sukolilo Dian Regency B-7, Surabaya'),
('PLG012','Lina Marlina','081234560112','Jl. Pucang Anom No. 28, Surabaya'),
('PLG013','Fajar Nugroho','081234560113','Jl. Gayungsari Barat No. 9, Surabaya'),
('PLG014','Rina Susanti','081234560114','Jl. Ketintang Baru XII No. 6, Surabaya'),
('PLG015','Dimas Kurniawan','081234560115','Jl. Dukuh Kupang Timur No. 33, Surabaya'),
('PLG016','Maya Sari','081234560116','Jl. Raya Kalirungkut No. 101, Surabaya'),
('PLG017','Eko Saputra','081234560117','Jl. Medokan Ayu No. 14, Surabaya'),
('PLG018','Intan Permatasari','081234560118','Jl. Kertajaya Indah Timur No. 2, Surabaya'),
('PLG019','Andi Firmansyah','081234560119','Jl. Barata Jaya XIX No. 11, Surabaya'),
('PLG020','Wulan Handayani','081234560120','Jl. Menur Pumpungan No. 7, Surabaya');

INSERT INTO pegawai (id_pegawai, nama_pegawai, jabatan, shift, status_kerja) VALUES
('PGW001','Slamet Riyadi','Kasir','Pagi','Aktif'),
('PGW002','Ratna Dewi','Kasir','Siang','Aktif'),
('PGW003','Joko Widodo','Kasir','Malam','Aktif'),
('PGW004','Sri Wahyuni','Kasir','Pagi','Aktif'),
('PGW005','Teguh Santoso','Kasir','Siang','Cuti'),
('PGW006','Mega Puspita','Kasir','Malam','Nonaktif'),
('PGW007','Arif Rahman','Operator Cuci','Pagi','Aktif'),
('PGW008','Yanto Hidayat','Operator Cuci','Siang','Aktif'),
('PGW009','Wahyu Setiawan','Operator Cuci','Malam','Aktif'),
('PGW010','Darmi Astuti','Operator Cuci','Pagi','Aktif'),
('PGW011','Nining Handayani','Operator Setrika','Pagi','Aktif'),
('PGW012','Sulastri','Operator Setrika','Siang','Aktif'),
('PGW013','Paijo Kusuma','Operator Setrika','Malam','Cuti'),
('PGW014','Rudi Hartono','Kurir','Pagi','Aktif'),
('PGW015','Anton Wibowo','Kurir','Siang','Aktif'),
('PGW016','Bagus Setyo','Kurir','Siang','Nonaktif'),
('PGW017','Hesti Wulandari','Supervisor','Pagi','Aktif'),
('PGW018','Doni Irawan','Supervisor','Siang','Aktif'),
('PGW019','Citra Kirana','Admin','Pagi','Aktif'),
('PGW020','Ferry Gunawan','Admin','Siang','Aktif');

INSERT INTO layanan (id_layanan, nama_layanan, harga_dasar, estimasi_jam) VALUES
('LYN001','Cuci Kiloan Reguler',7000.00,48),
('LYN002','Cuci Kiloan Express',12000.00,12),
('LYN003','Cuci Setrika Kiloan',9000.00,48),
('LYN004','Setrika Saja Kiloan',6000.00,24),
('LYN005','Dry Cleaning Jas',45000.00,72),
('LYN006','Cuci Bedcover',35000.00,48),
('LYN007','Cuci Selimut',30000.00,48),
('LYN008','Cuci Sepatu',40000.00,72),
('LYN009','Cuci Karpet per m2',15000.00,72),
('LYN010','Cuci Gorden',25000.00,48),
('LYN011','Cuci Boneka',30000.00,48),
('LYN012','Cuci Tas',50000.00,72),
('LYN013','Dry Cleaning Gaun',60000.00,72),
('LYN014','Cuci Jaket',25000.00,36),
('LYN015','Cuci Sprei',20000.00,36),
('LYN016','Cuci Handuk Kiloan',6500.00,24),
('LYN017','Cuci Seragam Sekolah',8000.00,36),
('LYN018','Cuci Kemeja Satuan',10000.00,24),
('LYN019','Cuci Batik',28000.00,48),
('LYN020','Cuci Helm',35000.00,24);

INSERT INTO pesanan (id_pesanan, tanggal_masuk, tanggal_diambil, metode_pembayaran, status_pesanan, status_bayar, total_biaya, tanggal_selesai, pelanggan_id_pelanggan, pegawai_id_pegawai, voucher_promo_id_voucher) VALUES
('PSN001','2026-09-01 14:57:00','2026-09-03 22:23:00','QRIS','Diambil','Lunas',18000.00,'2026-09-02 12:57:00','PLG005','PGW019',NULL),
('PSN002','2026-09-02 17:35:00','2026-09-04 20:07:00','QRIS','Diambil','Lunas',51100.00,'2026-09-04 17:35:00','PLG010','PGW018','VCR012'),
('PSN003','2026-09-03 15:55:00','2026-09-07 01:22:00','Transfer','Diambil','Lunas',38500.00,'2026-09-06 10:55:00','PLG015','PGW020',NULL),
('PSN004','2026-09-08 09:27:00','2026-09-12 08:26:00','E-Wallet','Diambil','Lunas',67500.00,'2026-09-10 20:27:00','PLG015','PGW004','VCR007'),
('PSN005','2026-09-09 16:51:00','2026-09-12 03:33:00','E-Wallet','Diambil','Lunas',25500.00,'2026-09-11 15:51:00','PLG013','PGW005','VCR017'),
('PSN006','2026-09-10 15:25:00','2026-09-12 15:43:00','QRIS','Diambil','Lunas',13200.00,'2026-09-11 12:25:00','PLG011','PGW019','VCR006'),
('PSN007','2026-09-10 16:16:00','2026-09-13 16:16:00','E-Wallet','Diambil','Lunas',56000.00,'2026-09-13 01:16:00','PLG015','PGW006',NULL),
('PSN008','2026-09-10 17:56:00','2026-09-14 22:32:00','E-Wallet','Diambil','Lunas',54000.00,'2026-09-13 01:56:00','PLG007','PGW002','VCR001'),
('PSN009','2026-09-11 14:36:00','2026-09-13 21:26:00','QRIS','Diambil','Lunas',92500.00,'2026-09-13 13:36:00','PLG014','PGW003',NULL),
('PSN010','2026-09-12 15:32:00','2026-09-15 08:49:00','Transfer','Diambil','Lunas',31500.00,'2026-09-14 11:32:00','PLG003','PGW005',NULL),
('PSN011','2026-09-12 16:51:00',NULL,NULL,'Dibatalkan','Belum Bayar',149000.00,NULL,'PLG008','PGW001',NULL),
('PSN012','2026-09-15 08:36:00','2026-09-18 09:14:00','Transfer','Diambil','Lunas',42000.00,'2026-09-17 02:36:00','PLG020','PGW001',NULL),
('PSN013','2026-09-21 11:49:00','2026-09-25 04:41:00','QRIS','Diambil','Lunas',221500.00,'2026-09-24 08:49:00','PLG014','PGW001','VCR017'),
('PSN014','2026-09-23 10:52:00','2026-09-27 17:12:00','Transfer','Diambil','Lunas',67500.00,'2026-09-26 13:52:00','PLG001','PGW019',NULL),
('PSN015','2026-09-24 08:45:00','2026-09-26 23:46:00','QRIS','Diambil','Lunas',114000.00,'2026-09-26 03:45:00','PLG005','PGW006','VCR005'),
('PSN016','2026-09-25 16:56:00','2026-09-28 15:41:00','E-Wallet','Diambil','Lunas',38400.00,'2026-09-26 19:56:00','PLG018','PGW017','VCR008'),
('PSN017','2026-09-29 14:30:00','2026-10-02 03:05:00','Tunai','Diambil','Lunas',140600.00,'2026-10-01 14:30:00','PLG017','PGW005','VCR011'),
('PSN018','2026-09-29 18:06:00','2026-10-02 13:49:00','QRIS','Diambil','Lunas',94500.00,'2026-10-01 22:06:00','PLG005','PGW017','VCR001'),
('PSN019','2026-09-29 19:39:00','2026-10-03 05:30:00','QRIS','Diambil','Lunas',84600.00,'2026-10-01 16:39:00','PLG019','PGW005','VCR007'),
('PSN020','2026-10-01 10:30:00',NULL,NULL,'Dibatalkan','Belum Bayar',45000.00,NULL,'PLG012','PGW019',NULL),
('PSN021','2026-10-01 11:54:00','2026-10-04 23:07:00','E-Wallet','Diambil','Lunas',55250.00,'2026-10-03 11:54:00','PLG019','PGW005','VCR009'),
('PSN022','2026-10-02 09:40:00','2026-10-06 16:04:00','QRIS','Diambil','Lunas',120000.00,'2026-10-04 16:40:00','PLG009','PGW005',NULL),
('PSN023','2026-10-04 19:29:00','2026-10-08 19:41:00','E-Wallet','Diambil','Lunas',36000.00,'2026-10-07 18:29:00','PLG001','PGW020','VCR010'),
('PSN024','2026-10-05 18:30:00',NULL,NULL,'Dibatalkan','Belum Bayar',86700.00,NULL,'PLG011','PGW019','VCR017'),
('PSN025','2026-10-05 19:59:00','2026-10-08 20:03:00','QRIS','Diambil','Lunas',17500.00,'2026-10-07 19:59:00','PLG007','PGW019',NULL),
('PSN026','2026-10-06 16:16:00','2026-10-09 16:40:00','QRIS','Diambil','Lunas',42750.00,'2026-10-09 11:16:00','PLG010','PGW002','VCR011'),
('PSN027','2026-10-07 16:25:00','2026-10-09 17:23:00','Transfer','Diambil','Lunas',10000.00,'2026-10-08 10:25:00','PLG003','PGW002',NULL),
('PSN028','2026-10-07 18:19:00','2026-10-11 02:40:00','QRIS','Diambil','Lunas',98000.00,'2026-10-09 14:19:00','PLG016','PGW017',NULL),
('PSN029','2026-10-09 16:51:00','2026-10-11 13:15:00','Tunai','Diambil','Lunas',46200.00,'2026-10-09 22:51:00','PLG015','PGW020','VCR012'),
('PSN030','2026-10-12 18:32:00','2026-10-15 07:53:00','E-Wallet','Diambil','Lunas',40600.00,'2026-10-14 16:32:00','PLG018','PGW002','VCR015'),
('PSN031','2026-10-12 19:30:00','2026-10-16 14:36:00','Transfer','Diambil','Lunas',108000.00,'2026-10-15 16:30:00','PLG016','PGW019','VCR001'),
('PSN032','2026-10-14 11:18:00',NULL,NULL,'Dibatalkan','Belum Bayar',62000.00,NULL,'PLG018','PGW005',NULL),
('PSN033','2026-10-14 14:27:00','2026-10-17 18:15:00','Tunai','Diambil','Lunas',106800.00,'2026-10-17 14:27:00','PLG004','PGW005','VCR016'),
('PSN034','2026-10-15 12:00:00','2026-10-18 17:12:00','QRIS','Diambil','Lunas',40000.00,'2026-10-16 20:00:00','PLG001','PGW002',NULL),
('PSN035','2026-10-16 08:09:00','2026-10-19 22:42:00','Transfer','Diambil','Lunas',61600.00,'2026-10-18 00:09:00','PLG018','PGW003','VCR006'),
('PSN036','2026-10-18 17:29:00','2026-10-22 10:11:00','QRIS','Diambil','Lunas',29250.00,'2026-10-20 14:29:00','PLG012','PGW006','VCR018'),
('PSN037','2026-10-18 18:56:00','2026-10-21 10:49:00','E-Wallet','Diambil','Lunas',52000.00,'2026-10-20 16:56:00','PLG007','PGW006',NULL),
('PSN038','2026-10-20 16:59:00',NULL,NULL,'Dibatalkan','Belum Bayar',29900.00,NULL,'PLG014','PGW002','VCR019'),
('PSN039','2026-10-21 11:16:00','2026-10-24 22:36:00','QRIS','Diambil','Lunas',155000.00,'2026-10-23 07:16:00','PLG011','PGW006',NULL),
('PSN040','2026-10-21 15:23:00','2026-10-23 22:18:00','QRIS','Diambil','Lunas',35000.00,'2026-10-22 11:23:00','PLG004','PGW020',NULL),
('PSN041','2026-10-23 19:31:00','2026-10-27 07:14:00','E-Wallet','Diambil','Lunas',90000.00,'2026-10-25 18:31:00','PLG011','PGW006','VCR009'),
('PSN042','2026-10-24 15:32:00','2026-10-30 15:08:00','Tunai','Diambil','Lunas',198000.00,'2026-10-28 19:32:00','PLG002','PGW005',NULL),
('PSN043','2026-10-25 14:35:00','2026-10-27 20:23:00','Tunai','Diambil','Lunas',78000.00,'2026-10-27 15:35:00','PLG005','PGW017',NULL),
('PSN044','2026-10-25 15:51:00','2026-10-30 16:17:00','Tunai','Diambil','Lunas',66500.00,'2026-10-28 15:51:00','PLG011','PGW003','VCR012'),
('PSN045','2026-10-26 18:58:00','2026-10-31 03:10:00','E-Wallet','Diambil','Lunas',172500.00,'2026-10-29 17:58:00','PLG003','PGW017',NULL),
('PSN046','2026-10-27 08:53:00','2026-10-29 09:39:00','QRIS','Diambil','Lunas',64750.00,'2026-10-28 04:53:00','PLG012','PGW004',NULL),
('PSN047','2026-10-28 12:20:00','2026-11-01 21:42:00','Transfer','Diambil','Lunas',238000.00,'2026-11-01 15:20:00','PLG020','PGW003',NULL),
('PSN048','2026-10-29 15:58:00',NULL,NULL,'Dibatalkan','Belum Bayar',46800.00,NULL,'PLG005','PGW005','VCR014'),
('PSN049','2026-10-30 09:28:00','2026-11-02 15:36:00','Tunai','Diambil','Lunas',18000.00,'2026-11-01 07:28:00','PLG005','PGW019',NULL),
('PSN050','2026-10-31 19:45:00','2026-11-04 03:05:00','E-Wallet','Diambil','Lunas',45000.00,'2026-11-02 14:45:00','PLG003','PGW018',NULL),
('PSN051','2026-11-02 15:59:00','2026-11-04 17:04:00','Transfer','Diambil','Lunas',90000.00,'2026-11-04 13:59:00','PLG003','PGW019',NULL),
('PSN052','2026-11-02 16:16:00',NULL,NULL,'Dibatalkan','Belum Bayar',174000.00,NULL,'PLG011','PGW003',NULL),
('PSN053','2026-11-03 10:27:00','2026-11-04 11:15:00','Transfer','Diambil','Lunas',18000.00,'2026-11-04 05:27:00','PLG004','PGW006',NULL),
('PSN054','2026-11-06 09:41:00','2026-11-09 03:07:00','Tunai','Diambil','Lunas',145500.00,'2026-11-08 05:41:00','PLG008','PGW020',NULL),
('PSN055','2026-11-06 19:30:00','2026-11-08 15:43:00','QRIS','Diambil','Lunas',30000.00,'2026-11-07 07:30:00','PLG002','PGW019',NULL),
('PSN056','2026-11-08 12:57:00','2026-11-12 07:34:00','Tunai','Diambil','Lunas',24500.00,'2026-11-10 06:57:00','PLG020','PGW019',NULL),
('PSN057','2026-11-09 09:12:00','2026-11-12 09:03:00','Tunai','Diambil','Lunas',81000.00,'2026-11-11 06:12:00','PLG004','PGW017','VCR007'),
('PSN058','2026-11-09 15:23:00','2026-11-12 08:33:00','E-Wallet','Diambil','Lunas',21560.00,'2026-11-11 15:23:00','PLG002','PGW004','VCR006'),
('PSN059','2026-11-10 19:54:00',NULL,NULL,'Dibatalkan','Belum Bayar',80000.00,NULL,'PLG015','PGW019',NULL),
('PSN060','2026-11-11 14:09:00','2026-11-15 07:13:00','QRIS','Diambil','Lunas',54500.00,'2026-11-13 13:09:00','PLG001','PGW005',NULL),
('PSN061','2026-11-12 15:58:00','2026-11-15 23:13:00','QRIS','Diambil','Lunas',47500.00,'2026-11-14 11:58:00','PLG002','PGW019',NULL),
('PSN062','2026-11-13 08:05:00',NULL,NULL,'Dibatalkan','Belum Bayar',51000.00,NULL,'PLG013','PGW019','VCR002'),
('PSN063','2026-11-14 08:28:00','2026-11-17 08:45:00','E-Wallet','Diambil','Lunas',26400.00,'2026-11-16 06:28:00','PLG006','PGW018','VCR006'),
('PSN064','2026-11-15 09:39:00','2026-11-17 22:31:00','E-Wallet','Diambil','Lunas',67500.00,'2026-11-17 05:39:00','PLG005','PGW006',NULL),
('PSN065','2026-11-15 17:34:00','2026-11-18 16:16:00','QRIS','Diambil','Lunas',30000.00,'2026-11-17 12:34:00','PLG017','PGW006',NULL),
('PSN066','2026-11-16 11:15:00','2026-11-20 06:53:00','Transfer','Diambil','Lunas',50000.00,'2026-11-19 10:15:00','PLG019','PGW003',NULL),
('PSN067','2026-11-18 09:39:00','2026-11-22 04:09:00','E-Wallet','Diambil','Lunas',26400.00,'2026-11-20 08:39:00','PLG006','PGW020','VCR006'),
('PSN068','2026-11-19 08:48:00','2026-11-23 01:57:00','QRIS','Diambil','Lunas',116220.00,'2026-11-22 06:48:00','PLG001','PGW018','VCR014'),
('PSN069','2026-11-19 16:17:00','2026-11-23 13:10:00','QRIS','Diambil','Lunas',90500.00,'2026-11-21 13:17:00','PLG015','PGW020',NULL),
('PSN070','2026-11-22 18:22:00','2026-11-25 08:06:00','QRIS','Diambil','Lunas',40500.00,'2026-11-24 17:22:00','PLG013','PGW004',NULL),
('PSN071','2026-11-22 18:48:00','2026-11-26 04:22:00','E-Wallet','Diambil','Lunas',96000.00,'2026-11-24 16:48:00','PLG009','PGW006','VCR018'),
('PSN072','2026-11-23 10:00:00','2026-11-28 18:31:00','Transfer','Diambil','Lunas',158500.00,'2026-11-27 01:00:00','PLG020','PGW005','VCR014'),
('PSN073','2026-11-25 13:42:00','2026-11-28 19:00:00','E-Wallet','Diambil','Lunas',131000.00,'2026-11-27 09:42:00','PLG020','PGW019',NULL),
('PSN074','2026-11-26 15:44:00',NULL,NULL,'Dibatalkan','Belum Bayar',70000.00,NULL,'PLG017','PGW017',NULL),
('PSN075','2026-11-26 17:36:00',NULL,NULL,'Selesai','Belum Bayar',36000.00,'2026-11-28 02:36:00','PLG001','PGW002',NULL),
('PSN076','2026-11-27 19:08:00','2026-11-29 21:13:00','E-Wallet','Diambil','Lunas',68640.00,'2026-11-28 10:08:00','PLG004','PGW004','VCR006'),
('PSN077','2026-11-30 16:14:00',NULL,NULL,'Selesai','Belum Bayar',90000.00,'2026-12-03 13:14:00','PLG010','PGW001',NULL),
('PSN078','2026-12-02 10:38:00','2026-12-04 13:30:00','E-Wallet','Diambil','Lunas',31500.00,'2026-12-04 05:38:00','PLG018','PGW018',NULL),
('PSN079','2026-12-02 15:37:00',NULL,'E-Wallet','Diproses','Lunas',30000.00,NULL,'PLG018','PGW017',NULL),
('PSN080','2026-12-05 19:32:00',NULL,NULL,'Diproses','Belum Bayar',87500.00,NULL,'PLG004','PGW001',NULL);

INSERT INTO detail_layanan (pesanan_id_pesanan, layanan_id_layanan, subtotal, jumlah) VALUES
('PSN001','LYN004',18000.00,3.00),
('PSN002','LYN003',45000.00,5.00),
('PSN002','LYN019',28000.00,1.00),
('PSN003','LYN001',38500.00,5.50),
('PSN004','LYN014',75000.00,3.00),
('PSN005','LYN011',30000.00,1.00),
('PSN006','LYN004',15000.00,2.50),
('PSN007','LYN001',56000.00,8.00),
('PSN008','LYN015',60000.00,3.00),
('PSN009','LYN003',67500.00,7.50),
('PSN009','LYN014',25000.00,1.00),
('PSN010','LYN001',31500.00,4.50),
('PSN011','LYN001',56000.00,8.00),
('PSN011','LYN002',48000.00,4.00),
('PSN011','LYN003',45000.00,5.00),
('PSN012','LYN001',42000.00,6.00),
('PSN013','LYN002',84000.00,7.00),
('PSN013','LYN003',22500.00,2.50),
('PSN013','LYN005',135000.00,3.00),
('PSN014','LYN003',67500.00,7.50),
('PSN015','LYN001',21000.00,3.00),
('PSN015','LYN002',78000.00,6.50),
('PSN015','LYN020',35000.00,1.00),
('PSN016','LYN004',48000.00,8.00),
('PSN017','LYN001',42000.00,6.00),
('PSN017','LYN002',66000.00,5.50),
('PSN017','LYN015',40000.00,2.00),
('PSN018','LYN006',105000.00,3.00),
('PSN019','LYN003',54000.00,6.00),
('PSN019','LYN015',40000.00,2.00),
('PSN020','LYN009',45000.00,3.00),
('PSN021','LYN010',25000.00,1.00),
('PSN021','LYN015',40000.00,2.00),
('PSN022','LYN004',36000.00,6.00),
('PSN022','LYN019',84000.00,3.00),
('PSN023','LYN008',40000.00,1.00),
('PSN024','LYN003',72000.00,8.00),
('PSN024','LYN018',30000.00,3.00),
('PSN025','LYN001',17500.00,2.50),
('PSN026','LYN009',45000.00,3.00),
('PSN027','LYN018',10000.00,1.00),
('PSN028','LYN001',28000.00,4.00),
('PSN028','LYN006',70000.00,2.00),
('PSN029','LYN002',66000.00,5.50),
('PSN030','LYN001',17500.00,2.50),
('PSN030','LYN003',40500.00,4.50),
('PSN031','LYN008',120000.00,3.00),
('PSN032','LYN004',12000.00,2.00),
('PSN032','LYN010',50000.00,2.00),
('PSN033','LYN008',120000.00,3.00),
('PSN034','LYN015',40000.00,2.00),
('PSN035','LYN020',70000.00,2.00),
('PSN036','LYN003',45000.00,5.00),
('PSN037','LYN003',36000.00,4.00),
('PSN037','LYN017',16000.00,2.00),
('PSN038','LYN016',32500.00,5.00),
('PSN039','LYN006',105000.00,3.00),
('PSN039','LYN010',50000.00,2.00),
('PSN040','LYN020',35000.00,1.00),
('PSN041','LYN001',42000.00,6.00),
('PSN041','LYN003',27000.00,3.00),
('PSN041','LYN004',36000.00,6.00),
('PSN042','LYN004',18000.00,3.00),
('PSN042','LYN007',90000.00,3.00),
('PSN042','LYN009',90000.00,6.00),
('PSN043','LYN002',48000.00,4.00),
('PSN043','LYN018',30000.00,3.00),
('PSN044','LYN006',35000.00,1.00),
('PSN044','LYN007',60000.00,2.00),
('PSN045','LYN001',52500.00,7.50),
('PSN045','LYN008',120000.00,3.00),
('PSN046','LYN002',42000.00,3.50),
('PSN046','LYN016',22750.00,3.50),
('PSN047','LYN005',135000.00,3.00),
('PSN047','LYN009',75000.00,5.00),
('PSN047','LYN019',28000.00,1.00),
('PSN048','LYN002',60000.00,5.00),
('PSN049','LYN003',18000.00,2.00),
('PSN050','LYN003',45000.00,5.00),
('PSN051','LYN007',90000.00,3.00),
('PSN052','LYN004',39000.00,6.50),
('PSN052','LYN007',60000.00,2.00),
('PSN052','LYN010',75000.00,3.00),
('PSN053','LYN004',18000.00,3.00),
('PSN054','LYN003',40500.00,4.50),
('PSN054','LYN006',105000.00,3.00),
('PSN055','LYN002',30000.00,2.50),
('PSN056','LYN001',24500.00,3.50),
('PSN057','LYN007',90000.00,3.00),
('PSN058','LYN001',24500.00,3.50),
('PSN059','LYN009',30000.00,2.00),
('PSN059','LYN014',50000.00,2.00),
('PSN060','LYN001',24500.00,3.50),
('PSN060','LYN018',30000.00,3.00),
('PSN061','LYN001',17500.00,2.50),
('PSN061','LYN018',30000.00,3.00),
('PSN062','LYN007',60000.00,2.00),
('PSN063','LYN011',30000.00,1.00),
('PSN064','LYN003',67500.00,7.50),
('PSN065','LYN007',30000.00,1.00),
('PSN066','LYN012',50000.00,1.00),
('PSN067','LYN007',30000.00,1.00),
('PSN068','LYN001',14000.00,2.00),
('PSN068','LYN006',105000.00,3.00),
('PSN068','LYN018',30000.00,3.00),
('PSN069','LYN001',38500.00,5.50),
('PSN069','LYN016',52000.00,8.00),
('PSN070','LYN003',40500.00,4.50),
('PSN071','LYN001',35000.00,5.00),
('PSN071','LYN002',36000.00,3.00),
('PSN071','LYN010',75000.00,3.00),
('PSN072','LYN002',90000.00,7.50),
('PSN072','LYN003',58500.00,6.50),
('PSN072','LYN005',45000.00,1.00),
('PSN073','LYN006',105000.00,3.00),
('PSN073','LYN016',26000.00,4.00),
('PSN074','LYN020',70000.00,2.00),
('PSN075','LYN017',36000.00,4.50),
('PSN076','LYN002',78000.00,6.50),
('PSN077','LYN005',90000.00,2.00),
('PSN078','LYN001',31500.00,4.50),
('PSN079','LYN002',30000.00,2.50),
('PSN080','LYN001',17500.00,2.50),
('PSN080','LYN006',70000.00,2.00);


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

-- Ketepatan waktu pesanan (fatih)

SELECT p.ID_Pesanan, p.Tanggal_Masuk, p.Tanggal_Selesai, p.Tanggal_Masuk + MAX(l.Estimasi_Jam) * INTERVAL '1 hour' AS Estimasi_Selesai
FROM Pesanan p
JOIN Detail_Layanan d ON d.Pesanan_ID_Pesanan = p.ID_Pesanan
JOIN Layanan l ON l.ID_Layanan = d.Layanan_ID_Layanan
WHERE p.Tanggal_Selesai IS NOT NULL
GROUP BY p.ID_Pesanan, p.Tanggal_Masuk, p.Tanggal_Selesai
HAVING p.Tanggal_Selesai > p.Tanggal_Masuk + MAX(l.Estimasi_Jam) * INTERVAL '1 hour';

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

