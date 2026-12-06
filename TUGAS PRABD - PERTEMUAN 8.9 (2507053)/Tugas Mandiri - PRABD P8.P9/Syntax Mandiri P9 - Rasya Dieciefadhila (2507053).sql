DROP MATERIALIZED VIEW IF EXISTS mv_rekap_partisipasi_divisi;
DROP VIEW IF EXISTS v_rekap_partisipasi_divisi;
DROP TABLE IF EXISTS partisipasi, kegiatan, anggota, divisi CASCADE;

CREATE TABLE divisi (
    divisi_id   VARCHAR(10) PRIMARY KEY,
    nama_divisi VARCHAR(50) NOT NULL
);

CREATE TABLE anggota (
    anggota_id  VARCHAR(10) PRIMARY KEY,
    nama        VARCHAR(50) NOT NULL,
    divisi_id   VARCHAR(10) REFERENCES divisi(divisi_id),
    angkatan    INT
);

CREATE TABLE kegiatan (
    kegiatan_id   VARCHAR(10) PRIMARY KEY,
    nama_kegiatan VARCHAR(80) NOT NULL,
    kategori      VARCHAR(30) NOT NULL,
    tanggal       DATE
);

CREATE TABLE partisipasi (
    partisipasi_id SERIAL PRIMARY KEY,
    anggota_id     VARCHAR(10) REFERENCES anggota(anggota_id),
    kegiatan_id    VARCHAR(10) REFERENCES kegiatan(kegiatan_id),
    peran          VARCHAR(20),
    poin_aktivitas INT NOT NULL,
    jam_kontribusi NUMERIC(5,2) NOT NULL
);

INSERT INTO divisi (divisi_id, nama_divisi) VALUES
('D01', 'Humas'),
('D02', 'Acara'),
('D03', 'Keuangan'),
('D04', 'Dokumentasi'),
('D05', 'Perlengkapan'),
('D06', 'Sekretariat');

INSERT INTO anggota (anggota_id, nama, divisi_id, angkatan)
SELECT
    'A' || LPAD(i::text, 4, '0'),
    'Anggota ' || i,
    'D0' || ((i % 6) + 1),
    2021 + (i % 4)
FROM generate_series(1, 2000) AS i;

INSERT INTO kegiatan (kegiatan_id, nama_kegiatan, kategori, tanggal)
SELECT
    'K' || LPAD(i::text, 3, '0'),
    'Kegiatan ' || i,
    CASE (i % 4)
        WHEN 0 THEN 'Seminar'
        WHEN 1 THEN 'Workshop'
        WHEN 2 THEN 'Bakti Sosial'
        ELSE 'Rapat Kerja'
    END,
    CURRENT_DATE - (i % 365)
FROM generate_series(1, 200) AS i;

INSERT INTO partisipasi (anggota_id, kegiatan_id, peran, poin_aktivitas, jam_kontribusi)
SELECT
    'A' || LPAD(((i % 2000) + 1)::text, 4, '0'),
    'K' || LPAD((((i * 7) % 200) + 1)::text, 3, '0'),
    CASE (i % 3)
        WHEN 0 THEN 'Panitia'
        WHEN 1 THEN 'Peserta'
        ELSE 'Koordinator'
    END,
    5 + (i % 20),
    1 + (i % 8)
FROM generate_series(1, 100000) AS i;

ANALYZE divisi;
ANALYZE anggota;
ANALYZE kegiatan;
ANALYZE partisipasi;

SELECT
    (SELECT COUNT(*) FROM divisi)      AS total_divisi,
    (SELECT COUNT(*) FROM anggota)     AS total_anggota,
    (SELECT COUNT(*) FROM kegiatan)    AS total_kegiatan,
    (SELECT COUNT(*) FROM partisipasi) AS total_partisipasi;

CREATE VIEW v_rekap_partisipasi_divisi AS
SELECT
    d.divisi_id,
    d.nama_divisi,
    k.kategori,
    COUNT(p.partisipasi_id)           AS total_partisipasi,
    SUM(p.poin_aktivitas)             AS total_poin,
    SUM(p.jam_kontribusi)             AS total_jam,
    ROUND(AVG(p.poin_aktivitas), 2)   AS rata_rata_poin
FROM divisi d
JOIN anggota a      ON d.divisi_id   = a.divisi_id
JOIN partisipasi p  ON a.anggota_id  = p.anggota_id
JOIN kegiatan k     ON p.kegiatan_id = k.kegiatan_id
GROUP BY d.divisi_id, d.nama_divisi, k.kategori;

EXPLAIN ANALYZE
SELECT * FROM v_rekap_partisipasi_divisi WHERE nama_divisi = 'Humas';

CREATE MATERIALIZED VIEW mv_rekap_partisipasi_divisi AS
SELECT
    d.divisi_id,
    d.nama_divisi,
    k.kategori,
    COUNT(p.partisipasi_id)           AS total_partisipasi,
    SUM(p.poin_aktivitas)             AS total_poin,
    SUM(p.jam_kontribusi)             AS total_jam,
    ROUND(AVG(p.poin_aktivitas), 2)   AS rata_rata_poin
FROM divisi d
JOIN anggota a      ON d.divisi_id   = a.divisi_id
JOIN partisipasi p  ON a.anggota_id  = p.anggota_id
JOIN kegiatan k     ON p.kegiatan_id = k.kegiatan_id
GROUP BY d.divisi_id, d.nama_divisi, k.kategori;

CREATE INDEX idx_mv_rekap_partisipasi_divisi ON mv_rekap_partisipasi_divisi (nama_divisi);

ANALYZE mv_rekap_partisipasi_divisi;

EXPLAIN ANALYZE
SELECT * FROM mv_rekap_partisipasi_divisi WHERE nama_divisi = 'Humas';

SELECT * FROM v_rekap_partisipasi_divisi  WHERE nama_divisi = 'Humas' ORDER BY kategori;
SELECT * FROM mv_rekap_partisipasi_divisi WHERE nama_divisi = 'Humas' ORDER BY kategori;
