-- =====================================================================
-- 02. 가상 항공 예약 스키마 생성과 데이터 적재
-- 실행 위치: PowerShell
--   docker exec -it oracle-free sqlplus lab@//localhost:1521/FREEPDB1
-- 실행 계정: LAB
-- 데이터: 고객 10,000건, 항공편 2,000건, 예약 300,000건 (모두 가상 데이터)
-- =====================================================================

SET TIMING ON

CREATE TABLE customers (
  customer_id  NUMBER        PRIMARY KEY,
  name         VARCHAR2(50)  NOT NULL,
  grade        VARCHAR2(10)  NOT NULL CHECK (grade IN ('BASIC', 'SILVER', 'GOLD')),
  created_at   DATE          DEFAULT SYSDATE NOT NULL
);

CREATE TABLE flights (
  flight_id    NUMBER        PRIMARY KEY,
  flight_no    VARCHAR2(10)  NOT NULL,
  origin       CHAR(3)       NOT NULL,
  dest         CHAR(3)       NOT NULL,
  depart_at    DATE          NOT NULL,
  seats        NUMBER(4)     NOT NULL CHECK (seats > 0),
  CONSTRAINT ck_flights_route CHECK (origin <> dest)
);

CREATE TABLE bookings (
  booking_id   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  flight_id    NUMBER        NOT NULL REFERENCES flights (flight_id),
  customer_id  NUMBER        NOT NULL REFERENCES customers (customer_id),
  booked_at    DATE          NOT NULL,
  status       VARCHAR2(10)  NOT NULL CHECK (status IN ('BOOKED', 'CANCELLED')),
  fare         NUMBER(10)    NOT NULL CHECK (fare >= 0)
);

-- 고객 10,000건
INSERT INTO customers (customer_id, name, grade, created_at)
SELECT LEVEL,
       'CUSTOMER_' || LEVEL,
       CASE MOD(LEVEL, 10) WHEN 0 THEN 'GOLD' WHEN 1 THEN 'SILVER' WHEN 2 THEN 'SILVER' ELSE 'BASIC' END,
       DATE '2024-01-01' + MOD(LEVEL, 700)
FROM   dual
CONNECT BY LEVEL <= 10000;

-- 항공편 2,000건 (출발지와 도착지가 같지 않도록 구성)
INSERT INTO flights (flight_id, flight_no, origin, dest, depart_at, seats)
SELECT LEVEL,
       'KE' || LPAD(LEVEL, 4, '0'),
       DECODE(MOD(LEVEL, 4), 0, 'ICN', 1, 'GMP', 2, 'CJU', 3, 'PUS'),
       DECODE(MOD(LEVEL, 4), 0, 'NRT', 1, 'CJU', 2, 'GMP', 3, 'ICN'),
       DATE '2026-01-01' + MOD(LEVEL, 365) + MOD(LEVEL, 24) / 24,
       DECODE(MOD(LEVEL, 3), 0, 180, 1, 250, 2, 400)
FROM   dual
CONNECT BY LEVEL <= 2000;

-- 예약 300,000건 (1,000 x 300 조합)
INSERT INTO bookings (flight_id, customer_id, booked_at, status, fare)
SELECT TRUNC(DBMS_RANDOM.VALUE(1, 2001)),
       TRUNC(DBMS_RANDOM.VALUE(1, 10001)),
       DATE '2025-06-01' + DBMS_RANDOM.VALUE(0, 365),
       CASE WHEN DBMS_RANDOM.VALUE < 0.1 THEN 'CANCELLED' ELSE 'BOOKED' END,
       ROUND(DBMS_RANDOM.VALUE(50000, 900000), -2)
FROM   (SELECT LEVEL AS a FROM dual CONNECT BY LEVEL <= 1000),
       (SELECT LEVEL AS b FROM dual CONNECT BY LEVEL <= 300);

COMMIT;

-- 옵티마이저 통계 수집
EXEC DBMS_STATS.GATHER_SCHEMA_STATS(USER);

-- 읽기 전용 사용자 권한
GRANT SELECT ON customers TO lab_read;
GRANT SELECT ON flights   TO lab_read;
GRANT SELECT ON bookings  TO lab_read;

-- 적재 결과 확인
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'flights',  COUNT(*) FROM flights
UNION ALL SELECT 'bookings', COUNT(*) FROM bookings;

-- 제약조건 검증: 아래 문장은 모두 오류가 나야 정상입니다.
INSERT INTO flights (flight_id, flight_no, origin, dest, depart_at, seats)
VALUES (9999, 'KE9999', 'ICN', 'ICN', SYSDATE, 100);      -- ORA-02290 (출발지 = 도착지)

INSERT INTO bookings (flight_id, customer_id, booked_at, status, fare)
VALUES (99999, 1, SYSDATE, 'BOOKED', 100000);             -- ORA-02291 (없는 항공편)

ROLLBACK;
