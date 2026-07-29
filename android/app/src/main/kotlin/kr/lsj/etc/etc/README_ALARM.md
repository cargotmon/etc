## Change Log

### 2026-07-24
- CRUD 완료
- Notification 구현
- AlarmScheduler 분리
- DailyBatchReceiver 추가

### 예정
- BootReceiver
- Widget Update
- Repeat Alarm





# ETC Alarm System

작성일 : 2026-07

---

# 구조

Flutter(UI)
│
▼
AlarmService(MethodChannel)
│
▼
MainActivity
│
├── AlarmScheduler.schedule()
├── AlarmScheduler.cancel()
└── AlarmScheduler.scheduleDailyBatch()

Android
│
├── AlarmReceiver
├── DailyBatchReceiver
├── BootReceiver
└── DatabaseHelper

SQLite
└── time_table

---

# 역할

## AlarmService.dart

Flutter에서 Android MethodChannel 호출

지원 메소드

- schedule
- cancel
- scheduleDailyBatch

---

## MainActivity.kt

Flutter MethodChannel 진입점

현재 역할

- Flutter 호출 수신
- AlarmScheduler 호출
- DailyBatch 예약

실제 알람 등록 로직은 없음.

---

## AlarmScheduler.kt

알람 엔진

기능

- schedule()
- cancel()

향후

- update()
- reschedule()

추가 가능

---

## AlarmReceiver.kt

실제 알람 발생

동작

AlarmManager
↓

AlarmReceiver

↓

Notification 생성

↓

사용자에게 알림 표시

향후

- Widget Update
- 다음 알람 재등록

추가 예정

---

## DailyBatchReceiver.kt

매일 새벽 04:00 실행

역할

1. 오늘 알람 조회
2. AlarmScheduler 등록
3. 위젯 업데이트
4. 내일 새벽 4시 재예약

---

## BootReceiver.kt

휴대폰 재부팅 후 실행

역할

- DailyBatch 재예약
- 오늘 알람 복구

---

## DatabaseHelper.kt

SQLite 접근

사용 메소드

- getTodayTimeTables()

요일을 계산하여

오늘 등록해야 하는 알람만 반환

---

## TimeTable.kt

SQLite 모델

```
sn
uuid
userid
time
title
memo

mon
tue
wed
thu
fri
sat
sun

alarmYn
```

---

# 알람 등록 흐름

Flutter

↓

AlarmService.registerTimeTables()

↓

MethodChannel

↓

MainActivity

↓

AlarmScheduler.schedule()

↓

AlarmManager

↓

AlarmReceiver

↓

Notification

---

# 자동 등록 흐름

앱 시작

↓

scheduleDailyBatch()

↓

매일 04:00

↓

DailyBatchReceiver

↓

DatabaseHelper.getTodayTimeTables()

↓

AlarmScheduler.schedule()

↓

오늘 알람 등록 완료

---

# 삭제 흐름

Flutter

↓

deleteTimeTable()

↓

AlarmService.cancel(id)

↓

AlarmScheduler.cancel(id)

↓

AlarmManager.cancel()

---

# 향후 예정

□ AlarmReceiver에서 다음날 알람 자동 등록

□ Widget 자동 업데이트

□ BootReceiver 자동 복구

□ 알람 클릭 시 특정 화면 이동

□ Notification Action 버튼 추가

□ Snooze(5분 후 다시)

□ Repeat 간격(매시간, 매주)

---

# 현재 구조

Flutter(UI)

↓

MethodChannel

↓

MainActivity

↓

AlarmScheduler

↓

AlarmManager

↓

AlarmReceiver

↓

Notification

-----------------------------------------

새벽 4시

↓

DailyBatchReceiver

↓

DatabaseHelper

↓

AlarmScheduler

↓

AlarmManager
