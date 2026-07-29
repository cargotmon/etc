import 'package:etc/ui/screen/box/memo_box.dart';
import 'package:etc/ui/screen/box/todo_box.dart';
import 'package:etc/ui/screen/box/web_box.dart';
import 'package:etc/ui/screen/dashboard_box.dart';
import 'package:etc/ui/screen/setting.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:etc/ui/screen/menu/dashboard_view.dart';
import 'package:etc/core/gv.dart';
import 'package:etc/ui/screen/setting/tile_settings_manager.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  DateTime _currentDay = DateTime.now();
  List<DashboardTile> tiles = [];
  bool _isTileLoading = true; // 타일 로딩 상태 추가

  // 요일에 따른 텍스트 스타일 결정 (공휴일 확장성 고려)
  TextStyle _getDateStyle(DateTime date) {
    Color textColor = Colors.blueGrey; // 평일 기본 (안녕하세요! 문구와 비슷한 톤)

    if (date.weekday == DateTime.sunday) {
      textColor = Colors.deepOrange; // 일요일: 붉은 계열
    } else if (date.weekday == DateTime.saturday) {
      textColor = Colors.blueAccent; // 토요일: 푸른 계열
    }

    // TODO: 공휴일 API 연동 시 여기에 조건 추가 (예: if (isHoliday) textColor = Colors.redAccent;)

    return TextStyle(
      color: textColor,
      fontSize: 26,
      fontWeight: FontWeight.bold,
    );
  }

  String get todayDisplay => DateFormat('yyyy년 MM월 dd일 (E)', 'ko_KR').format(_currentDay);
  String get todayQuery => DateFormat('yyyy-MM-dd').format(_currentDay);

  String get _displayName {
    if (gv.email == "없음" || !gv.email.contains('@')) return "사용자";
    return gv.email.split('@')[0];
  }

  @override
  void initState() {
    super.initState();
    _loadDailyData();
  }

  // ⭐ 데이터 및 설정값 로드 로직 수정
  Future<void> _loadDailyData33() async {
    debugPrint("📅 load data : $todayQuery");
    if (!mounted) return;

    setState(() => _isTileLoading = true);

    try {
      // 1. 저장된 활성화 타일 ID 리스트 가져오기
      final List<String> enabledIds = await TileSettingsManager.getEnabledTiles();

      // 2. 팩토리를 통해 모든 타일 생성 (파라미터 이름 명시 호출)
      // final allTiles = DashboardTileFactory.buildTiles(
      //   context: context,    // 이름 붙은 파라미터로 수정
      //   userId: gv.userId,
      //   date: todayQuery,
      // );
      // 2. 팩토리를 통해 모든 타일 생성 (파라미터 이름 명시 호출)
      final allTiles = DashboardTileFactory.buildTiles(
        context: context,
        userId: gv.userId,
        date: todayQuery,
        enabledTiles: enabledIds, customNames: {}, // 👈 이 줄이 빠져서 오류가 났던 것입니다!
      );

      // 3. 설정값에 포함된 ID만 필터링하여 상태 업데이트
      if (mounted) {
        setState(() {
          tiles = allTiles.where((t) => enabledIds.contains(t.id)).toList();
          _isTileLoading = false;
        });
      }

      debugPrint("✅ [Dashboard] 타일 필터링 완료: ${tiles.length}개");
    } catch (e) {
      debugPrint("❌ [Dashboard] 데이터 로드 실패: $e");
      if (mounted) setState(() => _isTileLoading = false);
    }
  }

  Future<void> _loadDailyData() async {
    setState(() => _isTileLoading = true);

    try {
      // 1. 설정값들(순서/ID, 커스텀 명칭) 병렬로 가져오기
      final List<String> enabledIds = await TileSettingsManager.getEnabledTiles();
      final Map<String, String> customNames = await TileSettingsManager.getCustomNames();

      // 2. 팩토리에 모든 데이터 전달
      final resultTiles = DashboardTileFactory.buildTiles(
        context: context,
        userId: gv.userId,
        date: todayQuery,
        enabledTiles: enabledIds, // 순서 반영용
        customNames: customNames, // 명칭 반영용
      );

      setState(() {
        tiles = resultTiles;
        _isTileLoading = false;
      });

      // 🔥 [분석] 대시보드 로드 이벤트
      await FirebaseAnalytics.instance.logEvent(
        name: 'dashboard_load',
        parameters: {
          'selected_date': todayQuery,
          'is_today': (todayQuery == DateFormat('yyyy-MM-dd').format(DateTime.now())).toString(),
          'tile_count': tiles.length,
        },
      );

    } catch (e) {
      debugPrint("❌ 데이터 로드 실패: $e");
      setState(() => _isTileLoading = false);
    }
  }

  void _changeDay(int offset) {
    // 🔥 [분석] 스와이프로 날짜 변경
    FirebaseAnalytics.instance.logEvent(
      name: 'dashboard_swipe_date',
      parameters: {'direction': offset > 0 ? 'next' : 'prev'},
    );

    setState(() {
      _currentDay = _currentDay.add(Duration(days: offset));
    });
    _loadDailyData();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _currentDay,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      // 🔥 [분석] 달력으로 날짜 선택
      FirebaseAnalytics.instance.logEvent(name: 'dashboard_calendar_select');

      setState(() => _currentDay = picked);
      _loadDailyData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const DashboardView())),
        ),
        title: const Text("D로그, etc(감정정리통)", style: TextStyle(fontSize: 20)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              // 🔥 [분석] 설정 진입
              await FirebaseAnalytics.instance.logEvent(name: 'go_to_settings');

              // ⭐ 설정 화면 이동 후 돌아왔을 때 타일 구성 새로고침
              await Navigator.push(context, MaterialPageRoute(builder: (c) => const SettingsScreen()));
              _loadDailyData();
            },
          ),
        ],
      ),
      body: GestureDetector(
        onHorizontalDragEnd: (details) {
          if (details.primaryVelocity! < 0) _changeDay(1);
          if (details.primaryVelocity! > 0) _changeDay(-1);
        },
        child: RefreshIndicator(
          onRefresh: _loadDailyData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// 날짜 영역
              Center( child:// ⭐ 전체 중앙 배치를 위해 Center 추가
                GestureDetector(
                  onTap: _selectDate,
                  child: Row(
                    mainAxisSize: MainAxisSize.min, // ⭐ 내용물 크기만큼만 차지하게 설정
                    mainAxisAlignment: MainAxisAlignment.center, // ⭐ 내부 아이템 중앙 정렬
                    children: [
                      // Text(todayDisplay, style: const TextStyle(color: Colors.indigoAccent, fontSize: 26, fontWeight: FontWeight.bold)),
                      // const SizedBox(width: 6),
                      // const Icon(Icons.arrow_drop_down, color: Colors.indigoAccent),
                      // ⭐ 요일에 따라 색상이 변하는 스타일 적용
                      Text(
                          todayDisplay,
                          style: _getDateStyle(_currentDay)
                      ),
                      const SizedBox(width: 6),
                      Icon(
                          Icons.arrow_drop_down,
                          color: _getDateStyle(_currentDay).color // 아이콘 색상도 맞춤
                        ),
                    ],
                  ),
                  ),
                ),
                const SizedBox(height: 4),
                Text('$_displayName님, 안녕하세요!', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey, height: 1.2)),
                const SizedBox(height: 10),

                // ⭐ 타일 영역 (로딩 처리 포함)
                _isTileLoading
                    ? const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
                    : GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  // ⭐ 가로 모드(Landscape)면 6개, 세로 모드면 3개
                  crossAxisCount: MediaQuery.of(context).orientation == Orientation.landscape ? 6 : 3,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 8,
                  //childAspectRatio: 1.0, // 타일을 1:1 정사각형 유지 (깨짐 방지)
                  //childAspectRatio: MediaQuery.of(context).orientation == Orientation.landscape ? 1.2 : 1.0,
                  children: tiles.map((tile) {
                    // 커스텀 위젯(WeatherTile 등)이 있으면 그것을 반환
                    if (tile.child != null) return tile.child!;

                    // 일반 타일 처리
                    return GestureDetector(
                      onTap: () async {   // async
                        // 🔥 [분석] 타일 클릭 이벤트 기록
                        await FirebaseAnalytics.instance.logEvent(
                          name: 'tile_click',
                          parameters: {
                            'tile_id': tile.id,       // 'memo', 'car', 'item' 등
                            'tile_title': tile.title, // '메모장', '차계부' 등
                            'user_id': gv.userId,
                          },
                        );

                        if (tile.onTap != null) {
                          tile.onTap!();
                        } else if (tile.page is String) {
                          Navigator.pushNamed(context, tile.page);
                        } else if (tile.page is Widget) {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => tile.page));
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(tile.icon, color: Colors.white, size: 28),
                            const SizedBox(height: 3),  //6
                            Text(tile.title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 4),
                TodoBox(userId: gv.userId, date: todayQuery),
                const SizedBox(height: 20),
                MemoBox(userId: gv.userId, date: todayQuery),

                const SizedBox(height: 20),

                // 1. 커스텀 링크 (예: 내 블로그)
                LinkBox(
                  url: "https://x.lsj.kr/map.php",
                  title: "지도test",
                  icon: Icons.map_rounded,
                ),

                const SizedBox(height: 10),

                // 2. 다른 서비스 링크 (예: 뉴스)
                LinkBox(
                  url: "https://news.naver.com",
                  title: "네이버 오늘의 뉴스",
                  icon: Icons.article_outlined,
                  activeColor: Colors.lightBlueAccent, // 색상 커스텀 가능
                ),

                const SizedBox(height: 10),

                LinkBox(
                  url: "https://m.stock.naver.com",
                  title: "환율",
                  icon: Icons.article_outlined,
                  activeColor: Colors.lightBlueAccent, // 색상 커스텀 가능
                ),

                const SizedBox(height: 150),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
