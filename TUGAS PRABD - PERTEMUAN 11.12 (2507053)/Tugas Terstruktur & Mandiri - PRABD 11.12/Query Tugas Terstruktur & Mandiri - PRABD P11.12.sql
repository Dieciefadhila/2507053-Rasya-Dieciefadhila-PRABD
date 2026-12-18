SELECT version();

SELECT current_database() AS nama_database,
       current_user       AS pengguna,
       now()              AS waktu_eksekusi;

SELECT name AS parameter, setting AS nilai, unit AS satuan
FROM pg_settings
WHERE name IN ('shared_buffers', 'work_mem', 'effective_cache_size',
               'random_page_cost', 'seq_page_cost',
               'default_statistics_target', 'max_parallel_workers_per_gather')
ORDER BY name;

DROP TABLE IF EXISTS mahasiswa;

CREATE TABLE mahasiswa (
  nim           VARCHAR(15)  PRIMARY KEY,
  nama          VARCHAR(100) NOT NULL,
  program_studi VARCHAR(60)  NOT NULL,
  angkatan      INTEGER      NOT NULL,
  kota          VARCHAR(60)
);

INSERT INTO mahasiswa(nim, nama, program_studi, angkatan, kota)
VALUES
('MHS0001','Andi','Sistem Informasi',2023,'Garut'),
('MHS0002','Budi','Informatika',2022,'Bandung'),
('MHS0003','Citra','Sistem Informasi',2023,'Garut'),
('MHS0004','Dewi','Manajemen Informatika',2021,'Tasikmalaya'),
('MHS0005','Eka','Informatika',2022,'Garut');

SELECT setseed(0.2026);

INSERT INTO mahasiswa(nim, nama, program_studi, angkatan, kota)
SELECT 'MHS' || CASE WHEN g < 10000 THEN lpad(g::text, 4, '0') ELSE g::text END,
       'Mahasiswa ' || g,
       (ARRAY['Sistem Informasi','Informatika','Manajemen Informatika',
              'Teknik Komputer','Bisnis Digital','Teknik Industri','Akuntansi',
              'Desain Komunikasi Visual','Manajemen','Teknik Elektro']
       )[1 + floor(random() * 10)::int],
       2016 + floor(random() * 10)::int,
       (ARRAY['Garut','Bandung','Tasikmalaya','Cianjur',
              'Sumedang','Jakarta','Bogor','Ciamis']
       )[1 + floor(random() * 8)::int]
FROM generate_series(6, 10000) AS g;

SELECT COUNT(*) AS jumlah_baris FROM mahasiswa;

SELECT COUNT(*) AS total_baris,
       COUNT(*) FILTER (WHERE program_studi = 'Sistem Informasi' AND angkatan = 2023) AS baris_cocok,
       ROUND(100.0 * COUNT(*) FILTER (WHERE program_studi = 'Sistem Informasi' AND angkatan = 2023)
             / COUNT(*), 2) AS selektivitas_persen,
       COUNT(DISTINCT program_studi) AS jumlah_prodi,
       COUNT(DISTINCT angkatan)      AS jumlah_angkatan
FROM mahasiswa;

SELECT program_studi, COUNT(*) AS jumlah
FROM mahasiswa
GROUP BY program_studi
ORDER BY jumlah DESC;

ANALYZE mahasiswa;

EXPLAIN (ANALYZE, BUFFERS)
SELECT nim, nama
FROM mahasiswa
WHERE program_studi = 'Sistem Informasi'
  AND angkatan = 2023;

EXPLAIN (ANALYZE, BUFFERS)
SELECT nim, nama
FROM mahasiswa
WHERE program_studi = 'Sistem Informasi'
  AND angkatan = 2023;

EXPLAIN (ANALYZE, BUFFERS)
SELECT nim, nama
FROM mahasiswa
WHERE program_studi = 'Sistem Informasi'
  AND angkatan = 2023;

SELECT pg_size_pretty(pg_relation_size('mahasiswa')) AS ukuran_tabel,
       (SELECT relpages FROM pg_class WHERE relname = 'mahasiswa') AS jumlah_halaman;

CREATE INDEX idx_mhs_prodi_angkatan
ON mahasiswa(program_studi, angkatan);

