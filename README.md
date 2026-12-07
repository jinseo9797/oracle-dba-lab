# Oracle DBA Lab

> **Oracle AI Database 26ai Free 환경에서 백업·특정 시점 복구, Data Pump, 실행계획 분석, 블로킹 대응 실습**

Docker로 Oracle AI Database 26ai Free를 구성하고, 가상 항공 예약 데이터(예약 30만 건)로 운영 업무를 실습한 개인 프로젝트입니다. 장애를 직접 만들고, 백업으로 복구한 뒤 데이터가 원래대로 돌아왔는지 다시 조회해 확인합니다.

## 주요 결과

| 항목 | 실습 결과 |
|---|---|
| 환경 구성 | CDB·PDB 구조 확인, 테이블스페이스·사용자 분리, 데이터 31.2만 건 적재, 제약조건 위반 2건 거부 확인 |
| RMAN 백업 | `BACKUP DATABASE PLUS ARCHIVELOG` 19초, `RESTORE DATABASE VALIDATE`로 백업 검사 |
| 특정 시점 복구 (PITR) | 예약 테이블(30만 건) `DROP ... PURGE` 후 SCN 기준 PDB 복구, RESTORE·RECOVER 8초 |
| 복구 검증 | 건수·운임 합계 장애 전과 일치, 고아 예약 0건, 제약조건 11개 모두 ENABLED |
| Data Pump 이관 | 진행 예정 |
| 인덱스 튜닝 | 진행 예정 |
| 블로킹 대응 | 진행 예정 |

> 수치는 로컬 실습의 측정값입니다. 다른 환경에서 같은 결과가 보장되지는 않습니다.

## 상세 실습 보고서

| 보고서 | 주요 내용 | 상태 |
|---|---|---|
| [01. 환경 구성과 CDB·PDB 구조](docs/01_setup.md) | 컨테이너 DB 구조, 테이블스페이스, 사용자·권한 | 완료 |
| [02. RMAN 백업과 특정 시점 복구](docs/02_rman_pitr.md) | ARCHIVELOG 전환, 전체 백업, 테이블 삭제 장애 복구 | 완료 |
| [03. Data Pump 스키마 이관](docs/03_datapump.md) | expdp·impdp, 원본·사본 데이터 비교 | 대기 |
| [04. 실행계획 분석과 블로킹 대응](docs/04_tuning_blocking.md) | DBMS_XPLAN 전후 비교, v$session 원인 세션 추적 | 대기 |

## 사용 기술

**Oracle AI Database 26ai Free** · Docker Desktop · SQL*Plus · RMAN · Data Pump

성능 확인: `DBMS_XPLAN.DISPLAY_CURSOR` (ALLSTATS LAST)
상태 확인: `v$session`, `v$lock`, `v$rman_status`

## 프로젝트 구성

```text
oracle-dba-lab/
├── README.md
├── docs/                         # 단계별 실습 보고서
│   └── screenshots/              # 실행 결과 이미지
└── sql/
    ├── 01_setup.sql              # 테이블스페이스·사용자·권한
    ├── 02_schema_data.sql        # 스키마 생성, 가상 데이터 적재, 제약조건 검증
    ├── 03_archivelog.sql         # ARCHIVELOG 모드 전환
    ├── 04_rman_backup.rman       # RMAN 전체 백업과 검사
    ├── 05_pitr_scenario.sql      # 장애 시나리오 (테이블 삭제)
    ├── 06_pitr_restore.rman      # PDB 특정 시점 복구
    ├── 07_restore_validation.sql # 복구 결과 검증
    ├── 08_datapump.sql           # Data Pump 내보내기·가져오기
    ├── 09_index_plan.sql         # 실행계획 전후 비교
    └── 10_blocking.sql           # 블로킹 재현과 해소
```

## 실습 환경

```powershell
docker pull container-registry.oracle.com/database/free:latest

$env:ORACLE_PWD = Read-Host "Oracle 비밀번호"
docker run -d --name oracle-free -p 127.0.0.1:1521:1521 `
  -e ORACLE_PWD="$env:ORACLE_PWD" `
  -v oracle_data:/opt/oracle/oradata `
  container-registry.oracle.com/database/free:latest
```

- CDB: `FREE` / 실습용 PDB: `FREEPDB1` / 포트: 1521
- 비밀번호는 실행할 때 입력하며 GitHub에 올리지 않습니다.

## 실행 순서

| 순서 | 스크립트 | 실행 도구 |
|---|---|---|
| 1 | `01` → `02` 환경 구성과 데이터 적재 | VS Code (SQL Developer 확장) |
| 2 | `03` ARCHIVELOG 전환 | 터미널 `sqlplus / as sysdba` (DB 재시작 필요) |
| 3 | `04` 전체 백업 | 터미널 `rman target /` |
| 4 | `05` 장애 발생 (SCN 기록) | VS Code |
| 5 | `06` 특정 시점 복구 | 터미널 `rman target /` |
| 6 | `07` 복구 검증 | VS Code |
| 7 | `08` Data Pump | VS Code (SQL 부분) + 터미널 (`expdp`·`impdp`) |
| 8 | `09`, `10` 튜닝과 블로킹 | VS Code (블로킹은 연결 2~3개) |

터미널 명령은 PowerShell에서 `docker exec -it oracle-free` 를 앞에 붙여 실행합니다.
각 스크립트 맨 위에 실행 위치와 계정을 적어 두었습니다. 파일 전체를 한 번에 실행하는 설치 도구가 아니라, 단계별로 실행하며 결과를 확인하는 실습 기록입니다.

## 실습 범위와 한계

- 가상 데이터를 사용한 로컬 실습으로, 실제 서비스 성능을 대표하지 않습니다.
- 백업 파일이 DB와 같은 Docker 볼륨에 저장됩니다. 실제 운영에서는 백업을 다른 저장소에 보관해야 합니다.
- Free 에디션에는 자원 제한이 있고 Data Guard 등 일부 기능이 없어, 이중화 실습은 포함하지 않았습니다.
- AWR 등 별도 라이선스가 필요한 진단 기능은 사용하지 않았습니다.
- 실습 스크립트 초안과 보고서 정리에 AI의 도움을 받았으며, 모든 명령은 직접 실행해 결과를 확인했습니다.
