# Chagebu Local (SQLite 기반 차계부)

## 개요

기존 MariaDB 기반 차계부(`ChagebuService`)를 Local SQLite 기반으로 전환하기 위한 작업.

기존 화면 디자인과 연비 계산 로직은 유지하고,

- 서버 데이터 동기화
- SQLite 저장
- Local 조회
- 기존 연비 대시보드 재사용

구조로 변경한다.

---

# 기존 구조

## MariaDB 방식
Flutter
|
| HTTP
v
get_car_efficiency.php
|
v
MariaDB chagebu
|
v
가공 데이터 반환
|
v
연비 대시보드 표시


기존 PHP에서 처리하던 내용:

- 차량별 그룹핑
- 이전 주행거리 계산
- trip_km 계산
- 주유량 계산
- 연비 계산
- 마지막 엔진오일 km 계산

---

# 변경 구조

## SQLite Local 방식


Flutter
|
+----------------+
| |
v v

ChagebuSyncService
|
|
v
get_chagebu_sync.php
|
|
v
MariaDB
|
|
v
SQLite chagebu

ChagebuLocalService
|
|
v
SQLite 조회
|
|
v
연비 계산
|
|
v
ChagebuLocalScreen


---

# 폴더 구조


chagebu_local/

├ chagebu_local_screen.dart
│
├ chagebu_local_service.dart
│
└ chagebu_sync_service.dart


---

# SQLite Table

## chagebu

```sql
CREATE TABLE chagebu (
    id INTEGER PRIMARY KEY AUTOINCREMENT,

    uuid TEXT NOT NULL UNIQUE,

    user_id TEXT,
    user_email NOT NULL,

    car_nm TEXT NOT NULL,

    dt TEXT,
    dttm TEXT NOT NULL,

    div TEXT NOT NULL,
    div2 TEXT,

    unit_price INTEGER DEFAULT 0,
    price INTEGER DEFAULT 0,

    km REAL DEFAULT 0,

    loc TEXT,
    remk TEXT,

    sync_yn TEXT NOT NULL DEFAULT 'N',
    sync_dt TEXT,

    update_dt TEXT,
    create_dt TEXT
);