ANALYZE mahasiswa;

EXPLAIN (ANALYZE, BUFFERS)
SELECT nim, nama
FROM mahasiswa
WHERE program_studi = 'Sistem Informasi'
  AND angkatan = 2023;

EXPLAIN (ANALYZE, BUFFERS)
SELECT nim, nama
FROM mahasiswa
WHERE program_studi = 'Sistem Informasi'
  AND angkatan = 2023;

EXPLAIN (ANALYZE, BUFFERS)
SELECT nim, nama
FROM mahasiswa
WHERE program_studi = 'Sistem Informasi'
  AND angkatan = 2023;

SELECT indexname, indexdef
FROM pg_indexes
WHERE tablename = 'mahasiswa';

SELECT indexrelname AS nama_indeks,
       pg_size_pretty(pg_relation_size(indexrelid)) AS ukuran_indeks,
       pg_size_pretty(pg_relation_size('mahasiswa')) AS ukuran_tabel
FROM pg_stat_user_indexes
WHERE relname = 'mahasiswa'
ORDER BY indexrelname;

EXPLAIN (ANALYZE, BUFFERS)
SELECT nim, nama
FROM mahasiswa
WHERE kota = 'Garut';

EXPLAIN (ANALYZE, BUFFERS)
SELECT nim, nama, program_studi
FROM mahasiswa
WHERE nim = 'MHS0500';

EXPLAIN (ANALYZE, BUFFERS)
SELECT nim, nama
FROM mahasiswa
WHERE angkatan = 2023;

EXPLAIN (ANALYZE, BUFFERS)
SELECT nim, nama
FROM mahasiswa
WHERE angkatan >= 2022;

EXPLAIN (ANALYZE, BUFFERS)
SELECT nim, nama
FROM mahasiswa
WHERE program_studi = 'Sistem Informasi'
  AND angkatan >= 2022;

DROP INDEX IF EXISTS idx_mhs_prodi_angkatan;

CREATE INDEX idx_mhs_prodi
ON mahasiswa(program_studi);

ANALYZE mahasiswa;

EXPLAIN (ANALYZE, BUFFERS)
SELECT nim, nama
FROM mahasiswa
WHERE program_studi = 'Sistem Informasi'
  AND angkatan = 2023;

SELECT indexrelname AS nama_indeks,
       pg_size_pretty(pg_relation_size(indexrelid)) AS ukuran_indeks
FROM pg_stat_user_indexes
WHERE relname = 'mahasiswa'
ORDER BY indexrelname;

DROP INDEX IF EXISTS idx_mhs_prodi;

CREATE INDEX idx_mhs_prodi_angkatan
ON mahasiswa(program_studi, angkatan);

ANALYZE mahasiswa;

EXPLAIN (ANALYZE, BUFFERS)
SELECT nim, nama
FROM mahasiswa
WHERE program_studi = 'Sistem Informasi'
  AND angkatan = 2023;

CREATE INDEX idx_mhs_angkatan_prodi
ON mahasiswa(angkatan, program_studi);

ANALYZE mahasiswa;

EXPLAIN (ANALYZE, BUFFERS)
SELECT nim, nama
FROM mahasiswa
WHERE angkatan = 2023;

EXPLAIN (ANALYZE, BUFFERS)
SELECT nim, nama
FROM mahasiswa
WHERE program_studi = 'Sistem Informasi'
  AND angkatan = 2023;

DROP INDEX IF EXISTS idx_mhs_angkatan_prodi;

ANALYZE mahasiswa;

DROP TABLE IF EXISTS mhs_uji_tanpa_indeks;
DROP TABLE IF EXISTS mhs_uji_banyak_indeks;
DROP TABLE IF EXISTS hasil_uji_insert;

CREATE TABLE mhs_uji_tanpa_indeks (
  nim           VARCHAR(15)  PRIMARY KEY,
  nama          VARCHAR(100) NOT NULL,
  program_studi VARCHAR(60)  NOT NULL,
  angkatan      INTEGER      NOT NULL,
  kota          VARCHAR(60)
);

