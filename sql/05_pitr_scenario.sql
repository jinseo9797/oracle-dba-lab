-- =====================================================================
-- 05. 장애 시나리오: 운영 중 테이블 삭제
-- 실행 순서가 중요합니다. 단계 번호대로 실행하고 결과를 기록합니다.
-- =====================================================================

-- [1단계] LAB 계정: 장애 전 데이터 건수 기록
--   docker exec -it oracle-free sqlplus lab@//localhost:1521/FREEPDB1
SELECT COUNT(*) AS bookings_before FROM bookings;
SELECT SUM(fare) AS fare_sum_before FROM bookings;

-- [2단계] SYS 계정(CDB 루트): 복구 목표 시점의 SCN 기록
--   docker exec -it oracle-free sqlplus / as sysdba
--   이 숫자를 보고서에 적어 두고 06_pitr_restore.rman 에 넣습니다.
SELECT current_scn, TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS') AS now FROM v$database;

-- 아카이브 로그로 넘겨서 SCN 이후 변경이 로그에 확실히 남게 합니다.
ALTER SYSTEM ARCHIVE LOG CURRENT;

-- [3단계] LAB 계정: 장애 발생 (실수로 테이블 삭제)
--   PURGE 를 붙여 휴지통(Recycle Bin)으로 되살릴 수 없게 합니다.
--   즉, 백업으로만 복구할 수 있는 상황을 만듭니다.
DROP TABLE bookings PURGE;

-- [4단계] LAB 계정: 장애 확인 (ORA-00942 가 나와야 함)
SELECT COUNT(*) FROM bookings;
