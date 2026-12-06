-- =====================================================================
-- 07. 복구 결과 검증
-- 실행 계정: LAB
--   docker exec -it oracle-free sqlplus lab@//localhost:1521/FREEPDB1
-- 05 스크립트 1단계에서 기록한 값과 비교합니다.
-- =====================================================================

-- 1) 테이블이 돌아왔는지, 건수와 합계가 장애 전과 같은지
SELECT COUNT(*) AS bookings_after FROM bookings;
SELECT SUM(fare) AS fare_sum_after FROM bookings;

-- 2) 관계 정합성: 없는 고객·항공편을 가리키는 예약이 0건이어야 함
SELECT COUNT(*) AS orphan_flight
FROM   bookings b
WHERE  NOT EXISTS (SELECT 1 FROM flights f WHERE f.flight_id = b.flight_id);

SELECT COUNT(*) AS orphan_customer
FROM   bookings b
WHERE  NOT EXISTS (SELECT 1 FROM customers c WHERE c.customer_id = b.customer_id);

-- 3) 제약조건이 모두 살아 있는지 (STATUS 가 ENABLED)
SELECT constraint_name, constraint_type, status
FROM   user_constraints
WHERE  table_name = 'BOOKINGS'
ORDER  BY constraint_type;

-- 4) RMAN 작업 이력과 소요 시간 (SYS 계정에서 실행)
--   docker exec -it oracle-free sqlplus / as sysdba
-- SELECT operation, status,
--        TO_CHAR(start_time, 'HH24:MI:SS') AS started,
--        TO_CHAR(end_time,   'HH24:MI:SS') AS ended,
--        ROUND((end_time - start_time) * 86400) AS seconds
-- FROM   v$rman_status
-- WHERE  start_time > SYSDATE - 1
-- ORDER  BY start_time;
