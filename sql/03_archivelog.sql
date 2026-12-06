-- =====================================================================
-- 03. ARCHIVELOG 모드 전환 (특정 시점 복구의 전제 조건)
-- 실행 위치: PowerShell
--   docker exec -it oracle-free sqlplus / as sysdba
-- 실행 계정: SYS (CDB 루트)
-- 주의: DB를 잠시 내렸다 올립니다. 실습 DB에서만 실행합니다.
-- =====================================================================

-- 1) 현재 모드 확인 (No Archive Mode 이면 전환 필요)
ARCHIVE LOG LIST

-- 2) PDB 로컬 UNDO 확인: TRUE 여야 PDB 단위 특정 시점 복구가 단순합니다.
SELECT property_value AS local_undo_enabled
FROM   database_properties
WHERE  property_name = 'LOCAL_UNDO_ENABLED';

-- 3) ARCHIVELOG 모드로 전환
SHUTDOWN IMMEDIATE
STARTUP MOUNT
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;

-- 4) PDB 열기, 재시작 후에도 열린 상태 유지
--    이미 열려 있으면 ORA-65019 가 나오며, 무시해도 됩니다.
ALTER PLUGGABLE DATABASE FREEPDB1 OPEN;
ALTER PLUGGABLE DATABASE FREEPDB1 SAVE STATE;

-- 5) 전환 결과 확인 (Archive Mode 로 바뀌어야 함)
ARCHIVE LOG LIST
SELECT log_mode FROM v$database;
SELECT name, open_mode FROM v$pdbs;

-- 컨테이너가 멈췄다면 PowerShell에서: docker start oracle-free
