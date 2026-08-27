import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:etc/ui/screen/chagebu_local/chagebu_model.dart';

class AnalyticsPriceChart extends StatelessWidget {
  final List<ChagebuPricePoint> data;

  const AnalyticsPriceChart({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Card(
        color: Color(0xff222831),
        child: SizedBox(
          height: 320,
          child: Center(
            child: Text(
              "주유 데이터가 없습니다.",
              style: TextStyle(color: Colors.white54),
            ),
          ),
        ),
      );
    }

    final zoom = ZoomPanBehavior(
      enablePanning: true,
      enablePinching: true,
      zoomMode: ZoomMode.x,
    );

    return Card(
      color: const Color(0xff222831),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.local_gas_station, color: Colors.orange),
                SizedBox(width: 8),
                Text(
                  "주유 단가 추이",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            SizedBox(
              height: 260,
              child: SfCartesianChart(
                backgroundColor: Colors.transparent,
                zoomPanBehavior: zoom,
                tooltipBehavior: TooltipBehavior(enable: true),
                primaryXAxis: DateTimeAxis(
                  intervalType: DateTimeIntervalType.months,
                  labelStyle: const TextStyle(color: Colors.white70, fontSize: 10),
                ),
                primaryYAxis: NumericAxis(
                  title: AxisTitle(
                    text: "원/L",
                    textStyle: const TextStyle(color: Colors.white70),
                  ),
                  labelStyle: const TextStyle(color: Colors.white70, fontSize: 10),
                ),
                series: [
                  LineSeries<ChagebuPricePoint, DateTime>(
                    dataSource: data,
                    xValueMapper: (e, _) => e.date,
                    yValueMapper: (e, _) => e.unitPrice,
                    width: 3,
                    markerSettings: const MarkerSettings(
                      isVisible: true,
                      width: 7,
                      height: 7,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _item("평균", _avg(data).toStringAsFixed(0), "원"),
                _item("최고", _max(data).toStringAsFixed(0), "원"),
                _item("최저", _min(data).toStringAsFixed(0), "원"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(String title, String value, String unit) {
    return Column(
      children: [
        Text(title, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 6),
        Text(
          "$value $unit",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  double _avg(List<ChagebuPricePoint> rows) {
    if (rows.isEmpty) return 0;
    return rows.map((e) => e.unitPrice).reduce((a, b) => a + b) / rows.length;
  }

  double _max(List<ChagebuPricePoint> rows) {
    return rows.map((e) => e.unitPrice).reduce((a, b) => a > b ? a : b);
  }

  double _min(List<ChagebuPricePoint> rows) {
    return rows.map((e) => e.unitPrice).reduce((a, b) => a < b ? a : b);
  }
}