CREATE TABLE mhs_uji_banyak_indeks (
  nim           VARCHAR(15)  PRIMARY KEY,
  nama          VARCHAR(100) NOT NULL,
  program_studi VARCHAR(60)  NOT NULL,
  angkatan      INTEGER      NOT NULL,
  kota          VARCHAR(60)
);

CREATE INDEX idx_uji_prodi_angkatan ON mhs_uji_banyak_indeks(program_studi, angkatan);

CREATE INDEX idx_uji_angkatan_prodi ON mhs_uji_banyak_indeks(angkatan, program_studi);

CREATE INDEX idx_uji_kota ON mhs_uji_banyak_indeks(kota);

CREATE TABLE hasil_uji_insert (
  tabel      VARCHAR(40),
  percobaan  INT,
  jumlah_baris INT,
  durasi_ms  NUMERIC(12,1)
);

DO $$
DECLARE
  t0 TIMESTAMPTZ;
  nama_tabel TEXT;
  p INT;
BEGIN
  FOR p IN 1..3 LOOP
    FOREACH nama_tabel IN ARRAY ARRAY['mhs_uji_tanpa_indeks','mhs_uji_banyak_indeks'] LOOP
      EXECUTE format('TRUNCATE %I', nama_tabel);
      t0 := clock_timestamp();
      EXECUTE format(
        'INSERT INTO %I(nim, nama, program_studi, angkatan, kota)
         SELECT ''U'' || g, ''Uji '' || g,
                (ARRAY[''Sistem Informasi'',''Informatika'',''Akuntansi'',''Manajemen''])[1 + (g %% 4)],
                2016 + (g %% 10),
                (ARRAY[''Garut'',''Bandung'',''Tasikmalaya'',''Jakarta''])[1 + (g %% 4)]
         FROM generate_series(1, 100000) AS g', nama_tabel);
      INSERT INTO hasil_uji_insert
      VALUES (nama_tabel, p, 100000,
              ROUND((EXTRACT(EPOCH FROM clock_timestamp() - t0) * 1000)::numeric, 1));
    END LOOP;
  END LOOP;
END $$;

SELECT tabel, percobaan, jumlah_baris, durasi_ms
FROM hasil_uji_insert
ORDER BY tabel, percobaan;

SELECT tabel,
       COUNT(*)                   AS jumlah_percobaan,
       ROUND(AVG(durasi_ms), 1)   AS rata_rata_ms,
       MIN(durasi_ms)             AS tercepat_ms,
       MAX(durasi_ms)             AS terlambat_ms
FROM hasil_uji_insert
GROUP BY tabel
ORDER BY tabel;

SELECT 'mhs_uji_tanpa_indeks' AS tabel,
       pg_size_pretty(pg_table_size('mhs_uji_tanpa_indeks'))   AS ukuran_tabel,
       pg_size_pretty(pg_indexes_size('mhs_uji_tanpa_indeks')) AS ukuran_semua_indeks
UNION ALL
SELECT 'mhs_uji_banyak_indeks',
       pg_size_pretty(pg_table_size('mhs_uji_banyak_indeks')),
       pg_size_pretty(pg_indexes_size('mhs_uji_banyak_indeks'));

DROP TABLE IF EXISTS detail_penjualan;
DROP TABLE IF EXISTS transaksi_penjualan;

CREATE TABLE transaksi_penjualan (
  id_transaksi BIGINT PRIMARY KEY,
  tanggal      DATE NOT NULL,
  id_cabang    INT NOT NULL,
  id_pelanggan BIGINT,
  status       VARCHAR(20) NOT NULL,
  total        DECIMAL(14,2) NOT NULL
);

CREATE TABLE detail_penjualan (
  id_detail    BIGINT PRIMARY KEY,
  id_transaksi BIGINT NOT NULL,
  kode_produk  VARCHAR(30) NOT NULL,
  kuantitas    INT NOT NULL,
  harga        DECIMAL(14,2) NOT NULL
);

SELECT setseed(0.2026);

INSERT INTO transaksi_penjualan(id_transaksi, tanggal, id_cabang, id_pelanggan, status, total)
SELECT g,
       DATE '2025-01-01' + ((g - 1) * 730 / 200000)::int,
       1 + floor(random() * 20)::int,
       CASE WHEN random() < 0.05 THEN NULL ELSE 1 + floor(random() * 50000)::bigint END,
       (ARRAY['SELESAI','SELESAI','SELESAI','SELESAI','SELESAI','SELESAI','SELESAI','PENDING','BATAL'])[1 + floor(random() * 9)::int],
       ROUND((10000 + random() * 4990000)::numeric, 2)
FROM generate_series(1, 200000) AS g;

INSERT INTO detail_penjualan(id_detail, id_transaksi, kode_produk, kuantitas, harga)
SELECT g,
       (g + 1) / 2,
       'PRD' || lpad((1 + floor(random() * 500)::int)::text, 4, '0'),
       1 + floor(random() * 5)::int,
       ROUND((5000 + random() * 495000)::numeric, 2)
FROM generate_series(1, 400000) AS g;

ANALYZE transaksi_penjualan;

ANALYZE detail_penjualan;

SELECT (SELECT COUNT(*) FROM transaksi_penjualan) AS jumlah_transaksi,
       (SELECT COUNT(*) FROM detail_penjualan)    AS jumlah_detail,
       (SELECT MIN(tanggal) FROM transaksi_penjualan) AS tanggal_awal,
       (SELECT MAX(tanggal) FROM transaksi_penjualan) AS tanggal_akhir,
       (SELECT COUNT(DISTINCT id_cabang) FROM transaksi_penjualan) AS jumlah_cabang,
       (SELECT COUNT(*) FROM transaksi_penjualan
         WHERE id_cabang = 3 AND tanggal >= DATE '2026-01-01' AND tanggal < DATE '2026-02-01') AS baris_cocok_kueri,
       (SELECT ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM transaksi_penjualan), 3)
          FROM transaksi_penjualan
         WHERE id_cabang = 3 AND tanggal >= DATE '2026-01-01' AND tanggal < DATE '2026-02-01') AS selektivitas_persen;

