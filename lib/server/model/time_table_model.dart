class TimeTableModel {
  int? sn;

  String uuid;
  String time;
  String title;
  String? memo;

  bool mon;
  bool tue;
  bool wed;
  bool thu;
  bool fri;
  bool sat;
  bool sun;

  bool alarmYn;


  TimeTableModel({
    this.sn,
    required this.uuid,
    required this.time,
    required this.title,
    this.memo,

    this.mon = true,
    this.tue = true,
    this.wed = true,
    this.thu = true,
    this.fri = true,
    this.sat = true,
    this.sun = true,

    this.alarmYn = true,
  });
}