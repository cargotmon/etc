import 'package:flutter/material.dart';
import 'package:etc/core/tangle_wrapper.dart'; // 공용 젤리 래퍼
import 'package:etc/ui/screen/web/web_view.dart'; // 방금 주신 웹뷰 파일 경로

class LinkBox extends StatelessWidget {
  final String url;
  final String title;
  final IconData icon;
  final Color activeColor;

  const LinkBox({
    super.key,
    required this.url,
    this.title = "웹페이지",
    this.icon = Icons.language,
    this.activeColor = Colors.indigoAccent,
  });

  @override
  Widget build(BuildContext context) {
    return TangleWrapper(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => CommonWebView(url: url, title: title)),
        );
      },
        child: ConstrainedBox(
          // ⭐ 최대/최소 크기를 제한해서 화면을 다 채우지 못하게 막음
          constraints: const BoxConstraints(
            maxWidth: 120,
            maxHeight: 120,
          ),
      child: AspectRatio(
        aspectRatio: 1.0, // ⭐ 박스를 항상 정사각형으로 유지 (비율 깨짐 방지)
        child: Container(
          // ⭐ 내부 여백을 주어 글자가 테두리에 붙지 않게 함
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          decoration: BoxDecoration(
            color: activeColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: activeColor.withOpacity(0.4), width: 1.2),
          ),
          child: LayoutBuilder( // ⭐ 부모 크기에 맞춰 폰트 사이즈 등을 조절하기 위함
            builder: (context, constraints) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: activeColor, size: constraints.maxHeight * 0.3), // 아이콘 크기 유동적
                  const SizedBox(height: 8),
                  const Text(
                    "바로가기",
                    style: TextStyle(color: Colors.white38, fontSize: 10),
                  ),
                  const SizedBox(height: 4),
                  // ⭐ 텍스트 영역: 글자가 길면 줄바꿈 대신 '...' 처리 및 정렬
                  Flexible(
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      maxLines: 2, // 두 줄까지 허용
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: activeColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        height: 1.2, // 줄간격 조절
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        ),
      ),
    );
  }
}
