import 'package:etc/ui/screen/todo/todo_report.dart' show TodoReportPage;
import 'package:flutter/material.dart';
import 'package:etc/server/control/database_helper.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:etc/core/tangle_wrapper.dart'; // 젤리 효과용

class TodoBox extends StatefulWidget {
  final String userId;
  final String date;

  const TodoBox({super.key, required this.userId, required this.date});

  @override
  State<TodoBox> createState() => _TodoBoxState();
}

class _TodoBoxState extends State<TodoBox> {
  List<Map<String, dynamic>> _todoList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  @override
  void didUpdateWidget(covariant TodoBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.date != widget.date || oldWidget.userId != widget.userId) {
      setState(() => isLoading = true);
      _loadTodos();
    }
  }

  // 데이터 로드 (우선순위 DESC -> SN DESC)
  Future<void> _loadTodos() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final res = await db.query(
        "todos",
        where: "userid=? AND date=?",
        whereArgs: [widget.userId, widget.date],
        orderBy: "is_done ASC, priority DESC, sn DESC",
      );
      if (mounted) setState(() { _todoList = res; isLoading = false; });
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // 현재 날짜+시간 포맷 (yyyy-MM-dd HH:mm)
  String _getNowFull() => DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());

  // 할 일 추가
  Future<void> _addTodo(String content, int priority) async {
    final db = await DatabaseHelper.instance.database;
    await db.insert("todos", {
      "uuid": const Uuid().v4(),
      "userid": widget.userId,
      "date": widget.date,
      "content": content,
      "start_time": _getNowFull(), // 날짜 포함 저장
      "is_done": 0,
      "priority": priority,
      "category": "일반",
    });
    _loadTodos();
  }

  // 날짜+시간 통합 수정 팝업
  Future<void> _pickDateTimeUpdate(int sn, bool isStart) async {
    // 1. 날짜 선택
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (pickedDate == null) return;

    // 2. 시간 선택
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (pickedTime == null) return;

    // 3. 결합 및 저장
    final finalDT = DateTime(pickedDate.year, pickedDate.month, pickedDate.day, pickedTime.hour, pickedTime.minute);
    final String formatted = DateFormat('yyyy-MM-dd HH:mm').format(finalDT);

    final db = await DatabaseHelper.instance.database;
    await db.update(
      "todos",
      {isStart ? "start_time" : "end_time": formatted},
      where: "sn=?",
      whereArgs: [sn],
    );
    _loadTodos();
  }

  // 표시용 시간 포맷터 (오늘이면 시간만, 아니면 날짜 포함)
  String _formatDisplayTime(String? dtStr) {
    if (dtStr == null || dtStr.isEmpty) return "--:--";
    try {
      DateTime dt = DateTime.parse(dtStr.replaceAll(' ', 'T'));
      DateTime now = DateTime.now();
      if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
        return DateFormat('HH:mm').format(dt);
      }
      return DateFormat('MM/dd HH:mm').format(dt);
    } catch (e) { return dtStr; }
  }

  Future<void> _toggleDone(Map<String, dynamic> item) async {
    final db = await DatabaseHelper.instance.database;
    final bool isCurrentlyDone = item['is_done'] == 1;
    await db.update(
      "todos",
      {
        "is_done": isCurrentlyDone ? 0 : 1,
        "end_time": isCurrentlyDone ? null : _getNowFull(),
        "done_dttm": isCurrentlyDone ? null : DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
      },
      where: "sn=?",
      whereArgs: [item['sn']],
    );
    _loadTodos();
  }

  Future<void> _delayTodo(Map<String, dynamic> item) async {
    final db = await DatabaseHelper.instance.database;
    final nextDay = DateTime.parse(widget.date).add(const Duration(days: 1));
    await db.update(
      "todos",
      {"date": DateFormat('yyyy-MM-dd').format(nextDay), "category": "연기됨"},
      where: "sn=?",
      whereArgs: [item['sn']],
    );
    _loadTodos();
  }

  Future<void> _deleteTodo(int sn) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete("todos", where: "sn=?", whereArgs: [sn]);
    _loadTodos();
  }

  void _showAddDialog() {
    TextEditingController c = TextEditingController();
    int selectedPriority = 0;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: const Text("📝 새 할 일", style: TextStyle(color: Colors.white, fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: c, autofocus: true, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: "내용 입력", hintStyle: TextStyle(color: Colors.white24))),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _pBtn(setModalState, "보통", 0, selectedPriority, (v) => selectedPriority = v, Colors.blueAccent),
                  _pBtn(setModalState, "높음", 1, selectedPriority, (v) => selectedPriority = v, Colors.orangeAccent),
                  _pBtn(setModalState, "긴급", 2, selectedPriority, (v) => selectedPriority = v, Colors.redAccent),
                ],
              )
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("취소")),
            ElevatedButton(onPressed: () { if (c.text.isNotEmpty) _addTodo(c.text, selectedPriority); Navigator.pop(ctx); }, child: const Text("확인")),
          ],
        ),
      ),
    );
  }

  Widget _pBtn(StateSetter setModalState, String label, int val, int current, Function(int) onSelect, Color color) {
    bool isSel = val == current;
    return InkWell(
      onTap: () => setModalState(() => onSelect(val)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: isSel ? color : color.withOpacity(0.1), borderRadius: BorderRadius.circular(10), border: Border.all(color: color.withOpacity(0.5))),
        child: Text(label, style: TextStyle(color: isSel ? Colors.black : color, fontSize: 11, fontWeight: FontWeight.bold)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ⭐ 데이터 유무에 따른 색상 로직 적용
    final bool hasValue = _todoList.isNotEmpty;
    final Color activeColor = hasValue ? Colors.greenAccent : Colors.grey;

    return TangleWrapper( // 전체 박스 젤리 효과
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          //color: activeColor.withOpacity(hasValue ? 0.12 : 0.05),
          borderRadius: BorderRadius.circular(20),
          //border: Border.all(color: Colors.white10)
          border: Border.all(
            // ⭐ 데이터가 있을 때만 테두리에 색상을 주고, 없으면 흐릿하게
            color: hasValue ? activeColor.withOpacity(0.4) : Colors.white10,
            width: 1.2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // ⭐ 이 부분을 GestureDetector로 감쌉니다.
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TodoReportPage(userId: widget.userId),
                      ),
                    );
                  },
                  child: const Row(
                    children: [
                      Icon(Icons.assignment_turned_in_outlined, color: Colors.greenAccent, size: 20),
                      SizedBox(width: 8),
                      Text(
                          "오늘의 할 일 >", // ⭐ '>'를 추가해 클릭 유도
                          style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline, // 밑줄을 살짝 주면 더 버튼 같아요
                            decorationColor: Colors.white10,
                          )
                      ),
                    ],
                  ),
                ),
                IconButton(
                    onPressed: _showAddDialog,
                    icon: const Icon(Icons.add_circle, color: Colors.greenAccent, size: 24)
                ),
              ],
            ),
            const Divider(color: Colors.white10, height: 20),
            if (isLoading) const Center(child: CircularProgressIndicator())
            else if (_todoList.isEmpty) const Center(child: Padding(padding: EdgeInsets.all(20), child: Text("할 일이 비어있습니다.", style: TextStyle(color: Colors.white24, fontSize: 12))))
            else ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _todoList.length,
                itemBuilder: (context, index) {
                  final item = _todoList[index];
                  final bool isDone = item['is_done'] == 1;
                  final int priority = item['priority'] ?? 0;
                  Color pColor = priority == 2 ? Colors.redAccent : (priority == 1 ? Colors.orangeAccent : Colors.blueAccent);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. 왼쪽 체크 영역
                        GestureDetector(
                          onTap: () => _toggleDone(item),
                          child: Icon(isDone ? Icons.check_circle : Icons.radio_button_unchecked, color: isDone ? Colors.greenAccent.withOpacity(0.3) : pColor, size: 24),
                        ),
                        const SizedBox(width: 12),

                        // 2. 중간 내용 영역
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item['content'], style: TextStyle(color: isDone ? Colors.white24 : Colors.white, decoration: isDone ? TextDecoration.lineThrough : null, fontSize: 15, fontWeight: FontWeight.w500)),
                              const SizedBox(height: 4),
                              // 시작/종료 시간 구분 디자인 (Badge 형태)
                              Row(
                                children: [
                                  _timeBadge(label: "시작", time: _formatDisplayTime(item['start_time']), color: Colors.blueGrey, onTap: () => _pickDateTimeUpdate(item['sn'], true)),
                                  if (isDone) ...[
                                    const SizedBox(width: 8),
                                    _timeBadge(label: "완료", time: _formatDisplayTime(item['end_time']), color: Colors.green.withOpacity(0.5), onTap: () => _pickDateTimeUpdate(item['sn'], false)),
                                  ],
                                  if (item['category'] == "연기됨") ...[
                                    const SizedBox(width: 8),
                                    const Text("Delayed", style: TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold)),
                                  ]
                                ],
                              ),
                            ],
                          ),
                        ),

                        // 3. 오른쪽 관리 영역
                        Row(
                          children: [
                            if (!isDone) IconButton(icon: const Icon(Icons.redo, color: Colors.white24, size: 18), onPressed: () => _delayTodo(item)),
                            IconButton(icon: const Icon(Icons.delete_outline, color: Colors.white10, size: 18), onPressed: () => _deleteTodo(item['sn'])),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  // 시간 표시용 배지 위젯
  Widget _timeBadge({required String label, required String time, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(4), border: Border.all(color: color.withOpacity(0.3))),
        child: Text("$label $time", style: TextStyle(color: color.withOpacity(0.9), fontSize: 10, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
