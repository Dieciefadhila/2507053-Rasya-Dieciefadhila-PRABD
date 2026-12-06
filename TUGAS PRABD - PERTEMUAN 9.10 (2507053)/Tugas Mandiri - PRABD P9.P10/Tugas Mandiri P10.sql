SELECT current_database() AS nama_database, current_user AS pengguna;

SELECT
  (SELECT COUNT(*) FROM branch)            AS total_cabang,
  (SELECT COUNT(*) FROM property_for_rent) AS total_properti,
  (SELECT COUNT(*) FROM lease)             AS total_transaksi;

CREATE OR REPLACE VIEW v_laporan_properti AS
SELECT
  p.property_no,
  b.branch_no,
  b.city AS kota_cabang,
  p.type,
  COUNT(l.lease_no)  AS jumlah_sewa,
  SUM(l.rent_paid)   AS total_pendapatan,
  MIN(l.rent_start)  AS sewa_pertama,
  MAX(l.rent_start)  AS sewa_terakhir
FROM branch b
JOIN property_for_rent p ON p.branch_no   = b.branch_no
JOIN lease l             ON l.property_no = p.property_no
GROUP BY p.property_no, b.branch_no, b.city, p.type;

DROP INDEX IF EXISTS idx_lease_property_no;
DROP INDEX IF EXISTS idx_property_branch_type;

ANALYZE branch;
ANALYZE property_for_rent;
ANALYZE lease;

SELECT tablename, indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'public' AND tablename IN ('branch','property_for_rent','lease')
ORDER BY tablename, indexname;

EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
SELECT *
FROM v_laporan_properti
WHERE property_no = 'P0005';

EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
SELECT *
FROM v_laporan_properti
WHERE property_no = 'P0005';

DROP TABLE IF EXISTS bukti_hasil_sebelum_mandiri;
CREATE TABLE bukti_hasil_sebelum_mandiri AS
SELECT * FROM v_laporan_properti;

SELECT * FROM v_laporan_properti WHERE property_no = 'P0005';

SELECT tablename, attname, n_distinct, correlation
FROM pg_stats
WHERE schemaname = 'public' AND tablename = 'lease' AND attname = 'property_no';

-- Jumlah baris lease untuk properti yang dicari vs total
SELECT
  COUNT(*) FILTER (WHERE property_no = 'P0005') AS baris_dicari,
  COUNT(*)                                      AS baris_total,
  ROUND(100.0 * COUNT(*) FILTER (WHERE property_no = 'P0005') / COUNT(*), 3) AS persen_dicari
FROM lease;

CREATE INDEX idx_lease_property_no ON lease(property_no);
ANALYZE lease;

SELECT
  pg_size_pretty(pg_relation_size('idx_lease_property_no')) AS ukuran_indeks,
  pg_size_pretty(pg_relation_size('lease'))                 AS ukuran_tabel_lease;

EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
SELECT *
FROM v_laporan_properti
WHERE property_no = 'P0005';

EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
SELECT *
FROM v_laporan_properti
WHERE property_no = 'P0005';

SELECT
  CASE WHEN
    (SELECT COUNT(*) FROM (SELECT * FROM bukti_hasil_sebelum_mandiri
                           EXCEPT SELECT * FROM v_laporan_properti) a) = 0
    AND
    (SELECT COUNT(*) FROM (SELECT * FROM v_laporan_properti
                           EXCEPT SELECT * FROM bukti_hasil_sebelum_mandiri) b) = 0
  THEN 'VALID - hasil sebelum dan sesudah SAMA'
  ELSE 'TIDAK VALID - hasil berbeda'
  END AS validitas_hasil,
  (SELECT COUNT(*) FROM bukti_hasil_sebelum_mandiri) AS baris_sebelum,
  (SELECT COUNT(*) FROM v_laporan_properti)          AS baris_sesudah;

SELECT * FROM v_laporan_properti WHERE property_no = 'P0005';

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM v_laporan_properti WHERE kota_cabang = 'London';