EXPLAIN (ANALYZE, BUFFERS)
SELECT id_transaksi, tanggal, id_cabang, status, total
FROM transaksi_penjualan
WHERE id_cabang = 3
  AND tanggal >= DATE '2026-01-01'
  AND tanggal <  DATE '2026-02-01'
ORDER BY tanggal DESC;

EXPLAIN (ANALYZE, BUFFERS)
SELECT id_transaksi, tanggal, id_cabang, status, total
FROM transaksi_penjualan
WHERE id_cabang = 3
  AND tanggal >= DATE '2026-01-01'
  AND tanggal <  DATE '2026-02-01'
ORDER BY tanggal DESC;

EXPLAIN (ANALYZE, BUFFERS)
SELECT id_transaksi, tanggal, id_cabang, status, total
FROM transaksi_penjualan
WHERE id_cabang = 3
  AND tanggal >= DATE '2026-01-01'
  AND tanggal <  DATE '2026-02-01'
ORDER BY tanggal DESC;

CREATE INDEX idx_transaksi_cabang_tanggal
ON transaksi_penjualan (id_cabang, tanggal);

ANALYZE transaksi_penjualan;

EXPLAIN (ANALYZE, BUFFERS)
SELECT id_transaksi, tanggal, id_cabang, status, total
FROM transaksi_penjualan
WHERE id_cabang = 3
  AND tanggal >= DATE '2026-01-01'
  AND tanggal <  DATE '2026-02-01'
ORDER BY tanggal DESC;

EXPLAIN (ANALYZE, BUFFERS)
SELECT id_transaksi, tanggal, id_cabang, status, total
FROM transaksi_penjualan
WHERE id_cabang = 3
  AND tanggal >= DATE '2026-01-01'
  AND tanggal <  DATE '2026-02-01'
ORDER BY tanggal DESC;

EXPLAIN (ANALYZE, BUFFERS)
SELECT id_transaksi, tanggal, id_cabang, status, total
FROM transaksi_penjualan
WHERE id_cabang = 3
  AND tanggal >= DATE '2026-01-01'
  AND tanggal <  DATE '2026-02-01'
ORDER BY tanggal DESC;

