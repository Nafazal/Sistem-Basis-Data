WITH total_komp AS (
    SELECT c.id, c.nama, SUM(s.nominal_sponsor) AS total
    FROM its_sport_competition c
    JOIN its_sponsor s ON s.its_sport_competition_id = c.id
    GROUP BY c.id, c.nama
),
terendah AS (
    SELECT nama FROM total_komp
    ORDER BY total ASC, nama ASC
    LIMIT 1
),
belum_didanai AS (
    SELECT c.nama
    FROM its_sport_competition c
    WHERE NOT EXISTS (
        SELECT 1 FROM its_sponsor s WHERE s.its_sport_competition_id = c.id
    )
    ORDER BY c.tgl_mulai ASC, c.nama ASC
    LIMIT 1
)
SELECT sp.id AS id_sponsor,
       sp.nama_pic AS nama_pic_sponsor,
       CASE
           WHEN EXISTS (SELECT 1 FROM its_sponsor s WHERE s.sponsor_id = sp.id)
               THEN (SELECT nama FROM terendah)
           ELSE COALESCE((SELECT nama FROM belum_didanai), 'Tidak ada kompetisi')
       END AS rekomendasi_kompetisi
FROM sponsor sp
ORDER BY sp.id;