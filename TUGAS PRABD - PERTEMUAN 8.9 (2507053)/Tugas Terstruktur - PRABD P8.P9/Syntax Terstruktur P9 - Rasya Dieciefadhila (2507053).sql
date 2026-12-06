DROP MATERIALIZED VIEW IF EXISTS mv_rekap_ipk_jurusan;
DROP VIEW IF EXISTS v_rekap_ipk_jurusan;
DROP TABLE IF EXISTS grade_report, course, student CASCADE;

CREATE TABLE student (
    student_id  VARCHAR(10) PRIMARY KEY,
    name        VARCHAR(50) NOT NULL,
    major       VARCHAR(20) NOT NULL,
    entry_year  INT
);

CREATE TABLE course (
    course_id   VARCHAR(10) PRIMARY KEY,
    course_name VARCHAR(50) NOT NULL,
    credits     INT
);

CREATE TABLE grade_report (
    report_id   SERIAL PRIMARY KEY,
    student_id  VARCHAR(10) REFERENCES student(student_id),
    course_id   VARCHAR(10) REFERENCES course(course_id),
    semester    INT NOT NULL,
    grade_score NUMERIC(5,2) NOT NULL
);

INSERT INTO student (student_id, name, major, entry_year)
SELECT
    'S' || LPAD(i::text, 4, '0'),
    'Mahasiswa ' || i,
    CASE (i % 5)
        WHEN 0 THEN 'CS'
        WHEN 1 THEN 'IS'
        WHEN 2 THEN 'EE'
        WHEN 3 THEN 'ME'
        ELSE 'CE'
    END,
    2020 + (i % 5)
FROM generate_series(1, 1000) AS i;

INSERT INTO course (course_id, course_name, credits)
SELECT
    'C' || LPAD(i::text, 3, '0'),
    'Mata Kuliah ' || i,
    2 + (i % 3)
FROM generate_series(1, 50) AS i;

INSERT INTO grade_report (student_id, course_id, semester, grade_score)
SELECT
    'S' || LPAD(((i % 1000) + 1)::text, 4, '0'),
    'C' || LPAD((((i * 7) % 50) + 1)::text, 3, '0'),
    ((i / 1000) % 8) + 1,
    50 + ((i * 7) % 501) / 10.0
FROM generate_series(1, 50000) AS i;

ANALYZE student;
ANALYZE course;
ANALYZE grade_report;

SELECT
    (SELECT COUNT(*) FROM student)      AS total_student,
    (SELECT COUNT(*) FROM course)       AS total_course,
    (SELECT COUNT(*) FROM grade_report) AS total_grade_report;


CREATE VIEW v_rekap_ipk_jurusan AS
SELECT
    s.major,
    g.semester,
    COUNT(g.report_id)           AS jumlah_nilai,
    ROUND(AVG(g.grade_score), 2) AS rata_rata_nilai
FROM student s
JOIN grade_report g ON s.student_id = g.student_id
JOIN course c       ON g.course_id  = c.course_id
GROUP BY s.major, g.semester;

EXPLAIN ANALYZE
SELECT * FROM v_rekap_ipk_jurusan WHERE major = 'CS';

CREATE MATERIALIZED VIEW mv_rekap_ipk_jurusan AS
SELECT
    s.major,
    g.semester,
    COUNT(g.report_id)           AS jumlah_nilai,
    ROUND(AVG(g.grade_score), 2) AS rata_rata_nilai
FROM student s
JOIN grade_report g ON s.student_id = g.student_id
JOIN course c       ON g.course_id  = c.course_id
GROUP BY s.major, g.semester;

CREATE INDEX idx_mv_rekap_ipk_major ON mv_rekap_ipk_jurusan (major);

ANALYZE mv_rekap_ipk_jurusan;

EXPLAIN ANALYZE
SELECT * FROM mv_rekap_ipk_jurusan WHERE major = 'CS';

SELECT * FROM v_rekap_ipk_jurusan  WHERE major = 'CS' ORDER BY semester;
SELECT * FROM mv_rekap_ipk_jurusan WHERE major = 'CS' ORDER BY semester;
