import 'package:etc/core/tangle_icon.dart';
import 'package:etc/core/tangle_wrapper.dart' show TangleWrapper;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppInfoPage_ETC extends StatelessWidget {
  const AppInfoPage_ETC({super.key});

  // ⭐ 버전을 비동기로 가져오는 함수
  Future<String> _getAppVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    // 버전(1.0.0)과 빌드번호(6)를 합쳐서 반환
    return "v${packageInfo.version} +${packageInfo.buildNumber}";
  }

  Future<void> _launchURL() async {
    final Uri url = Uri.parse('https://lsj.kr');
    // mode를 외부 브라우저 실행으로 설정하면 더 잘 열립니다.
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text("프로그램 정보", style: TextStyle(fontSize: 18)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. 상단 고양이 이미지 (about.png)
            // 내려다보는 느낌을 주기 위해 상단에 꽉 차게 배치하거나 여백 조절
            Image.asset(
              'assets/images/about.png',
              width: double.infinity,
              fit: BoxFit.contain,
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                children: [
                  // 2. 앱 타이틀 영역 (중간 아이콘 app_icon2.png)
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      image: const DecorationImage(
                        image: AssetImage('assets/images/app_icon2.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Emotion Trash Can",
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    "D-Log Project v1.0.0",
                    style: TextStyle(color: Colors.white38, fontSize: 13),
                  ),
                  const SizedBox(height: 32),
                  // 3. 서비스 소개 (아이콘 소문자로 수정)
                  _buildInfoCard(
                    title: "D-Log (Daily Log)",
                    content: "당신의 하루를 날씨와 감정, 그리고 소비로 기록하세요.",
                    icon: Icons.history_edu, // 소문자로 변경하여 에러 해결
                  ),
                  const SizedBox(height: 12),
                  _buildInfoCard(
                    title: "Emotion Trash Can",
                    content: "버리고 싶은 감정이나 기억을 비워내세요.",
                    icon: Icons.delete_sweep_outlined,
                  ),

                  const SizedBox(height: 32),

                  // 4. 웹사이트 링크 버튼
                  InkWell(
                    onTap: _launchURL,
                    borderRadius: BorderRadius.circular(15),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.pinkAccent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.pinkAccent.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.language, color: Colors.pinkAccent, size: 20),
                          SizedBox(width: 10),
                          Text(
                            "공식 홈페이지 방문하기 (lsj.kr)",
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ⭐ 버전 표시 부분 (FutureBuilder 사용)
                  FutureBuilder<String>(
                    future: _getAppVersion(),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return Text(
                          "현재 버전: ${snapshot.data}",
                          style: const TextStyle(color: Colors.white24, fontSize: 13),
                        );
                      }
                      return const SizedBox.shrink(); // 데이터 로딩 전엔 숨김
                    },
                  ),

                  const SizedBox(height: 40),
                  const Text(
                    "© 2024 LSJ. All rights reserved.",
                    style: TextStyle(color: Colors.white24, fontSize: 11),
                  ),
                  const SizedBox(height: 20),

                  //const TangleIcon(),
                  // 1. 쓰레기통 아이콘 (TangleIcon 사용)
                  TangleIcon(
                    icon: Icons.auto_delete_outlined,
                    color: Colors.pinkAccent,
                  ),

                  const SizedBox(height: 20),

// 2. 히스토리 아이콘 (파란색)
                  TangleIcon(
                    icon: Icons.history_edu,
                    color: Colors.blueAccent,
                  ),

                  const SizedBox(height: 20),

// 3. 고양이 아이콘 (오렌지색)
                  TangleIcon(
                    icon: Icons.pets,
                    color: Colors.orangeAccent,
                  ),

                  const SizedBox(height: 20),

                  TangleWrapper(
                    child: Image.asset('assets/images/about.png'),
                  ),

                  const SizedBox(height: 20),

                  // Center(
                  //   child: Container(
                  //     width: 100,
                  //     height: 100,
                  //     decoration: BoxDecoration(
                  //       color: Colors.pinkAccent.withOpacity(0.1),
                  //       borderRadius: BorderRadius.circular(25),
                  //       border: Border.all(color: Colors.pinkAccent.withOpacity(0.3), width: 2),
                  //     ),
                  //     child: const Icon(Icons.auto_delete_outlined, size: 50, color: Colors.pinkAccent),
                  //   ),
                  // ),
                  const SizedBox(height: 100),

                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({required String title, required String content, required IconData icon}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.pinkAccent, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 4),
                Text(content, style: const TextStyle(color: Colors.white60, fontSize: 13, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
