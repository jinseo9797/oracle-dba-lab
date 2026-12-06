-- =====================================================================
-- 09. 실행계획과 인덱스 튜닝
-- 실행 계정: LAB
--   docker exec -it oracle-free sqlplus lab@//localhost:1521/FREEPDB1
-- 비교 지표: 실행계획의 Buffers(읽은 블록 수), A-Rows, A-Time
-- =====================================================================

-- SQL*Plus 에서 실행할 때 화면 설정 (VS Code·SQL Developer 에서는 무시해도 됨)
SET SERVEROUTPUT OFF
SET LINESIZE 200
SET PAGESIZE 100

-- [인덱스 적용 전] 특정 고객의 최근 예약 조회
SELECT /*+ GATHER_PLAN_STATISTICS */ /* LAB09_BEFORE */
       b.booking_id, f.flight_no, f.origin, f.dest, b.booked_at, b.fare
FROM   bookings b
JOIN   flights f ON f.flight_id = b.flight_id
WHERE  b.customer_id = 500
ORDER  BY b.booked_at DESC;

-- 태그로 방금 실행한 쿼리의 SQL_ID 를 찾아 실행계획을 봅니다.
-- (GUI 도구는 사이사이 내부 쿼리를 실행하므로 NULL, NULL 대신 SQL_ID 를 씁니다)
SELECT p.plan_table_output
FROM   (SELECT sql_id, child_number
        FROM   v$sql
        WHERE  sql_text LIKE 'SELECT /*+ GATHER_PLAN_STATISTICS */ /* LAB09_BEFORE */%'
        ORDER  BY last_active_time DESC
        FETCH FIRST 1 ROW ONLY) q,
       TABLE(DBMS_XPLAN.DISPLAY_CURSOR(q.sql_id, q.child_number, 'ALLSTATS LAST')) p;

-- [인덱스 설계] 검색 조건(customer_id) + 정렬(booked_at) 을 함께 고려
CREATE INDEX ix_bookings_customer_date ON bookings (customer_id, booked_at DESC);
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'BOOKINGS');

-- [인덱스 적용 후] 같은 쿼리 재실행
SELECT /*+ GATHER_PLAN_STATISTICS */ /* LAB09_AFTER */
       b.booking_id, f.flight_no, f.origin, f.dest, b.booked_at, b.fare
FROM   bookings b
JOIN   flights f ON f.flight_id = b.flight_id
WHERE  b.customer_id = 500
ORDER  BY b.booked_at DESC;

-- 태그로 방금 실행한 쿼리의 SQL_ID 를 찾아 실행계획을 봅니다.
-- (GUI 도구는 사이사이 내부 쿼리를 실행하므로 NULL, NULL 대신 SQL_ID 를 씁니다)
SELECT p.plan_table_output
FROM   (SELECT sql_id, child_number
        FROM   v$sql
        WHERE  sql_text LIKE 'SELECT /*+ GATHER_PLAN_STATISTICS */ /* LAB09_AFTER */%'
        ORDER  BY last_active_time DESC
        FETCH FIRST 1 ROW ONLY) q,
       TABLE(DBMS_XPLAN.DISPLAY_CURSOR(q.sql_id, q.child_number, 'ALLSTATS LAST')) p;

-- 기록할 것: 적용 전후의 접근 방식(TABLE ACCESS FULL → INDEX RANGE SCAN),
--            Buffers, A-Time, 정렬(SORT ORDER BY) 단계가 사라졌는지 여부
