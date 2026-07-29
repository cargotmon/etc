// TODO Implement this library.
// lib/time_plan_model.dart
class TimePlan {
  final int id;          // 알람 고유 ID (예: 700, 1200, 999 등)
  final String title;    // 계획 제목 (예: "아침 기상 계획")
  final String body;     // 폰 상단바에 띄울 안내 문구
  final int hour;        // 24시간제 '시' (0 ~ 23)
  final int minute;      // '분' (0 ~ 59)

  TimePlan({
    required this.id,
    required this.title,
    required this.body,
    required this.hour,
    required this.minute,
  });
}
