# 02. RMAN 백업과 특정 시점 복구

## 목적

운영 중 테이블이 삭제된 상황을 가정하고, RMAN 백업과 아카이브 로그로 **삭제 직전 시점**까지 PDB를 복구할 수 있는지 확인한다.

## 진행 방식

1. ARCHIVELOG 모드로 전환했습니다.
2. `BACKUP DATABASE PLUS ARCHIVELOG`로 전체 백업을 받고 `RESTORE DATABASE VALIDATE`로 검사했습니다.
3. 장애 전 건수·합계와 SCN을 기록했습니다.
4. `DROP TABLE bookings PURGE`로 휴지통으로도 되살릴 수 없는 장애를 만들었습니다.
5. PDB를 닫고 기록한 SCN까지 복원·복구한 뒤 `OPEN RESETLOGS`로 열었습니다.
6. 건수·합계·관계 정합성·제약조건 상태를 장애 전과 비교했습니다.

## 결과

| 항목 | 장애 전 | 복구 후 |
|---|---:|---:|
| 예약 건수 |  |  |
| 운임 합계 |  |  |
| 고아 예약 (항공편 / 고객) | - | 0 / 0 |

| 항목 | 값 |
|---|---|
| 백업 크기 |  |
| 백업 소요 시간 |  |
| 복구 목표 SCN |  |
| 복구 소요 시간 (PDB 닫기 ~ OPEN RESETLOGS) |  |

![RMAN 백업](screenshots/02_rman_backup.png)
![복구 후 건수 비교](screenshots/02_restore_validation.png)

## 왜 이 방법을 썼는가

- PURGE를 붙인 이유:
- 시간이 아니라 SCN으로 복구한 이유:
- RESETLOGS가 필요한 이유:

## 문제와 해결

- 

## 배운 점

- 

## 한계

- 백업이 DB와 같은 Docker 볼륨에 있어, 디스크 자체가 손상되는 장애에는 대비하지 못합니다.
- PDB 전체가 SCN 시점으로 돌아가므로, 그 이후의 다른 변경도 함께 사라집니다.

**사용한 스크립트:** [03](../sql/03_archivelog.sql) · [04](../sql/04_rman_backup.rman) · [05](../sql/05_pitr_scenario.sql) · [06](../sql/06_pitr_restore.rman) · [07](../sql/07_restore_validation.sql)
