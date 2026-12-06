-- =====================================================================
-- 01. 실습 환경 구성: PDB 확인, 테이블스페이스, 사용자, 권한
-- 실행 위치: PowerShell
--   docker exec -it oracle-free sqlplus / as sysdba
-- 실행 계정: SYS (CDB 루트에서 접속한 뒤 PDB로 전환)
-- =====================================================================

-- 1) CDB / PDB 구조 확인
SHOW CON_NAME
SELECT con_id, name, open_mode FROM v$pdbs;

-- 2) 실습용 PDB로 전환
ALTER SESSION SET CONTAINER = FREEPDB1;
SHOW CON_NAME

-- 3) 기존 데이터 파일 위치 확인
--    아래 CREATE TABLESPACE의 경로를 이 결과와 같은 폴더로 맞춥니다.
SELECT tablespace_name, file_name FROM dba_data_files ORDER BY tablespace_name;

-- 4) 실습용 테이블스페이스
CREATE TABLESPACE lab_data
  DATAFILE '/opt/oracle/oradata/FREE/FREEPDB1/lab_data01.dbf'
  SIZE 200M AUTOEXTEND ON NEXT 50M MAXSIZE 2G;

-- 5) 실습 사용자 (비밀번호는 실행할 때 입력)
CREATE USER lab IDENTIFIED BY "&lab_password"
  DEFAULT TABLESPACE lab_data
  QUOTA UNLIMITED ON lab_data;

GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE PROCEDURE TO lab;

-- 실행계획(DBMS_XPLAN)과 세션 조회(v$session)를 위한 읽기 권한
GRANT SELECT_CATALOG_ROLE TO lab;

-- 6) 읽기 전용 사용자 (테이블 권한은 02 스크립트에서 부여)
CREATE USER lab_read IDENTIFIED BY "&read_password";
GRANT CREATE SESSION TO lab_read;

-- 7) 결과 확인
SELECT username, default_tablespace, account_status
FROM   dba_users
WHERE  username IN ('LAB', 'LAB_READ');

SELECT tablespace_name, ROUND(bytes / 1024 / 1024) AS size_mb, autoextensible
FROM   dba_data_files
WHERE  tablespace_name = 'LAB_DATA';
