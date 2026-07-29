import 'package:flutter/material.dart';
import 'package:etc/core/tangle_wrapper.dart'; // 공용 젤리 래퍼
import 'package:etc/ui/screen/web/web_view.dart'; // 웹뷰 위젯

class ExchangeWebBox extends StatelessWidget {
  final String userId;
  final String date;

  const ExchangeWebBox({
    super.key,
    required this.userId,
    required this.date
  });

  @override
  Widget build(BuildContext context) {
    // 환율/금융 느낌의 Teal 색상
    const Color activeColor = Colors.tealAccent;

    return TangleWrapper(
      onTap: () {
        // 클릭 시 네이버 실시간 환율 웹뷰로 이동
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const CommonWebView(
              url: "https://m.stock.naver.com",
              title: "실시간 원/달러 환율",
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          // 다른 박스들과 동일한 다크 감성 테두리/배경
          color: activeColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: activeColor.withOpacity(0.4),
            width: 1.2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.currency_exchange_rounded,
              color: activeColor,
              size: 28,
            ),
            const SizedBox(height: 8),
            const Text(
              "환율 정보",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              "실시간 확인 >",
              style: TextStyle(
                color: activeColor,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
