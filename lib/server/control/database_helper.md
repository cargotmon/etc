# DatabaseHelper SQLite 관리 문서

프로젝트 : ETC (Emotion Trash Can)
DB : SQLite
관리 클래스 : DatabaseHelper.dart

---

# 1. Database Version

현재 DB Version 3


---

# 2. 테이블 구성

## 2.1 daily_logs

하루 감정 및 생활 기록

```sql
CREATE TABLE daily_logs (
    sn INTEGER PRIMARY KEY AUTOINCREMENT,

    uuid TEXT NOT NULL UNIQUE,

    userid TEXT NOT NULL,

    date TEXT NOT NULL,

    memo TEXT,

    med_time1 TEXT,
    med_time2 TEXT,
    med_time3 TEXT,

    weather TEXT,

    mood TEXT,

    expense_data TEXT,

    create_dttm TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    UNIQUE(date, userid)
);