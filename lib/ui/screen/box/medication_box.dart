import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // 진동용
import 'package:etc/server/control/database_helper.dart';
import 'package:home_widget/home_widget.dart';
import 'package:uuid/uuid.dart';
import 'package:etc/ui/screen/setting/tile_settings_manager.dart';

class MedicationBox extends StatefulWidget {
  final String userId;
  final String date;
  final String id; // "med1", "med2", "med3"
  final String title;

  const MedicationBox({
    super.key,
    required this.userId,
    required this.date,
    required this.id,
    this.title = "약 복용",
  });

  @override
  State<MedicationBox> createState() => _MedicationBoxState();
}

// SingleTickerProviderStateMixin를 추가해야 애니메이션 컨트롤러가 작동합니다.
class _MedicationBoxState extends State<MedicationBox> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animX;
  late Animation<double> _animY;

  String medTime = "";
  String customTitle = "";
  bool isLoading = true;

  String get column {
    if (widget.id == "med2") return "med_time2";
    if (widget.id == "med3") return "med_time3";
    return "med_time1";
  }

  Color get activeColor {
    if (widget.id == "med1") return Colors.cyanAccent;
    if (widget.id == "med2") return Colors.orangeAccent;
    if (widget.id == "med3") return Colors.lightGreenAccent;
    return Colors.white;
  }

  @override
  void didUpdateWidget(covariant MedicationBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 부모(Dashboard)에서 전달해주는 날짜가 바뀌면 데이터를 다시 로드합니다.
    if (oldWidget.date != widget.date || oldWidget.userId != widget.userId) {
      setState(() => isLoading = true); // 로딩 표시
      _loadAllData(); // DB에서 해당 날짜 데이터 다시 가져오기
    }
  }

  @override
  void initState() {
    super.initState();

    // 1. 애니메이션 설정 (Late Error 방지를 위해 상단 배치)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _animX = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.25), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 1.25, end: 0.75), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 0.75, end: 1.15), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 0.95), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.05), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 1.05, end: 1.0), weight: 25),
    ]).animate(_controller);

    _animY = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.75), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.75, end: 1.25), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 1.25, end: 0.85), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 0.85, end: 1.05), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 1.05, end: 0.95), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.0), weight: 25),
    ]).animate(_controller);

    _loadAllData();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final result = await db.query("daily_logs", columns: [column], where: "userid=? AND date=?", whereArgs: [widget.userId, widget.date]);
      final names = await TileSettingsManager.getCustomNames();
      String defaultName = "약 ${widget.id.replaceAll('med', '')}";

      if (mounted) {
        setState(() {
          medTime = result.isNotEmpty ? (result.first[column]?.toString() ?? "") : "";
          customTitle = names[widget.id] ?? defaultName;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> handleSave() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final exists = await db.query("daily_logs", where: "userid=? AND date=?", whereArgs: [widget.userId, widget.date]);

      if (exists.isEmpty) {
        await db.insert("daily_logs", {"uuid": const Uuid().v4(), "userid": widget.userId, "date": widget.date, column: medTime});
      } else {
        await db.update("daily_logs", {column: medTime}, where: "userid=? AND date=?", whereArgs: [widget.userId, widget.date]);
      }

      // if (widget.id == "med1") {
      //   final String displayTime = (medTime == null || medTime.isEmpty) ? "" : medTime;
      //
      //   // 📝 로그 추가: 실제로 저장하려는 값이 무엇인지 확인
      //   debugPrint("📢 [WIDGET_SEND] 저장 시도 데이터: $displayTime (id: ${widget.id})");
      //
      //   await HomeWidget.saveWidgetData<String>('med_time', displayTime);
      //   await HomeWidget.updateWidget(
      //       name: 'HomeWidgetProvider',
      //       androidName: 'HomeWidgetProvider'
      //   );
      //
      //   debugPrint("📢 [WIDGET_SEND] 업데이트 신호 발송 완료");
      // }
      if (widget.id == "med1") {
        // 1. 복용 시간 저장
        await HomeWidget.saveWidgetData<String>('med_time', medTime);
        // 2. ⭐ 오늘 날짜 저장 (Kotlin의 lastUpdateDate와 일치해야 함)
        await HomeWidget.saveWidgetData<String>('last_update_date', widget.date);

        await HomeWidget.updateWidget(
          name: 'HomeWidgetProvider',
          androidName: 'HomeWidgetProvider',
        );
      }

    } catch (e) {
      debugPrint("❌ 저장 에러: $e");
    }
  }

  void handleTap() {
    HapticFeedback.mediumImpact();
    _controller.forward(from: 0.0);

    if (medTime.isEmpty) {
      final now = DateTime.now();
      setState(() => medTime = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}");
      handleSave();
    } else {
      showActionDialog();
    }
  }

  void showActionDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("💊 $customTitle 기록 관리"),
        content: Text("현재 기록된 시간: $medTime\n기록을 관리하시겠습니까?"),
        actions: [
          TextButton(onPressed: () { Navigator.pop(ctx); setState(() => medTime = ""); handleSave(); }, child: const Text("기록 삭제", style: TextStyle(color: Colors.redAccent))),
          TextButton(onPressed: () async {
            Navigator.pop(ctx);
            final String? picked = await _pickTime(context, medTime);
            if (picked != null) { setState(() => medTime = picked); handleSave(); }
          }, child: const Text("시간 수정")),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("닫기")),
        ],
      ),
    );
  }

  Future<String?> _pickTime(BuildContext context, String initial) async {
    int h = TimeOfDay.now().hour;
    int m = TimeOfDay.now().minute;
    if (initial.contains(":")) {
      final parts = initial.split(":");
      h = int.parse(parts[0]); // ⭐ 리스트 인덱스 수정
      m = int.parse(parts[1]); // ⭐ 리스트 인덱스 수정
    }
    final TimeOfDay? picked = await showTimePicker(context: context, initialTime: TimeOfDay(hour: h, minute: m));
    if (picked != null) return "${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}";
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: handleTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Transform.scale(
          scaleX: _animX.value,
          scaleY: _animY.value,
          child: child,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: activeColor.withOpacity(0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: medTime.isEmpty ? Colors.white10 : activeColor.withOpacity(0.3)),
          ),
          child: isLoading
              ? const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)))
              : Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(medTime.isEmpty ? Icons.medication_outlined : Icons.medication_liquid, color: medTime.isEmpty ? Colors.white30 : activeColor, size: 28),
              const SizedBox(height: 6),
              Text(widget.title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 10), overflow: TextOverflow.ellipsis),
              Text(medTime.isEmpty ? "미복용" : medTime, style: TextStyle(color: medTime.isEmpty ? Colors.white24 : activeColor, fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}
