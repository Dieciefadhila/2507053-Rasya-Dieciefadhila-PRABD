DROP MATERIALIZED VIEW IF EXISTS mv_rekap_cabang;
DROP VIEW IF EXISTS v_rekap_cabang_opt;
DROP VIEW IF EXISTS v_rekap_cabang;
DROP TABLE IF EXISTS lease, property_for_rent, branch CASCADE;

CREATE TABLE branch (
    branch_no VARCHAR(10) PRIMARY KEY,
    street VARCHAR(50),
    city VARCHAR(50) NOT NULL,
    postcode VARCHAR(10)
);

CREATE TABLE property_for_rent (
    property_no VARCHAR(10) PRIMARY KEY,
    street VARCHAR(50),
    city VARCHAR(50),
    type VARCHAR(20) NOT NULL,
    rooms INT,
    rent NUMERIC(10,2),
    branch_no VARCHAR(10) REFERENCES branch(branch_no)
);

CREATE TABLE lease (
    lease_no SERIAL PRIMARY KEY,
    property_no VARCHAR(10) REFERENCES property_for_rent(property_no),
    payment_method VARCHAR(20),
    rent_paid NUMERIC(10,2) NOT NULL,
    rent_start DATE NOT NULL,
    rent_finish DATE NOT NULL
);

INSERT INTO branch (branch_no, street, city, postcode) VALUES
('B001', '22 Deer Rd', 'London', 'SW1 4EH'),
('B002', '163 Main St', 'Glasgow', 'G11 9QX'),
('B003', '32 Manse Rd', 'Bristol', 'BS99 1NZ'),
('B004', '16 Argyll St', 'Aberdeen', 'AB2 3SU'),
('B005', '56 Clover Dr', 'London', 'NW10 6EU');

INSERT INTO property_for_rent
    (property_no, street, city, type, rooms, rent, branch_no)
SELECT
    'P' || LPAD(i::text, 4, '0'),
    (10 + i) || ' High Street',
    CASE (i % 5)
        WHEN 0 THEN 'London'
        WHEN 1 THEN 'Glasgow'
        WHEN 2 THEN 'Bristol'
        WHEN 3 THEN 'Aberdeen'
        ELSE 'London'
    END,
    CASE WHEN i % 2 = 0 THEN 'Flat' ELSE 'House' END,
    2 + (i % 5),
    450.00 + ((i % 10) * 75),
    'B00' || ((i % 5) + 1)
FROM generate_series(1, 5000) AS i;

INSERT INTO lease
    (property_no, payment_method, rent_paid, rent_start, rent_finish)
SELECT
    'P' || LPAD(((i % 5000) + 1)::text, 4, '0'),
    CASE (i % 3)
        WHEN 0 THEN 'Cheque'
        WHEN 1 THEN 'Cash'
        ELSE 'Transfer'
    END,
    450.00 + ((i % 10) * 75),
    CURRENT_DATE - (i % 365),
    CURRENT_DATE - (i % 365) + 365
FROM generate_series(1, 100000) AS i;

CREATE VIEW v_rekap_cabang AS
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

CREATE MATERIALIZED VIEW mv_rekap_cabang AS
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

ANALYZE branch;
ANALYZE property_for_rent;
ANALYZE lease;

SELECT
    (SELECT COUNT(*) FROM branch) AS total_cabang,
    (SELECT COUNT(*) FROM property_for_rent) AS total_properti,
    (SELECT COUNT(*) FROM lease) AS total_transaksi;
