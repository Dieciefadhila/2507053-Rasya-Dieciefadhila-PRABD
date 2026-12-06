SELECT current_database() AS nama_database, current_user AS pengguna, version() AS versi_postgresql;

SELECT 'branch' AS objek, to_regclass('public.branch') IS NOT NULL AS tersedia
UNION ALL SELECT 'property_for_rent', to_regclass('public.property_for_rent') IS NOT NULL
UNION ALL SELECT 'lease', to_regclass('public.lease') IS NOT NULL
UNION ALL SELECT 'v_rekap_cabang', to_regclass('public.v_rekap_cabang') IS NOT NULL
UNION ALL SELECT 'mv_rekap_cabang', to_regclass('public.mv_rekap_cabang') IS NOT NULL;

SELECT
  (SELECT COUNT(*) FROM branch)            AS total_cabang,
  (SELECT COUNT(*) FROM property_for_rent) AS total_properti,
  (SELECT COUNT(*) FROM lease)             AS total_transaksi;

DROP INDEX IF EXISTS idx_lease_property_no;
DROP INDEX IF EXISTS idx_property_branch_type;
DROP INDEX IF EXISTS idx_branch_city;

ANALYZE branch;
ANALYZE property_for_rent;
ANALYZE lease;

SELECT tablename, indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'public' AND tablename IN ('branch','property_for_rent','lease')
ORDER BY tablename, indexname;

EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
SELECT *
FROM v_rekap_cabang
WHERE city = 'London';

EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
SELECT *
FROM v_rekap_cabang
WHERE city = 'London';

DROP TABLE IF EXISTS bukti_hasil_sebelum_terstruktur;
CREATE TABLE bukti_hasil_sebelum_terstruktur AS
SELECT * FROM v_rekap_cabang WHERE city = 'London';

SELECT * FROM bukti_hasil_sebelum_terstruktur ORDER BY branch_no, type;

SELECT
  COUNT(*)                                          AS lease_total,
  COUNT(*) FILTER (WHERE b.city = 'London')         AS lease_london,
  ROUND(100.0 * COUNT(*) FILTER (WHERE b.city = 'London') / COUNT(*), 1) AS persen_london
FROM lease l
JOIN property_for_rent p ON p.property_no = l.property_no
JOIN branch b            ON b.branch_no   = p.branch_no;

SELECT relname, reltuples::bigint AS perkiraan_baris, relpages AS jumlah_halaman_8kb
FROM pg_class
WHERE relname IN ('branch','property_for_rent','lease')
ORDER BY relname;

SELECT relname, n_live_tup, last_analyze, last_autoanalyze
FROM pg_stat_user_tables
WHERE relname IN ('branch','property_for_rent','lease')
ORDER BY relname;

CREATE INDEX idx_lease_property_no ON lease(property_no);
ANALYZE lease;

EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
SELECT *
FROM v_rekap_cabang
WHERE city = 'London';

DROP INDEX IF EXISTS idx_lease_property_no;
ANALYZE lease;

REFRESH MATERIALIZED VIEW mv_rekap_cabang;
ANALYZE mv_rekap_cabang;

SELECT matviewname, definition
FROM pg_matviews
WHERE matviewname = 'mv_rekap_cabang';

SELECT
  pg_size_pretty(pg_total_relation_size('mv_rekap_cabang')) AS ukuran_mv,
  pg_size_pretty(pg_total_relation_size('lease'))           AS ukuran_tabel_lease;

EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
SELECT *
FROM mv_rekap_cabang
WHERE city = 'London';

EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
SELECT *
FROM mv_rekap_cabang
WHERE city = 'London';

SELECT * FROM bukti_hasil_sebelum_terstruktur
EXCEPT
SELECT * FROM mv_rekap_cabang WHERE city = 'London';

SELECT * FROM mv_rekap_cabang WHERE city = 'London'
EXCEPT
SELECT * FROM bukti_hasil_sebelum_terstruktur;

SELECT
  CASE WHEN
    (SELECT COUNT(*) FROM (SELECT * FROM bukti_hasil_sebelum_terstruktur
                           EXCEPT SELECT * FROM mv_rekap_cabang WHERE city = 'London') a) = 0
    AND
    (SELECT COUNT(*) FROM (SELECT * FROM mv_rekap_cabang WHERE city = 'London'
                           EXCEPT SELECT * FROM bukti_hasil_sebelum_terstruktur) b) = 0
  THEN 'VALID - hasil sebelum dan sesudah SAMA'
  ELSE 'TIDAK VALID - hasil berbeda, periksa data/refresh'
  END AS validitas_hasil;

INSERT INTO lease (property_no, payment_method, rent_paid, rent_start, rent_finish)
VALUES ('P0005', 'Transfer', 777777, CURRENT_DATE, CURRENT_DATE + 365);

SELECT 'Standard View' AS sumber, branch_no, type, total_transaksi, total_pendapatan
FROM v_rekap_cabang WHERE branch_no = 'B001' AND type = 'House'
UNION ALL
SELECT 'Materialized View (belum refresh)', branch_no, type, total_transaksi, total_pendapatan
FROM mv_rekap_cabang WHERE branch_no = 'B001' AND type = 'House';

REFRESH MATERIALIZED VIEW mv_rekap_cabang;

SELECT 'Standard View' AS sumber, branch_no, type, total_transaksi, total_pendapatan
FROM v_rekap_cabang WHERE branch_no = 'B001' AND type = 'House'
UNION ALL
SELECT 'Materialized View (sudah refresh)', branch_no, type, total_transaksi, total_pendapatan
FROM mv_rekap_cabang WHERE branch_no = 'B001' AND type = 'House';

DELETE FROM lease WHERE property_no = 'P0005' AND rent_paid = 777777;
REFRESH MATERIALIZED VIEW mv_rekap_cabang;
ANALYZE lease;