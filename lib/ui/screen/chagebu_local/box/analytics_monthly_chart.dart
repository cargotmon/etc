import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:etc/ui/screen/chagebu_local/chagebu_model.dart';

class AnalyticsMonthlyChart extends StatelessWidget {
  final List<ChagebuMonthlyCost> data;

  const AnalyticsMonthlyChart({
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
              '월별 데이터가 없습니다.',
              style: TextStyle(color: Colors.white54),
            ),
          ),
        ),
      );
    }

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
                Icon(Icons.bar_chart, color: Colors.greenAccent),
                SizedBox(width: 8),
                Text(
                  "월별 주유 분석",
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
              height: 300,
              child: SfCartesianChart(
                legend: const Legend(
                  isVisible: true,
                  textStyle: TextStyle(color: Colors.white70),
                ),

                tooltipBehavior: TooltipBehavior(enable: true),

                primaryXAxis: CategoryAxis(
                  labelStyle: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                ),

                primaryYAxis: NumericAxis(
                  title: AxisTitle(
                    text: "주유비",
                    textStyle: const TextStyle(color: Colors.white70),
                  ),
                  labelStyle: const TextStyle(
                    color: Colors.white70,
                  ),
                ),

                axes: <ChartAxis>[
                  NumericAxis(
                    name: 'countAxis',
                    opposedPosition: true,
                    title: AxisTitle(
                      text: '주유횟수',
                      textStyle: const TextStyle(color: Colors.white70),
                    ),
                    labelStyle: const TextStyle(color: Colors.white70),
                  ),
                ],

                series: [

                  ColumnSeries<ChagebuMonthlyCost, String>(
                    name: '주유비',
                    dataSource: data,
                    xValueMapper: (e, _) => e.month,
                    yValueMapper: (e, _) => e.totalPrice,
                    borderRadius: BorderRadius.circular(4),
                  ),

                  LineSeries<ChagebuMonthlyCost, String>(
                    name: '횟수',
                    yAxisName: 'countAxis',
                    dataSource: data,
                    xValueMapper: (e, _) => e.month,
                    yValueMapper: (e, _) => e.count,
                    markerSettings: const MarkerSettings(
                      isVisible: true,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [

                _item(
                  "총 주유비",
                  "${_totalMoney(data)}원",
                ),

                _item(
                  "총 주유량",
                  "${_totalLiter(data).toStringAsFixed(1)}L",
                ),

                _item(
                  "총 횟수",
                  "${_totalCount(data)}회",
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(String title, String value) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  int _totalMoney(List<ChagebuMonthlyCost> rows) {
    return rows.fold(0, (sum, e) => sum + e.totalPrice);
  }

  double _totalLiter(List<ChagebuMonthlyCost> rows) {
    return rows.fold(0.0, (sum, e) => sum + e.totalLiter);
  }

  int _totalCount(List<ChagebuMonthlyCost> rows) {
    return rows.fold(0, (sum, e) => sum + e.count);
  }
}