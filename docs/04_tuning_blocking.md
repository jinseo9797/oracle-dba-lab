# 04. 실행계획 분석과 블로킹 대응

## 1. 실행계획과 인덱스

### 목적

특정 고객의 최근 예약 조회가 테이블 전체를 읽는지 확인하고, 인덱스 설계 후 읽는 블록 수가 얼마나 줄어드는지 측정한다.

### 결과

| 항목 | 인덱스 적용 전 | 인덱스 적용 후 |
|---|---|---|
| bookings 접근 방식 |  |  |
| Buffers (읽은 블록 수) |  |  |
| A-Time |  |  |
| 정렬 단계 (SORT ORDER BY) |  |  |

![적용 전 실행계획](screenshots/04_plan_before.png)
![적용 후 실행계획](screenshots/04_plan_after.png)

### 인덱스 설계 이유

- `(customer_id, booked_at DESC)` 순서로 만든 이유:

## 2. 블로킹 재현과 해소

### 목적

두 세션이 같은 행을 수정할 때 생기는 잠금 대기를 재현하고, `v$session`으로 원인 세션을 찾아 해소한다.

### 결과

| 항목 | 값 |
|---|---|
| 막고 있는 세션 (SID, SERIAL#) |  |
| 대기 중인 세션 (SID) |  |
| 대기 이벤트 |  |
| 대기 시간 |  |
| 해소 방법 | ROLLBACK / KILL SESSION |
| 해소 후 대기 세션 수 | 0 |

![블로킹 감지](screenshots/04_blocking_detect.png)
![블로킹 해소](screenshots/04_blocking_resolved.png)

### SQL Server 실습과 비교

[Forever RPG](https://github.com/jinseo9797/forever-rpg-mssql-dba)에서 같은 상황을 DMV로 분석했습니다.

| 구분 | SQL Server | Oracle |
|---|---|---|
| 대기 세션 조회 |  | `v$session.blocking_session` |
| 잠금 정보 |  | `v$lock` |
| 강제 종료 |  | `ALTER SYSTEM KILL SESSION` |

## 문제와 해결

- 

## 배운 점

- 

**사용한 SQL:** [09_index_plan.sql](../sql/09_index_plan.sql) · [10_blocking.sql](../sql/10_blocking.sql)
