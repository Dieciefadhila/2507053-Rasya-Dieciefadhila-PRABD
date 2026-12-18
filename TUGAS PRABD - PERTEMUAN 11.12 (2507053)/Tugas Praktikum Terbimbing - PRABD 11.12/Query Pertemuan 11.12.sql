CREATE TABLE mahasiswa (
 nim VARCHAR(15) PRIMARY KEY,
 nama VARCHAR(100) NOT NULL,
 program_studi VARCHAR(60) NOT NULL,
 angkatan INTEGER NOT NULL,
 kota VARCHAR(60)
);

INSERT INTO mahasiswa(nim,nama,program_studi,angkatan,kota)
VALUES
('MHS0001','Andi','Sistem Informasi',2023,'Garut'),
('MHS0002','Budi','Informatika',2022,'Bandung'),
('MHS0003','Citra','Sistem Informasi',2023,'Garut'),
('MHS0004','Dewi','Manajemen Informatika',2021,'Tasikmalaya'),
('MHS0005','Eka','Informatika',2022,'Garut');

SELECT COUNT(*) FROM mahasiswa;

EXPLAIN (ANALYZE, BUFFERS)
SELECT nim, nama
FROM mahasiswa
WHERE program_studi = 'Sistem Informasi'
 AND angkatan = 2023;

EXPLAIN
SELECT nim, nama
FROM mahasiswa
WHERE program_studi = 'Sistem Informasi'
 AND angkatan = 2023;

CREATE INDEX idx_mhs_prodi_angkatan
ON mahasiswa(program_studi, angkatan);

ANALYZE mahasiswa;
ANALYZE TABLE mahasiswa;

EXPLAIN (ANALYZE, BUFFERS)
SELECT nim, nama
FROM mahasiswa
WHERE program_studi = 'Sistem Informasi'
 AND angkatan = 2023;

EXPLAIN
SELECT nim, nama
FROM mahasiswa
WHERE program_studi = 'Sistem Informasi'
 AND angkatan = 
 
SELECT indexname, indexdef
FROM pg_indexes
WHERE tablename = 'mahasiswa';

SHOW INDEX FROM mahasiswa;
DROP INDEX IF EXISTS idx_mhs_prodi_angkatan;
DROP INDEX idx_mhs_prodi_angkatan ON mahasiswa;

CREATE TABLE transaksi_penjualan (
 id_transaksi BIGINT PRIMARY KEY,
 tanggal DATE NOT NULL,
 id_cabang INT NOT NULL,
 id_pelanggan BIGINT,
 status VARCHAR(20) NOT NULL,
 total DECIMAL(14,2) NOT NULL
);
CREATE TABLE detail_penjualan (
 id_detail BIGINT PRIMARY KEY,
 id_transaksi BIGINT NOT NULL,
 kode_produk VARCHAR(30) NOT NULL,
 kuantitas INT NOT NULL,
 harga DECIMAL(14,2) NOT NULL
);
SELECT id_transaksi, tanggal, id_cabang, status, total
FROM transaksi_penjualan
WHERE id_cabang = 3
 AND tanggal >= DATE '2026-01-01'
 AND tanggal < DATE '2026-02-01'
ORDER BY tanggal DESC;
CREATE INDEX idx_transaksi_cabang_tanggal
ON transaksi_penjualan (id_cabang, tanggal);

ANALYZE transaksi_penjualan;
ANALYZE TABLE transaksi_penjualan;