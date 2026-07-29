import 'package:flutter/material.dart';
import 'package:etc/core/tangle_wrapper.dart';
import 'package:etc/ui/screen/web/web_view.dart';

class ExchangeBox extends StatelessWidget {
  final String rate; // 예: "1,345.50"
  final String status; // "▲ 1.50" 또는 "▼ 0.80"
  final Color activeColor = Colors.tealAccent;

  const ExchangeBox({
    super.key,
    this.rate = "1,340.20", // 초기값 (실제론 API 연동 필요)
    this.status = "▲ 2.10",
  });

  @override
  Widget build(BuildContext context) {
    return TangleWrapper(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const CommonWebView(
              url: "https://m.stock.naver.com",
              title: "실시간 환율",
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: activeColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: activeColor.withOpacity(0.3), width: 1.2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.currency_exchange_rounded, color: Colors.tealAccent, size: 24),
            const SizedBox(height: 6),
            const Text("원/달러 환율", style: TextStyle(color: Colors.white38, fontSize: 10)),
            const SizedBox(height: 2),
            Text(rate, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
            Text(
              status,
              style: TextStyle(
                color: status.contains('▲') ? Colors.redAccent : Colors.blueAccent,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
