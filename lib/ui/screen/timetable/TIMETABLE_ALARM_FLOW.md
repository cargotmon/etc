# ETC TimeTable Alarm Flow

## 개요

ETC 앱의 하루일과(TimeTable)는 Flutter에서 관리하고,
실제 알람 실행은 Android Kotlin AlarmManager가 담당한다.

구조:
Flutter
|
| MethodChannel
|
Android Kotlin
|
| AlarmManager
|
DailyBatchReceiver / AlarmReceiver
|
| Widget Broadcast
|
HomeWidgetProvider
|
Android Widget



---

# 1. TimeTable 데이터 구조

SQLite 테이블:

주요 컬럼:

|컬럼|설명|
|-|-|
|sn|알람 ID|
|uuid|고유 UUID|
|userid|사용자|
|time|실행시간 HH:mm|
|title|제목|
|memo|내용|
|mon~sun|반복요일|
|alarm_yn|알람 사용 여부|


예: 06:30
약 먹기
월~금
alarm_yn = 1


---

# 2. 타임테이블 추가
파일: lib/ui/screen/timetable/timetable_add_screen.dart


저장 흐름:
사용자 입력
↓
insertTimeTable()
↓
sn 생성
↓
AlarmService.schedule()
↓
Android AlarmManager 등록



코드:

```dart
final sn =
await DatabaseHelper.instance.insertTimeTable(data);


if(alarmYn){

 await AlarmService.schedule(
   id: sn,
   hour: selectedTime.hour,
   minute: selectedTime.minute,
   title:title,
   body:memo,
 );

}
```

3. Flutter AlarmService

파일:
lib/service/alarm_service.dart

역할:

Flutter와 Android 연결 담당.

MethodChannel

```dart
static const MethodChannel _channel =
MethodChannel('kr.lsj.etc/alarm');
```

개별 알람 등록

호출:

AlarmService.schedule()

전달값:

id
hour
minute
title
body


Android 전달:

MethodChannel
|
|
schedule


4. Android MainActivity

파일:

android/app/src/main/kotlin/.../MainActivity.kt

MethodChannel 수신:

"schedule" -> {

}

동작:

AlarmManager 생성

Intent
|
AlarmReceiver

PendingIntent 생성

setExactAndAllowWhileIdle()

5. Daily Batch

목적:

매일 새벽 4시:

오늘 반복 일정 확인
알람 재등록
위젯 초기화

호출 위치:

Flutter main.dart

실행:

await AlarmService.scheduleDailyBatch();

Android:

scheduleDailyBatch()

등록:

04:00
|
DailyBatchReceiver
6. DailyBatchReceiver

파일:

DailyBatchReceiver.kt

실행 흐름:

새벽 4시
|
BroadcastReceiver 실행
|
오늘 TimeTable 조회
|
AlarmScheduler.schedule()
|
각 일정 Alarm 등록
|
Widget 업데이트 Broadcast
7. Widget 업데이트

DailyBatchReceiver 마지막:

val intent =
Intent(
context,
HomeWidgetProvider::class.java
)


intent.action =
AppWidgetManager.ACTION_APPWIDGET_UPDATE


context.sendBroadcast(intent)

결과:

DailyBatchReceiver

      ↓

HomeWidgetProvider

      ↓

RemoteViews update

      ↓

바탕화면 위젯 변경
8. HomeWidgetProvider

파일:

HomeWidgetProvider.kt

역할:

Android 위젯 화면 담당.

수신:

APPWIDGET_UPDATE

처리:

SharedPreferences 읽기

오늘 날짜 확인

약 복용 여부 표시

RemoteViews 갱신

9. 현재 알람 구조
   자동 등록
   앱 실행
   |
   DailyBatch 예약
   |
   매일 04:00
   |
   오늘 일정 조회
   |
   AlarmManager 등록
   수동 등록

현재 유지:

타임테이블 화면
|
알람 아이콘 버튼
|
AlarmService.registerTimeTables()
|
전체 알람 등록
10. 수정 시 주의사항
    알람 ID

반드시:

sn

사용.

PendingIntent requestCode와 동일해야 함.

Android 권한

AndroidManifest.xml:

<uses-permission
android:name="android.permission.SCHEDULE_EXACT_ALARM"/>


<uses-permission
android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
현재 구현 상태

완료:

TimeTable DB
TimeTable 추가
Flutter AlarmService
Android AlarmManager
AlarmReceiver
DailyBatchReceiver
새벽 4시 Batch
Widget 강제 업데이트

추후:

수정 화면 알람 재등록
재부팅 후 알람 복구
알람 중복 방지
위젯 디자인 개선

파일 위치 추천:


etc/
├─ android/
│
├─ lib/
│
├─ flutter/
│ └─ TIMETABLE_ALARM_FLOW.md ← 여기
│
└─ pubspec.yaml