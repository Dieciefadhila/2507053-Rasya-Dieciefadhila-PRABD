SELECT
    current_database() AS nama_database,
    current_user AS pengguna,
    version() AS versi_postgresql;

SELECT
    (SELECT COUNT(*) FROM branch) AS total_cabang,
    (SELECT COUNT(*) FROM property_for_rent) AS total_properti,
    (SELECT COUNT(*) FROM lease) AS total_transaksi;

ANALYZE branch;
ANALYZE property_for_rent;
ANALYZE lease;

EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
SELECT *
FROM v_rekap_cabang
WHERE city = 'London';

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM v_rekap_cabang WHERE city = 'London';
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM v_rekap_cabang WHERE city = 'London';
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM v_rekap_cabang WHERE city = 'London';

SELECT *
FROM v_rekap_cabang
WHERE city = 'London'
ORDER BY branch_no, type;

SELECT
    relname AS tabel,
    n_live_tup AS perkiraan_baris_hidup,
    last_analyze,
    last_autoanalyze
FROM pg_stat_user_tables
WHERE relname IN ('branch', 'property_for_rent', 'lease')
ORDER BY relname;

SELECT
    COUNT(*) AS transaksi_london,
    (SELECT COUNT(*) FROM lease) AS total_transaksi,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM lease), 2) AS persen_dibaca
FROM lease l
JOIN property_for_rent p ON p.property_no = l.property_no
JOIN branch b ON b.branch_no = p.branch_no
WHERE b.city = 'London';

SELECT
    (SELECT COUNT(*) FROM lease) AS baris_lease_dibaca,
    (SELECT COUNT(*) FROM v_rekap_cabang WHERE city = 'London') AS baris_hasil_akhir;

SELECT COUNT(*) AS total_baris_rekap_semua_kota
FROM v_rekap_cabang;

CREATE MATERIALIZED VIEW IF NOT EXISTS mv_rekap_cabang AS
SELECT
    b.branch_no,
    b.city,
    p.type,
    COUNT(l.lease_no) AS total_transaksi,
    SUM(l.rent_paid) AS total_pendapatan
FROM branch b
JOIN property_for_rent p
    ON b.branch_no = p.branch_no
JOIN lease l
    ON p.property_no = l.property_no
GROUP BY
    b.branch_no,
    b.city,
    p.type;

REFRESH MATERIALIZED VIEW mv_rekap_cabang;
SELECT
    pg_size_pretty(pg_total_relation_size('mv_rekap_cabang')) AS ukuran_mv,
    pg_size_pretty(pg_total_relation_size('lease')) AS ukuran_tabel_lease;

EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
SELECT *
FROM mv_rekap_cabang
WHERE city = 'London';

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM mv_rekap_cabang WHERE city = 'London';
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM mv_rekap_cabang WHERE city = 'London';
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM mv_rekap_cabang WHERE city = 'London';

SELECT *
FROM v_rekap_cabang
WHERE city = 'London'
ORDER BY branch_no, type;

SELECT *
FROM mv_rekap_cabang
WHERE city = 'London'
ORDER BY branch_no, type;

(
    SELECT *
    FROM v_rekap_cabang
    WHERE city = 'London'
    EXCEPT ALL
    SELECT *
    FROM mv_rekap_cabang
    WHERE city = 'London'
)
UNION ALL
(
    SELECT *
    FROM mv_rekap_cabang
    WHERE city = 'London'
    EXCEPT ALL
    SELECT *
    FROM v_rekap_cabang
    WHERE city = 'London'
);

(
    SELECT * FROM v_rekap_cabang
    EXCEPT ALL
    SELECT * FROM mv_rekap_cabang
)
UNION ALL
(
    SELECT * FROM mv_rekap_cabang
    EXCEPT ALL
    SELECT * FROM v_rekap_cabang
);

INSERT INTO lease (property_no, payment_method, rent_paid, rent_start, rent_finish)
VALUES ('P0005', 'UJI_TMP', 500.00, CURRENT_DATE, CURRENT_DATE + 365);

SELECT 'view' AS sumber, *
FROM v_rekap_cabang
WHERE city = 'London'
ORDER BY branch_no, type;

SELECT 'mv_sebelum_refresh' AS sumber, *
FROM mv_rekap_cabang
WHERE city = 'London'
ORDER BY branch_no, type;

REFRESH MATERIALIZED VIEW mv_rekap_cabang;
SELECT 'mv_setelah_refresh' AS sumber, *
FROM mv_rekap_cabang
WHERE city = 'London'
ORDER BY branch_no, type;

DELETE FROM lease WHERE payment_method = 'UJI_TMP';
REFRESH MATERIALIZED VIEW mv_rekap_cabang;
ANALYZE lease;

SELECT
    (SELECT COUNT(*) FROM branch) AS total_cabang,
    (SELECT COUNT(*) FROM property_for_rent) AS total_properti,
    (SELECT COUNT(*) FROM lease) AS total_transaksi;
