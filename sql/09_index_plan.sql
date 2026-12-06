-- =====================================================================
-- 09. 실행계획과 인덱스 튜닝
-- 실행 계정: LAB
--   docker exec -it oracle-free sqlplus lab@//localhost:1521/FREEPDB1
-- 비교 지표: 실행계획의 Buffers(읽은 블록 수), A-Rows, A-Time
-- =====================================================================

-- DBMS_OUTPUT 이 켜져 있으면 DISPLAY_CURSOR 가 엉뚱한 커서를 보여 줍니다.
SET SERVEROUTPUT OFF
SET LINESIZE 200
SET PAGESIZE 100

-- [인덱스 적용 전] 특정 고객의 최근 예약 조회
SELECT /*+ GATHER_PLAN_STATISTICS */
       b.booking_id, f.flight_no, f.origin, f.dest, b.booked_at, b.fare
FROM   bookings b
JOIN   flights f ON f.flight_id = b.flight_id
WHERE  b.customer_id = 500
ORDER  BY b.booked_at DESC;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

-- [인덱스 설계] 검색 조건(customer_id) + 정렬(booked_at) 을 함께 고려
CREATE INDEX ix_bookings_customer_date ON bookings (customer_id, booked_at DESC);
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'BOOKINGS');

-- [인덱스 적용 후] 같은 쿼리 재실행
SELECT /*+ GATHER_PLAN_STATISTICS */
       b.booking_id, f.flight_no, f.origin, f.dest, b.booked_at, b.fare
FROM   bookings b
JOIN   flights f ON f.flight_id = b.flight_id
WHERE  b.customer_id = 500
ORDER  BY b.booked_at DESC;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

-- 기록할 것: 적용 전후의 접근 방식(TABLE ACCESS FULL → INDEX RANGE SCAN),
--            Buffers, A-Time, 정렬(SORT ORDER BY) 단계가 사라졌는지 여부