SELECT i.indexrelname AS nama_indeks,
       pg_size_pretty(pg_relation_size(i.indexrelid)) AS ukuran_indeks,
       pg_size_pretty(pg_relation_size('transaksi_penjualan')) AS ukuran_tabel,
       x.indexdef
FROM pg_stat_user_indexes i
JOIN pg_indexes x ON x.indexname = i.indexrelname AND x.tablename = i.relname
WHERE i.relname = 'transaksi_penjualan'
ORDER BY i.indexrelname;

DROP INDEX IF EXISTS idx_transaksi_cabang_tanggal;

CREATE INDEX idx_alt_tanggal_cabang
ON transaksi_penjualan (tanggal, id_cabang);

ANALYZE transaksi_penjualan;

EXPLAIN (ANALYZE, BUFFERS)
SELECT id_transaksi, tanggal, id_cabang, status, total
FROM transaksi_penjualan
WHERE id_cabang = 3
  AND tanggal >= DATE '2026-01-01'
  AND tanggal <  DATE '2026-02-01'
ORDER BY tanggal DESC;

DROP INDEX IF EXISTS idx_alt_tanggal_cabang;

CREATE INDEX idx_alt_cabang_tanggal_cover
ON transaksi_penjualan (id_cabang, tanggal)
INCLUDE (id_transaksi, status, total);

VACUUM ANALYZE transaksi_penjualan;

EXPLAIN (ANALYZE, BUFFERS)
SELECT id_transaksi, tanggal, id_cabang, status, total
FROM transaksi_penjualan
WHERE id_cabang = 3
  AND tanggal >= DATE '2026-01-01'
  AND tanggal <  DATE '2026-02-01'
ORDER BY tanggal DESC;

SELECT indexrelname AS nama_indeks,
       pg_size_pretty(pg_relation_size(indexrelid)) AS ukuran_indeks,
       pg_size_pretty(pg_relation_size('transaksi_penjualan')) AS ukuran_tabel
FROM pg_stat_user_indexes
WHERE relname = 'transaksi_penjualan'
ORDER BY indexrelname;

DROP INDEX IF EXISTS idx_alt_cabang_tanggal_cover;

CREATE INDEX idx_transaksi_cabang_tanggal
ON transaksi_penjualan (id_cabang, tanggal);

ANALYZE transaksi_penjualan;

EXPLAIN (ANALYZE, BUFFERS)
SELECT id_detail, kode_produk, kuantitas, harga
FROM detail_penjualan
WHERE id_transaksi = 12345;

CREATE INDEX idx_detail_id_transaksi
ON detail_penjualan (id_transaksi);

ANALYZE detail_penjualan;

EXPLAIN (ANALYZE, BUFFERS)
SELECT id_detail, kode_produk, kuantitas, harga
FROM detail_penjualan
WHERE id_transaksi = 12345;

BEGIN;

EXPLAIN (ANALYZE, BUFFERS)
INSERT INTO transaksi_penjualan(id_transaksi, tanggal, id_cabang, id_pelanggan, status, total)
SELECT 1000000 + g, DATE '2026-12-31', 1 + (g % 20), NULL, 'SELESAI', 100000
FROM generate_series(1, 20000) AS g;

ROLLBACK;

SELECT tablename, indexname, indexdef
FROM pg_indexes
WHERE tablename IN ('mahasiswa', 'transaksi_penjualan', 'detail_penjualan')
ORDER BY tablename, indexname;

DROP INDEX IF EXISTS idx_mhs_prodi_angkatan;
DROP INDEX IF EXISTS idx_mhs_prodi;
DROP INDEX IF EXISTS idx_mhs_angkatan_prodi;
DROP INDEX IF EXISTS idx_transaksi_cabang_tanggal;
DROP INDEX IF EXISTS idx_alt_tanggal_cabang;
DROP INDEX IF EXISTS idx_alt_cabang_tanggal_cover;
DROP INDEX IF EXISTS idx_detail_id_transaksi;
DROP TABLE IF EXISTS mhs_uji_tanpa_indeks;
DROP TABLE IF EXISTS mhs_uji_banyak_indeks;

SELECT tablename, indexname
FROM pg_indexes
WHERE tablename IN ('mahasiswa', 'transaksi_penjualan', 'detail_penjualan')
ORDER BY tablename, indexname;