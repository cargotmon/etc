import 'package:etc/core/tangle_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:etc/server/service/google/google_service.dart';
import 'package:etc/core/gv.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  Future<void> _handleGoogleSignIn(BuildContext context) async {
    final driveService = GoogleDriveService();

    try {
      // 기존 서비스에 정의된 _googleSignIn 객체로 로그인 시도
      // 만약 _googleSignIn이 private(_)이라면,
      // GoogleDriveService 내부에 로그인 함수를 하나 만드시는 게 좋습니다.
      final account = await driveService.signIn(); // 서비스에 로그인 함수가 있다고 가정

      if (account != null) {
        await gv.updateEmail(account.email);
        if (context.mounted) {
          // 로그인 정보 파이어베이스 남기기
          await FirebaseAnalytics.instance.logLogin(loginMethod: 'google');
          await FirebaseAnalytics.instance.logEvent(
            name: 'login_success',
            parameters: {'user_id': gv.userId},
          );
          // 로그인 정보 파이어베이스에 남기기.
          Navigator.pushReplacementNamed(context, '/');
        }
      }
    } catch (e) {
      debugPrint("로그인 에러: $e");
    }
    /*
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: ['https://www.googleapis.com'],
      );

      final account = await googleSignIn.signIn();

      if (account != null) {
        // 1. 전역 변수(gv)에 이메일 저장 및 DB 업데이트 로직 (기존 gv 활용)
        gv.email = account.email;
        //await gv.updateEmailInDb(account.email); // gv에 이런 함수가 있다고 가정
        await gv.updateEmail(account.email);

        // 2. 로그인 성공 후 대시보드로 이동
        if (context.mounted) {
          // 그냥 메인으로 가고 싶다면 '/'로 보내세요.
          Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
        }
      }
    } catch (error) {
      debugPrint("구글 로그인 에러: $error");
    }
     */
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            //const Text("D로그\n나의 일기장!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            TangleWrapper(
              child: Image.asset('assets/images/about.png'),
            ),
            // TangleWrapper(
            //   child: Image.asset('assets/images/login.png'),
            // ),
            const SizedBox(height: 20),
            TangleWrapper(
              child: SizedBox(
                //width: 400,  // 원하는 너비 (예: 150)
                //height: 150, // 원하는 높이
                child: Image.asset(
                  'assets/images/login.png',
                  fit: BoxFit.contain, // 이미지 비율 유지하며 박스 안에 맞춤
                ),
              ),
            ),
            const Text("감정X통\n(Emotion Trash Can)", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              icon: const Icon(Icons.login),
              label: const Text("구글 계정으로 시작하기", style: TextStyle(color: Colors.yellow,fontSize: 18, fontWeight: FontWeight.bold)),
              onPressed: () => _handleGoogleSignIn(context),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
            ),

            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }
}
