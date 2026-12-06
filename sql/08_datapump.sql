-- =====================================================================
-- 08. Data Pump: 스키마 내보내기와 다른 스키마로 가져오기
-- =====================================================================

-- [1단계] PowerShell: 덤프 파일을 둘 폴더를 컨테이너 안에 만들기
--   docker exec oracle-free mkdir -p /opt/oracle/oradata/dpdump

-- [2단계] SYS 계정에서 디렉터리 객체 만들기
--   docker exec -it oracle-free sqlplus / as sysdba
ALTER SESSION SET CONTAINER = FREEPDB1;
CREATE OR REPLACE DIRECTORY dp_dir AS '/opt/oracle/oradata/dpdump';
GRANT READ, WRITE ON DIRECTORY dp_dir TO lab;

-- [3단계] PowerShell: LAB 스키마 내보내기 (SYSTEM 비밀번호 = 컨테이너 생성 때 ORACLE_PWD)
--   docker exec -it oracle-free expdp system@//localhost:1521/FREEPDB1 `
--     schemas=LAB directory=DP_DIR dumpfile=lab.dmp logfile=lab_exp.log

-- [4단계] PowerShell: LAB_COPY 라는 새 스키마로 가져오기
--   docker exec -it oracle-free impdp system@//localhost:1521/FREEPDB1 `
--     directory=DP_DIR dumpfile=lab.dmp logfile=lab_imp.log remap_schema=LAB:LAB_COPY

-- [5단계] SYS 또는 SYSTEM 계정(FREEPDB1)에서 원본과 사본 비교
SELECT owner, table_name, num_rows
FROM   dba_tables
WHERE  owner IN ('LAB', 'LAB_COPY')
ORDER  BY table_name, owner;

-- 통계 값(num_rows)이 아니라 실제 건수로 비교
SELECT (SELECT COUNT(*) FROM lab.bookings)      AS src_bookings,
       (SELECT COUNT(*) FROM lab_copy.bookings) AS copy_bookings
FROM   dual;

-- 내용까지 같은지: 양방향 차이가 모두 0건이어야 함
SELECT COUNT(*) AS only_in_src  FROM (SELECT * FROM lab.bookings      MINUS SELECT * FROM lab_copy.bookings);
SELECT COUNT(*) AS only_in_copy FROM (SELECT * FROM lab_copy.bookings MINUS SELECT * FROM lab.bookings);

-- 실습이 끝나면 사본 정리
-- DROP USER lab_copy CASCADE;
