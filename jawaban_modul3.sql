
-- 1
SELECT nrp, nama_mahasiswa, nama_prodi, ipk FROM mahasiswa m
JOIN program_studi p ON m.id_prodi = p.id_prodi
WHERE nama_prodi = 'Teknik Informatika' AND ipk > 3.5
ORDER BY ipk DESC;

-- 2
SELECT id_kompetisi, nama_kompetisi, kuota_tim, tanggal_mulai FROM kompetisi
WHERE kategori = 'Software' AND status_kompetisi = 'Dibuka'
ORDER BY tanggal_mulai ASC, nama_kompetisi ASC;

-- 3
SELECT nama_tim, nama_kompetisi, waktu_presentasi, lokasi FROM kompetisi k
JOIN tim t ON t.id_kompetisi = k.id_kompetisi 
JOIN jadwal_presentasi j ON j.id_tim = t.id_tim
WHERE waktu_presentasi >= '2026-11-01 00:00:00' AND
	waktu_presentasi < '2026-12-01 00:00:00' AND
	lokasi LIKE 'Auditorium%'
ORDER BY waktu_presentasi ASC;

-- 4
SELECT id_pendaftaran, nama_tim, nama_kompetisi, waktu_daftar FROM pendaftaran p
JOIN tim t ON p.id_tim = t.id_tim
JOIN kompetisi k ON t.id_kompetisi = k.id_kompetisi
WHERE status_pendaftaran = 'Diterima' AND
	waktu_daftar >= '2026-11-01 00:00:00' AND
	waktu_daftar < '2026-11-08 00:00:00'
ORDER BY p.waktu_daftar ASC;

-- 5
SELECT k.nama_kompetisi, k.kuota_tim,
       COUNT(DISTINCT p.id_tim) AS jumlah_tim_diterima
FROM kompetisi k
LEFT JOIN tim t ON t.id_kompetisi = k.id_kompetisi
LEFT JOIN pendaftaran p ON p.id_tim = t.id_tim
                       AND p.status_pendaftaran = 'Diterima'
GROUP BY k.id_kompetisi, k.nama_kompetisi, k.kuota_tim
ORDER BY jumlah_tim_diterima DESC, k.nama_kompetisi ASC;

-- 6
SELECT nama_sponsor, COUNT(DISTINCT id_kompetisi) AS jumlah_kompetisi_didanai, SUM(nominal) AS total_pendanaan FROM sponsor s
JOIN pendanaan p ON p.id_sponsor = s.id_sponsor
JOIN kompetisi k ON p.id_kompetisi = k.id_kompetisi
GROUP BY s.id_sponsor
HAVING SUM(nominal) > 20000000
ORDER BY total_pendanaan DESC;

-- 7
SELECT nrp, nama_mahasiswa, nama_prodi, ipk FROM mahasiswa m
JOIN program_studi p ON m.id_prodi = p.id_prodi
WHERE .ipk > (SELECT AVG(ipk) FROM mahasiswa)
ORDER BY ipk DESC, nama_mahasiswa ASC;

-- 8
SELECT t.nama_tim, k.nama_kompetisi, p.waktu_daftar
FROM pendaftaran p
JOIN tim t ON p.id_tim = t.id_tim
JOIN kompetisi k ON t.id_kompetisi = k.id_kompetisi
WHERE p.status_pendaftaran = 'Diterima'
  AND p.waktu_daftar < ALL (
      SELECT p2.waktu_daftar
      FROM pendaftaran p2
      JOIN tim t2 ON p2.id_tim = t2.id_tim
      JOIN kompetisi k2 ON t2.id_kompetisi = k2.id_kompetisi
      WHERE k2.kategori = 'Hardware'
  )
ORDER BY p.waktu_daftar ASC;

-- 9
SELECT m.nrp, m.nama_mahasiswa
FROM mahasiswa m
JOIN program_studi p ON m.id_prodi = p.id_prodi
WHERE p.nama_prodi = 'Teknik Informatika'
  AND m.nrp NOT IN (
      SELECT a.nrp
      FROM anggota_tim a
      JOIN pendaftaran pd ON a.id_tim = pd.id_tim
      WHERE pd.status_pendaftaran = 'Diterima'
  )
ORDER BY m.nrp ASC;

-- 10
SELECT k.nama_kompetisi, k.kategori, SUM(pd.nominal) AS total_pendanaan
FROM kompetisi k
JOIN pendanaan pd ON k.id_kompetisi = pd.id_kompetisi
WHERE k.id_kompetisi IN (
    SELECT t.id_kompetisi
    FROM tim t
    JOIN pendaftaran p ON t.id_tim = p.id_tim
    WHERE p.status_pendaftaran = 'Diterima'
    GROUP BY t.id_kompetisi
    HAVING COUNT(DISTINCT t.id_tim) >= 2
)
GROUP BY k.id_kompetisi, k.nama_kompetisi, k.kategori
HAVING SUM(pd.nominal) > (SELECT AVG(nominal) FROM pendanaan)
ORDER BY total_pendanaan DESC;
