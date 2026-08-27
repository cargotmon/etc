import 'package:flutter/cupertino.dart';
import '/server/control/database_helper.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

class gv {
  static String email = "guest@gmail.com"; // 기본값

  // 이메일에서 @ 앞부분만 추출하여 아이디로 사용
  static String get userId => email.contains('@') ? email.split('@')[0] : email;

  static bool doSaveServer = false;
  static bool doSaveLocal = true;

  // 동기화 가능 여부.. 변수.
  static bool get canSync => email == "cargotmon@gmail.com";

  // 앱 시작 시 호출
  static Future<void> loadSettingsFromDb() async {
    final List<Map<String, dynamic>> settings = await DatabaseHelper.instance.getAllSettings();
    for (var row in settings) {
      if (row['key'] == 'user_email') {
        email = row['value'];
      }
    }

    // Login 성공 시점 혹은 gv.updateEmail 내부에 추가
    await FirebaseAnalytics.instance.setUserId(id: gv.email);
    await FirebaseAnalytics.instance.setUserProperty(name: 'user_id_alias', value: gv.userId);

  }

  // 로그인 시 호출
  static Future<void> updateEmail(String newEmail) async {
    email = newEmail;
    await DatabaseHelper.instance.saveSetting('user_email', newEmail);
  }

  static Future<void> logout() async {
    // 1. 메모리 초기화
    email = "guest@gmail.com";

    // 2. 로컬 DB 초기화 (기존 유저 아이디를 지우고 게스트로 덮어씀)
    await DatabaseHelper.instance.saveSetting('user_email', "guest@gmail.com");

    debugPrint("🧹 gv 메모리 및 DB 아이디 초기화 완료");
  }

}
