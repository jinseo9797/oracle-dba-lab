-- =====================================================================
-- 10. 블로킹(잠금 대기) 재현과 해소
-- PowerShell 창 3개를 열어 세션 A, B, C 를 각각 실행합니다.
--   A, B: docker exec -it oracle-free sqlplus lab@//localhost:1521/FREEPDB1
--   C   : docker exec -it oracle-free sqlplus / as sysdba
-- =====================================================================

-- [세션 A] 행을 수정하고 COMMIT 하지 않음 (잠금 보유)
UPDATE bookings SET status = 'CANCELLED' WHERE booking_id = 1;
SELECT SYS_CONTEXT('USERENV', 'SID') AS my_sid FROM dual;

-- [세션 B] 같은 행 수정 시도 → 응답 없이 대기하면 정상
SELECT SYS_CONTEXT('USERENV', 'SID') AS my_sid FROM dual;
UPDATE bookings SET fare = fare + 1000 WHERE booking_id = 1;

-- [세션 C] 누가 누구를 막고 있는지 확인
ALTER SESSION SET CONTAINER = FREEPDB1;

SELECT sid, serial#, username, blocking_session, event,
       seconds_in_wait, sql_id
FROM   v$session
WHERE  blocking_session IS NOT NULL;

-- 막고 있는 세션(A)의 정보와 마지막 SQL
SELECT s.sid, s.serial#, s.username, s.status, s.machine, q.sql_text
FROM   v$session s
LEFT   JOIN v$sql q ON q.sql_id = s.prev_sql_id AND q.child_number = s.prev_child_number
WHERE  s.sid IN (SELECT blocking_session FROM v$session WHERE blocking_session IS NOT NULL);

-- 잠금 종류 확인 (TX = 행 잠금)
SELECT sid, type, lmode, request, block
FROM   v$lock
WHERE  type IN ('TX', 'TM')
ORDER  BY sid;

-- [해소 방법 1: 권장] 세션 A 에서 ROLLBACK 또는 COMMIT
-- ROLLBACK;

-- [해소 방법 2: 응답이 없는 세션일 때만] 세션 C 에서 강제 종료
-- ALTER SYSTEM KILL SESSION '<sid>,<serial#>' IMMEDIATE;

-- [세션 C] 해소 확인: 0건이어야 함
SELECT COUNT(*) AS blocked_sessions FROM v$session WHERE blocking_session IS NOT NULL;

-- [세션 B] 대기가 풀리면 B 의 UPDATE 가 끝납니다. 실습이므로 되돌립니다.
-- ROLLBACK;
