import 'package:flutter/material.dart';
import 'package:etc/server/control/database_helper.dart';
import 'package:uuid/uuid.dart';
import 'package:etc/core/tangle_wrapper.dart';

class WeatherTile extends StatefulWidget {
  final String userId;
  final String date;

  const WeatherTile({
    super.key,
    required this.userId,
    required this.date,
  });

  @override
  State<WeatherTile> createState() => _WeatherTileState();
}

class _WeatherTileState extends State<WeatherTile> {
  String weather = "";
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadWeather();
  }

  @override
  void didUpdateWidget(covariant WeatherTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.date != widget.date || oldWidget.userId != widget.userId) {
      setState(() => isLoading = true);
      loadWeather();
    }
  }

  Future<void> loadWeather() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final result = await db.query(
        "daily_logs",
        columns: ["weather"],
        where: "userid=? AND date=?",
        whereArgs: [widget.userId, widget.date],
      );

      if (mounted) {
        setState(() {
          weather = result.isNotEmpty ? (result.first["weather"]?.toString() ?? "") : "";
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> saveWeather(String val) async {
    try {
      final db = await DatabaseHelper.instance.database;
      final List<Map<String, dynamic>> exists = await db.query(
        "daily_logs",
        where: "userid=? AND date=?",
        whereArgs: [widget.userId, widget.date],
      );

      if (exists.isEmpty) {
        await db.insert("daily_logs", {
          "uuid": const Uuid().v4(),
          "userid": widget.userId,
          "date": widget.date,
          "weather": val,
        });
      } else {
        await db.update(
          "daily_logs",
          {"weather": val},
          where: "userid=? AND date=?",
          whereArgs: [widget.userId, widget.date],
        );
      }
      setState(() => weather = val);
    } catch (e) {
      debugPrint("❌ [WeatherTile] 저장 에러: $e");
    }
  }

  IconData getWeatherIcon(String weatherText) {
    if (weatherText.isEmpty) return Icons.add_circle_outline;
    if (weatherText.contains('비') || weatherText.contains('흐림')) return Icons.umbrella;
    if (weatherText.contains('춥') || weatherText.contains('겨울')) return Icons.ac_unit;
    if (weatherText.contains('맑음')) return Icons.wb_sunny;
    return Icons.wb_cloudy;
  }

  void showEditDialog() {
    TextEditingController c = TextEditingController(text: weather);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("날씨 입력"),
        content: TextField(
          controller: c,
          decoration: const InputDecoration(hintText: "오늘 날씨는 어떤가요?"),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("취소")),
          ElevatedButton(
            onPressed: () async {
              await saveWeather(c.text);
              if (mounted) Navigator.pop(ctx);
            },
            child: const Text("확인"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasValue = weather.isNotEmpty;
    final Color activeColor = hasValue ? Colors.orangeAccent : Colors.grey;

    // ⭐ GestureDetector 대신 공용 TangleWrapper를 사용하여 감쌉니다.
    return TangleWrapper(
      onTap: showEditDialog, // 클릭 시 팝업 로직 연결
      child: Container(
        decoration: BoxDecoration(
          color: activeColor.withOpacity(hasValue ? 0.15 : 0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: hasValue ? activeColor.withOpacity(0.5) : Colors.white10,
            width: 1,
          ),
        ),
        child: isLoading
            ? const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white24),
          ),
        )
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(getWeatherIcon(weather), color: activeColor, size: 28),
            const SizedBox(height: 6),
            Text(
              "날씨기록",
              style: TextStyle(
                color: hasValue ? Colors.white70 : Colors.white38,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              weather.isEmpty ? "입력필요" : weather,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: hasValue ? activeColor : Colors.white24,
                fontSize: 13,
                fontWeight: hasValue ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
