import 'dart:convert';

//import 'package:etc/notification_service.dart';
import 'package:etc/server/control/database_helper.dart';
import 'package:etc/service/notification_service.dart';
import 'package:etc/ui/screen/setting/tile_config_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:etc/server/service/settings_service.dart';
import 'package:etc/core/gv.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import 'package:firebase_analytics/firebase_analytics.dart';

import 'package:etc/service/alarm_service.dart';
import 'package:etc/time_plan_model.dart';

class SettingsScreen extends StatefulWidget {
  final bool isFirstTime;
  const SettingsScreen({super.key, this.isFirstTime = false});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _service = SettingsService();
  final _emailController = TextEditingController();

  bool _isSyncing = false;
  List<drive.File> _backupFiles = [];

  @override
  void initState() {
    super.initState();
    _emailController.text = (gv.email == "guest@gmail.com") ? "" : gv.email;
    _loadBackupHistory();
  }

  // Widget _buildDashboardSettingTile(BuildContext context) {
  //   return Container(
  //     margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  //     decoration: BoxDecoration(
  //       color: Colors.white.withOpacity(0.05),
  //       borderRadius: BorderRadius.circular(20),
  //       border: Border.all(color: Colors.white10),
  //     ),
  //     child: ListTile(
  //       contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
  //       leading: Container(
  //         padding: const EdgeInsets.all(10),
  //         decoration: BoxDecoration(
  //           color: Colors.pinkAccent.withOpacity(0.1),
  //           shape: BoxShape.circle,
  //         ),
  //         child: const Icon(Icons.dashboard_customize_rounded, color: Colors.pinkAccent),
  //       ),
  //       title: const Text(
  //         "대시보드 타일 설정",
  //         style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
  //       ),
  //       subtitle: const Text(
  //         "타일 노출 여부 및 순서를 변경합니다.",
  //         style: TextStyle(color: Colors.white38, fontSize: 12),
  //       ),
  //       trailing: const Icon(Icons.chevron_right, color: Colors.white24),
  //       onTap: () {
  //         Navigator.push(
  //           context,
  //           MaterialPageRoute(builder: (context) => const TileConfigScreen()),
  //         );
  //       },
  //     ),
  //   );
  // }
  Widget _buildDashboardSettingTile(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1. 🔔 새로 추가된 오전 9시 알람 및 위젯 예약 타일
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white10),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.lightBlueAccent.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.alarm_on_rounded, color: Colors.lightBlueAccent),
            ),
            title: const Text(
              "오전 9시 알람 및 위젯 예약",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            subtitle: const Text(
              "매일 오전 9시 알림 및 홈 위젯 갱신을 예약합니다.",
              style: TextStyle(color: Colors.white38, fontSize: 12),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.white24),

            // onTap: () async {
            //   try {
            //     // 1. [권한 체크] 정확한 시간 알람을 위한 시스템 특수 권한 요청
            //     final androidPlugin = FlutterLocalNotificationsPlugin()
            //         .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
            //     await androidPlugin?.requestExactAlarmsPermission();
            //
            //     // 2. [시간 계산] 현재 시간으로부터 정확히 10초 뒤로 목표 시간 세팅
            //     final DateTime targetTime = DateTime.now().add(const Duration(seconds: 10));
            //
            //     // 3. [알람 등록] 폰 시스템 시계에 10초 뒤 알람 강제 예약 명령 전달
            //     await NotificationService.scheduleAlarm(
            //       id: 999, // 테스트용 고유 ID
            //       title: '💊 아침 약 복용 알림 (테스트)',
            //       body: '10초가 지났습니다! 잊지 말고 약 복용하세요.',
            //       scheduledTime: targetTime,
            //     );
            //
            //     // 4. [화면 표시] 사용자가 눈으로 확인할 수 있도록 화면 밑에 파란색 스낵바 팝업 가동
            //     if (context.mounted) {
            //       ScaffoldMessenger.of(context).showSnackBar(
            //         SnackBar(
            //           backgroundColor: Colors.lightBlue,
            //           content: Text(
            //             '⏳ 10초 뒤 테스트 알람 예약 성공! (목표: ${targetTime.second}초)',
            //             style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            //           ),
            //         ),
            //       );
            //     }
            //   } catch (e) {
            //     // 만약 내부적으로 꼬여서 에러가 나면 디버그 콘솔에 원인을 강제로 찍어줍니다.
            //     print("❌ 알람 예약 중 치명적 에러 발생: $e");
            //   }
            // },
            // onTap: () async {
            //   try {
            //     // 1. 정확한 시간 알람을 위한 시스템 특수 권한 요청 (안전장치)
            //     final androidPlugin = FlutterLocalNotificationsPlugin()
            //         .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
            //     await androidPlugin?.requestExactAlarmsPermission();
            //
            //     final now = DateTime.now();
            //
            //     // -------------------------------------------------------------
            //     // [수정] 🔥 초 단위 연산 꼬임을 차단하는 15초 뒤 테스트 알람
            //     // -------------------------------------------------------------
            //     // 💡 10초 대신 15초 뒤 객체를 완벽히 고정한 뒤 주입하여
            //     // 안드로이드 OS가 과거 시간으로 오판해 예약을 취소하는 버그를 원천 차단합니다.
            //     final DateTime testTime = now.add(const Duration(seconds: 15));
            //
            //     await NotificationService.scheduleAlarm(
            //       id: 999, // 테스트 알람 고유 ID (ongoing: false 처리됨)
            //       title: '🚨 백그라운드 테스트 알림 (15초 뒤)',
            //       body: '앱이 완전히 꺼진 상태에서도 시스템이 정확히 깨워 알림을 쐈습니다!',
            //       scheduledTime: testTime,
            //     );
            //
            //     // -------------------------------------------------------------
            //     // [알람 1] 아침 7시 정각 예약
            //     // -------------------------------------------------------------
            //     // 시, 분 외에 초(0)와 밀리초(0)까지 명확하게 정렬하여 예약 안정성을 높입니다.
            //     DateTime time1 = DateTime(now.year, now.month, now.day, 7, 0, 0, 0);
            //     if (now.isAfter(time1)) time1 = time1.add(const Duration(days: 1)); // 지났으면 내일로
            //
            //     await NotificationService.scheduleAlarm(
            //       id: 700,
            //       title: '🏃 아침 기상 알림',
            //       body: '오전 7시입니다! 상쾌한 하루를 시작하세요.',
            //       scheduledTime: time1,
            //     );
            //
            //     // -------------------------------------------------------------
            //     // [알람 2] 낮 12시 정각 예약
            //     // -------------------------------------------------------------
            //     DateTime time2 = DateTime(now.year, now.month, now.day, 12, 0, 0, 0);
            //     if (now.isAfter(time2)) time2 = time2.add(const Duration(days: 1));
            //
            //     await NotificationService.scheduleAlarm(
            //       id: 1200,
            //       title: '🍱 점심 식사 알림',
            //       body: '낮 12시입니다! 맛있는 점심 식사 시간입니다.',
            //       scheduledTime: time2,
            //     );
            //
            //     // -------------------------------------------------------------
            //     // [알람 3] 오후 9시 30분 예약
            //     // -------------------------------------------------------------
            //     DateTime time3 = DateTime(now.year, now.month, now.day, 21, 30, 0, 0);
            //     if (now.isAfter(time3)) time3 = time3.add(const Duration(days: 1));
            //
            //     await NotificationService.scheduleAlarm(
            //       id: 2130,
            //       title: '💊 밤 약 복용 알림',
            //       body: '오후 9시 30분입니다! 잊지 말고 밤 약을 복용해 주세요.',
            //       scheduledTime: time3,
            //     );
            //
            //     // -------------------------------------------------------------
            //     // [화면 표시] 안내 스낵바 팝업 가동
            //     // -------------------------------------------------------------
            //     if (context.mounted) {
            //       ScaffoldMessenger.of(context).showSnackBar(
            //         SnackBar(
            //           backgroundColor: Colors.lightBlue,
            //           content: Text(
            //             '📅 4종 알람 예약 완료! (15초 뒤 테스트 가동: ${testTime.second}초 정각)',
            //             style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            //           ),
            //         ),
            //       );
            //     }
            //   } catch (e) {
            //     print("❌ 알람 예약 중 에러 발생: $e");
            //   }
            // },
            // onTap: () async {
            //   try {
            //     // 정확한 시간 알람을 위한 시스템 특수 권한 요청 (안전장치)
            //     final androidPlugin = FlutterLocalNotificationsPlugin()
            //         .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
            //     await androidPlugin?.requestExactAlarmsPermission();
            //
            //     final now = DateTime.now();
            //
            //     // 💡 [실전 검증 세팅] 지금 시간으로부터 정확히 '2분 뒤 정각'의 시/분을 24시간제로 자동 계산합니다.
            //     // 예: 현재 10시 45분 30초 라면 -> 10시 47분 00초 정각을 타깃으로 잡습니다.
            //     final DateTime targetFuture = now.add(const Duration(minutes: 2));
            //     final int targetHour = targetFuture.hour;
            //     final int targetMinute = targetFuture.minute;
            //
            //     // ① 사용자가 직접 화면에서 시/분을 입력해서 저장할 데이터 구조와 동일한 모델 리스트를 생성합니다.
            //     List<TimePlan> userTimeTable = [
            //       TimePlan(
            //           id: 700,
            //           title: '🏃 아침 기상 계획',
            //           body: '오전 7시 알람 정상 작동 확인 완료!',
            //           hour: 7,
            //           minute: 0
            //       ),
            //       TimePlan(
            //           id: 1100,
            //           title: '🍱 점심 식사 계획',
            //           body: '낮 12시 알람 정상 작동 확인 완료!',
            //           hour: 11,
            //           minute: 0
            //       ),
            //       TimePlan(
            //           id: 1200,
            //           title: '🍱 점심 식사 계획',
            //           body: '낮 12시 알람 정상 작동 확인 완료!',
            //           hour: 12,
            //           minute: 0
            //       ),
            //       // 💡 ② [실시간 연동 테스트] 현재 시간 2분 뒤 정각에 울릴 실전 타임테이블 데이터 주입
            //       TimePlan(
            //           id: 999,
            //           title: '⏰ 실전 타임테이블 알람',
            //           body: '24시간제 지정 시간표 알람이 완전히 닫힌 백그라운드 상태에서 성공했습니다! 🚀',
            //           hour: targetHour,
            //           minute: targetMinute
            //       ),
            //     ];
            //
            //     // ② 우리가 방금 만든 24시간제 일괄 예약 알고리즘 함수 가동!
            //     await NotificationService.scheduleTimeTableAlarms(userTimeTable);
            //
            //     // ③ 화면 표시 안내 스낵바 가동
            //     if (context.mounted) {
            //       ScaffoldMessenger.of(context).showSnackBar(
            //         SnackBar(
            //           backgroundColor: Colors.teal,
            //           content: Text(
            //             '📅 24시간제 시간표 스케줄링 가동! (목표 정각 시각 -> $targetHour시 $targetMinute분 00초)',
            //             style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            //           ),
            //         ),
            //       );
            //     }
            //   } catch (e) {
            //     print("❌ 시간표 알람 스케줄링 중 오류 발생: $e");
            //   }
            // },

            // onTap: () async {
            //   try {
            //     await NotificationService.instance.showTestNotification();
            //
            //     if (context.mounted) {
            //       ScaffoldMessenger.of(context).showSnackBar(
            //         const SnackBar(
            //           backgroundColor: Colors.blueAccent,
            //           content: Text(
            //             '🔔 테스트 알림을 전송했습니다.',
            //             style: TextStyle(
            //               color: Colors.white,
            //               fontWeight: FontWeight.bold,
            //             ),
            //           ),
            //         ),
            //       );
            //     }
            //   } catch (e) {
            //     debugPrint("❌ 테스트 알림 오류 : $e");
            //   }
            // },

            onTap: () async {
              try {
                debugPrint("========== AlarmService.ping() ==========");
                await AlarmService.ping();

                // 알람 등록..
                await AlarmService.schedule(
                    id: 100,
                    hour: 13,
                    minute: 03,
                    title: "점심시간",
                    body: "밥 먹으러 가자");


                debugPrint("========== 테스트 알림 ==========");
                await NotificationService.instance.showTestNotification();

                debugPrint("✅ 테스트 알림 전송 완료");

                await NotificationService.instance.show(
                  id: 1,
                  title: '📚 TimeTable',
                  body: '테스트 알림입니다.',
                );

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: Colors.green,
                      content: Text(
                        '📚 TimeTable 테스트 알림 전송!',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }
              } catch (e, s) {
                debugPrint("❌ Notification Error");
                debugPrint(e.toString());
                debugPrint(s.toString());
              }
            },

          ),
        ),

        // 2. 🛠️ 원래 가지고 계시던 대시보드 타일 설정 (기존 유지)
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white10),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.pinkAccent.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.dashboard_customize_rounded, color: Colors.pinkAccent),
            ),
            title: const Text(
              "대시보드 타일 설정",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            subtitle: const Text(
              "타일 노출 여부 및 순서를 변경합니다.",
              style: TextStyle(color: Colors.white38, fontSize: 12),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.white24),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TileConfigScreen()),
              );
            },
          ),
        ),
      ],
    );
  }

  // 1. 백업 목록 불러오기
  Future<void> _loadBackupHistory() async {
    if (!mounted) return;
    setState(() => _isSyncing = true);
    try {
      final files = await _service.getBackupHistory();
      setState(() => _backupFiles = files);
    } catch (e) {
      debugPrint("백업 목록 로드 실패: $e");
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  // 2. DB 백업 실행
  Future<void> _handleBackup() async {
    setState(() => _isSyncing = true);
    try {
      await _service.runDbBackup();
      await _loadBackupHistory();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("✅ 구글 드라이브 백업 완료!"))
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("❌ 백업 실패: $e"))
        );
      }
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  // 3. DB 복구 확인 팝업
  void _showRestoreDialog(String fileId, String dateStr) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("데이터 복구", style: TextStyle(color: Colors.white)),
        content: Text("[$dateStr] 백업본으로 복구할까요?\n현재 기기의 데이터는 삭제됩니다."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("취소")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
            onPressed: () {
              Navigator.pop(context);
              _executeRestore(fileId); // 복구 실행 함수 호출
            },
            child: const Text("복구하기", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // 4. 실제 복구 실행 로직 (요청하신 함수 규격 적용)
  Future<void> _executeRestore(String fileId) async {
    setState(() => _isSyncing = true);
    try {
      // 💡 [핵심] 네임드 파라미터 fileId 전달 및 리턴값(bool) 확인
      bool isSuccess = await _service.restoreDatabaseFromDrive(fileId: fileId);

      if (mounted) {
        if (isSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("✅ 복구 성공! 변경사항 적용을 위해 앱을 재시작하세요."),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 5),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("⚠️ 복구 실패: 파일 처리 중 오류가 발생했습니다."))
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("❌ 에러: $e"), backgroundColor: Colors.redAccent)
        );
      }
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: Text(widget.isFirstTime ? "초기 설정" : "설정 & 백업"),
        backgroundColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildSectionTitle("사용자 계정"),
          TextField(
            controller: _emailController,
            style: const TextStyle(color: Colors.white),
            decoration: _buildInputDecoration("이메일 주소 (ID)", Icons.email),
          ),
          const SizedBox(height: 10),
          Visibility(
            visible: false,
            maintainSize: false, // false면 공간도 안 차지함 (기본값)
            child: ElevatedButton(
              onPressed: () async {
                try {
                  // 1. 저장 시도 (로딩 인디케이터를 띄우는 것이 좋습니다)
                  await _service.saveBasicConfig(_emailController.text);
                  debugPrint("저장 성공!"); // 로그 확인용
                } catch (e) {
                  debugPrint("저장 중 에러 발생: $e");
                  // 에러가 나도 화면을 넘길지, 여기서 멈출지 결정
                }

                if (mounted) {
                  // 💡 첫 방문 여부와 상관없이 무조건 대시보드로 이동하게 수정
                  debugPrint('gogo dash board');
                  Navigator.pushReplacementNamed(context, '/');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigoAccent,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("기본 설정 저장", style: TextStyle(color: Colors.white)),
            ),
          ),

          const Divider(height: 10, color: Colors.white24),

          ElevatedButton(
            onPressed: () async {
              // try {
              //   //handleSignOut();
              //   //bool isSuccess = await _service.restoreDatabaseFromDrive(fileId: fileId);
              //   await _service.logOut();
              //
              //   debugPrint("로그 아웃 성공!"); // 로그 확인용
              // } catch (e) {
              //
              //   debugPrint("로그 아웃 중 에러 발생: $e");
              //   // 에러가 나도 화면을 넘길지, 여기서 멈출지 결정
              // }
              //
              // if (mounted) {
              //   // 💡 첫 방문 여부와 상관없이 무조건 대시보드로 이동하게 수정
              //   debugPrint('gogo dash board');
              //   Navigator.pushReplacementNamed(context, '/');
              // }
              try {
                // 1. 서비스의 로그아웃 호출 (내부에서 gv.email을 "guest@gmail.com"으로 바꿈)
                await _service.logOut();
                debugPrint("✅ 로그아웃 및 로컬 이메일 초기화 성공");

                if (mounted) {
                  await FirebaseAnalytics.instance.logEvent(
                    name: 'db_restore_success',
                    parameters: {
                      'user_id': gv.userId,
                      //'file_id': fileId,
                    },
                  );


                  // 2. 🔥 중요: 대시보드가 아니라 '로그인 화면'으로 보내고 스택을 싹 비움
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/login',
                        (route) => false, // 이 옵션이 이전 화면(대시보드 등)을 다 지워줍니다.
                  );
                }
              } catch (e) {
                debugPrint("🚨 로그아웃 에러: $e");
              }

            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pinkAccent,
              minimumSize: const Size(double.infinity, 50),
            ),
            child: const Text("로그 아웃", style: TextStyle(color: Colors.white)),
          ),

          const Divider(height: 10, color: Colors.white24),

          // 대시보드 즐겨찾기 설정 ⭐
          _buildDashboardSettingTile(context),

          const Divider(height: 30, color: Colors.white24),

          _buildSectionTitle("구글 드라이브 백업 (SQLite)"),
          _isSyncing
              ? const Center(child: Padding(padding: EdgeInsets.all(10), child: CircularProgressIndicator()))
              : ElevatedButton.icon(
            onPressed: _handleBackup,
            icon: const Icon(Icons.cloud_upload),
            label: const Text("지금 바로 DB 백업하기"),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700),
          ),

          const SizedBox(height: 30),
          const Text("최근 백업 이력 (클릭:복구 / 밀어서:삭제)", style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 10),

          // 백업 리스트 영역
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(15),
            ),
            child: _backupFiles.isEmpty && !_isSyncing
                ? const Padding(
              padding: EdgeInsets.all(40.0),
              child: Center(child: Text("기록 없음", style: TextStyle(color: Colors.white38))),
            )
                : ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _backupFiles.length,
              separatorBuilder: (_, __) => const Divider(color: Colors.white10, height: 1),
              itemBuilder: (context, index) {
                final file = _backupFiles[index];
                final fId = file.id ?? "";
                final dateStr = file.modifiedTime != null
                    ? DateFormat('yyyy-MM-dd HH:mm').format(file.modifiedTime!.toLocal())
                    : "알 수 없음";

                return Dismissible(
                  key: Key(fId),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    color: Colors.redAccent,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direction) async {
                    setState(() { _backupFiles.removeAt(index); });
                    await _service.deleteBackupFile(fId);
                  },
                  child: ListTile(
                    onTap: () => _showRestoreDialog(fId, dateStr), // 💡 클릭 시 복구 팝업
                    leading: const Icon(Icons.storage, color: Colors.amber, size: 22),
                    title: Text(file.name ?? "DB 파일", style: const TextStyle(color: Colors.white, fontSize: 13)),
                    subtitle: Text("백업: $dateStr", style: const TextStyle(color: Colors.white38, fontSize: 11)),
                    trailing: const Icon(Icons.history, color: Colors.blueAccent, size: 18),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 50),
        ],
      ),
    );
  }

  // --- UI Helpers ---
  Widget _buildSectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigoAccent)),
  );

  InputDecoration _buildInputDecoration(String label, IconData icon) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: Colors.white70),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
    prefixIcon: Icon(icon, color: Colors.indigoAccent),
  );
}
