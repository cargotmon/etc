import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:etc/server/control/database_helper.dart';

class TodoReportPage extends StatefulWidget {
  final String userId;
  const TodoReportPage({super.key, required this.userId});

  @override
  State<TodoReportPage> createState() => _TodoReportPageState();
}

class _TodoReportPageState extends State<TodoReportPage> {
  String _viewType = "주간";
  List<Map<String, dynamic>> _reportData = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport() async {
    setState(() => _isLoading = true);
    final db = await DatabaseHelper.instance.database;

    DateTime now = DateTime.now();
    String startDate;

    if (_viewType == "주간") {
      startDate = DateFormat('yyyy-MM-dd').format(now.subtract(const Duration(days: 7)));
    } else if (_viewType == "월간") {
      startDate = DateFormat('yyyy-MM-dd').format(DateTime(now.year, now.month, 1));
    } else {
      startDate = DateFormat('yyyy-MM-dd').format(DateTime(now.year, 1, 1));
    }

    final res = await db.query(
      "todos",
      where: "userid=? AND date >= ?",
      whereArgs: [widget.userId, startDate],
      orderBy: "date DESC, is_done DESC, priority DESC",
    );

    setState(() {
      _reportData = res;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    int total = _reportData.length;
    int done = _reportData.where((e) => e['is_done'] == 1).length;
    double percent = total == 0 ? 0 : (done / total);

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: Text("$_viewType 리포트", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          // 탭 형태의 선택기로 변경하여 구분을 명확히 함
          Row(
            children: ["주간", "월간", "연간"].map((type) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(type, style: TextStyle(fontSize: 12, color: _viewType == type ? Colors.black : Colors.white70)),
                selected: _viewType == type,
                selectedColor: Colors.pinkAccent,
                backgroundColor: Colors.white10,
                onSelected: (val) { if(val) { setState(() => _viewType = type); _loadReport(); } },
              ),
            )).toList(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.pinkAccent))
          : ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // 1. 대형 요약 카드
          _buildBigSummary(percent, total, done),
          const SizedBox(height: 30),

          // 2. 날짜별 그룹화된 리스트
          const Text("상세 활동 내역", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 15),
          _buildGroupedTimeline(),
        ],
      ),
    );
  }

  // 1. 상단 요약 배너
  Widget _buildBigSummary(double percent, int total, int done) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("현재 $_viewType 성취도", style: const TextStyle(color: Colors.white38, fontSize: 13)),
              const SizedBox(height: 4),
              Text("${(percent * 100).toInt()}% 완료", style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text("총 $total개 중 $done개 달성", style: const TextStyle(color: Colors.pinkAccent, fontSize: 13, fontWeight: FontWeight.w500)),
            ],
          ),
          // 원형 프로그레스
          SizedBox(
            width: 70, height: 70,
            child: CircularProgressIndicator(
              value: percent,
              strokeWidth: 8,
              backgroundColor: Colors.white10,
              color: Colors.pinkAccent,
            ),
          )
        ],
      ),
    );
  }

  // 2. 날짜별로 묶어서 보여주는 타임라인
  Widget _buildGroupedTimeline() {
    if (_reportData.isEmpty) return const Center(child: Text("데이터가 없습니다.", style: TextStyle(color: Colors.white24)));

    // 날짜별로 데이터 분류
    Map<String, List<Map<String, dynamic>>> grouped = {};
    for (var item in _reportData) {
      String date = item['date'];
      if (!grouped.containsKey(date)) grouped[date] = [];
      grouped[date]!.add(item);
    }

    List<String> sortedDates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return Column(
      children: sortedDates.map((date) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 날짜 헤더 (요일 포함)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              child: Text(
                _formatHeaderDate(date),
                style: const TextStyle(color: Colors.pinkAccent, fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
            // 해당 날짜의 할 일들
            ...grouped[date]!.map((todo) => _buildTodoTile(todo)).toList(),
            const SizedBox(height: 15),
          ],
        );
      }).toList(),
    );
  }

  String _formatHeaderDate(String dateStr) {
    DateTime dt = DateTime.parse(dateStr);
    return DateFormat('yyyy년 MM월 dd일 (E)', 'ko_KR').format(dt);
  }

  Widget _buildTodoTile(Map<String, dynamic> todo) {
    bool isDone = todo['is_done'] == 1;
    int priority = todo['priority'] ?? 0;
    Color pColor = priority == 2 ? Colors.redAccent : (priority == 1 ? Colors.orangeAccent : Colors.blueAccent);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDone ? Colors.greenAccent.withOpacity(0.05) : Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: isDone ? Colors.greenAccent.withOpacity(0.2) : Colors.white10),
      ),
      child: Row(
        children: [
          Icon(isDone ? Icons.check_circle : Icons.circle_outlined, color: isDone ? Colors.greenAccent : pColor, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(todo['content'],
                    style: TextStyle(color: isDone ? Colors.white38 : Colors.white,
                        fontSize: 14,
                        decoration: isDone ? TextDecoration.lineThrough : null)),
                if (isDone) Text("완료됨: ${todo['end_time'] ?? '-'}", style: const TextStyle(color: Colors.white10, fontSize: 10)),
              ],
            ),
          ),
          if (todo['category'] == "연기됨")
            const Icon(Icons.redo, color: Colors.orangeAccent, size: 14),
        ],
      ),
    );
  }
}
