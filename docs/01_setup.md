# 01. 환경 구성과 CDB·PDB 구조

## 목적

Oracle의 멀티테넌트 구조(CDB와 PDB)를 확인하고, 실습용 테이블스페이스·사용자·권한을 직접 만든다.

## 진행 방식

1. CDB 루트에서 `v$pdbs`로 PDB 목록과 상태를 확인했습니다.
2. `FREEPDB1`로 전환해 테이블스페이스 `LAB_DATA`를 만들었습니다.
3. 실습 사용자 `LAB`과 읽기 전용 사용자 `LAB_READ`를 만들고 권한을 나눴습니다.
4. 가상 항공 예약 스키마를 만들고 데이터를 적재했습니다.

## 결과

| 항목 | 값 |
|---|---|
| PDB 목록과 상태 |  |
| 테이블스페이스 크기 |  |
| 적재 건수 (고객 / 항공편 / 예약) |  /  /  |
| 데이터 적재 소요 시간 |  |
| 제약조건 위반 테스트 | ORA-02290, ORA-02291 발생 여부 |

![PDB 목록](screenshots/01_pdbs.png)

## CDB와 PDB 정리 (내 말로)

- CDB:
- PDB:
- `ALTER SESSION SET CONTAINER`가 필요한 이유:

## 문제와 해결

- 

## 배운 점

- 

**사용한 SQL:** [01_setup.sql](../sql/01_setup.sql) · [02_schema_data.sql](../sql/02_schema_data.sql)
