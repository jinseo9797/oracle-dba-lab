# 01. 환경 구성과 CDB·PDB 구조

## 목적

Oracle의 멀티테넌트 구조(CDB와 PDB)를 확인하고, 실습용 테이블스페이스·사용자·권한을 직접 만든다.

## 진행 방식

1. CDB 루트에서 `v$pdbs`로 PDB 목록과 상태를 확인했습니다.
2. `FREEPDB1`에 테이블스페이스 `LAB_DATA`를 만들었습니다.
3. 실습 사용자 `LAB`과 읽기 전용 사용자 `LAB_READ`를 만들고 권한을 나눴습니다.
4. 가상 항공 예약 스키마(고객·항공편·예약)를 만들고 데이터를 적재했습니다.
5. 제약조건을 일부러 위반하는 INSERT를 실행해 규칙이 실제로 막는지 확인했습니다.

## 결과

| 항목 | 결과 |
|---|---|
| 적재 건수 | 고객 10,000 / 항공편 2,000 / 예약 300,000 |
| 출발지 = 도착지인 항공편 입력 | ORA-02290으로 거부 (체크 제약조건 `CK_FLIGHTS_ROUTE`) |
| 없는 항공편을 가리키는 예약 입력 | ORA-02291로 거부 (외래키) |

![적재 결과와 제약조건 검증](screenshots/01_load_result.png)

## 계정과 접속 위치

| 계정 | 역할 | 접속 방법 |
|---|---|---|
| SYS | CDB 전체 관리: 기동·종료, ARCHIVELOG 전환, 백업·복구 | 컨테이너 안 `sqlplus / as sysdba`, `rman target /` |
| SYSTEM | PDB 관리: 사용자 생성, 비밀번호 변경 | VS Code (SQL Developer 확장), 서비스 이름 `FREEPDB1` |
| LAB | 실습 데이터 소유자: 조회, 테이블 변경 | VS Code, 서비스 이름 `FREEPDB1` |

## 문제와 해결

| 증상 | 원인 | 해결 |
|---|---|---|
| SQL*Plus 안에서 `docker exec` 입력 시 SP2-0734 | PowerShell 명령을 SQL*Plus 프롬프트(`SQL>`)에 입력 | `exit`로 PowerShell로 나온 뒤 실행. 프롬프트(`PS>` / `SQL>` / `RMAN>`)로 현재 위치를 구분 |
| VS Code에서 LAB 접속 시 DBTS-02002 (사용자명 또는 비밀번호 오류) | 생성 시 설정된 비밀번호와 입력값 불일치 | SYSTEM 계정으로 `ALTER USER lab IDENTIFIED BY ... ACCOUNT UNLOCK` 실행 후 재접속 |
| RMAN에서 `SELECT COUNT(*) FROM bookings` 시 ORA-00942 (`SYS.BOOKINGS`) | RMAN은 CDB 루트에 SYS로 접속해 있어 PDB 안의 LAB 테이블이 보이지 않음 | 데이터 조회는 LAB 계정 연결에서 실행 |

## CDB와 PDB 정리 (내 말로)

- CDB:
- PDB:
- `ALTER SESSION SET CONTAINER`가 필요한 이유:

## 배운 점

- 같은 SQL이라도 어느 계정, 어느 컨테이너(CDB 루트 / PDB)에서 실행하느냐에 따라 결과가 달라진다.
- 데이터를 넣은 뒤 건수만 보지 않고, 제약조건 위반을 일부러 시도해 규칙이 실제로 작동하는지 확인했다.

**사용한 SQL:** [01_setup.sql](../sql/01_setup.sql) · [02_schema_data.sql](../sql/02_schema_data.sql)
