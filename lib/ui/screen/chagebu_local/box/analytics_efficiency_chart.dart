import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import 'package:etc/ui/screen/chagebu_local/chagebu_model.dart';

class AnalyticsEfficiencyChart extends StatelessWidget {

  final List<ChagebuEfficiencyPoint> data;

  const AnalyticsEfficiencyChart({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {

    if (data.isEmpty) {

      return _empty();

    }

    final zoom = ZoomPanBehavior(
      enablePinching: true,
      enablePanning: true,
      zoomMode: ZoomMode.x,
    );

    return Card(

      color: const Color(0xff222831),

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),

      child: Padding(

        padding: const EdgeInsets.all(16),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            const Row(

              children: [

                Icon(
                  Icons.speed,
                  color: Colors.lightBlueAccent,
                ),

                SizedBox(width: 8),

                Text(

                  "연비 추이",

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

                tooltipBehavior: TooltipBehavior(
                  enable: true,
                ),

                primaryXAxis: DateTimeAxis(

                  intervalType: DateTimeIntervalType.months,

                  labelStyle: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                  ),

                ),

                primaryYAxis: NumericAxis(

                  title: AxisTitle(
                    text: "km/L",
                    textStyle: const TextStyle(
                      color: Colors.white70,
                    ),
                  ),

                  labelStyle: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                  ),

                ),

                series: [

                  LineSeries<ChagebuEfficiencyPoint, DateTime>(

                    dataSource: data,

                    xValueMapper:
                        (p, _) => p.date,

                    yValueMapper:
                        (p, _) => p.efficiency,

                    width: 3,

                    markerSettings:
                    const MarkerSettings(

                      isVisible: true,

                      width: 7,

                      height: 7,

                    ),

                    dataLabelSettings:
                    const DataLabelSettings(

                      isVisible: false,

                    ),

                  ),

                ],

              ),

            ),

            const SizedBox(height: 12),

            Row(

              mainAxisAlignment:
              MainAxisAlignment.spaceAround,

              children: [

                _info(

                  "평균",

                  _avg(data)
                      .toStringAsFixed(1),

                  "km/L",

                ),

                _info(

                  "최고",

                  _max(data)
                      .toStringAsFixed(1),

                  "km/L",

                ),

                _info(

                  "최저",

                  _min(data)
                      .toStringAsFixed(1),

                  "km/L",

                ),

              ],

            ),

          ],

        ),

      ),

    );

  }

  Widget _info(

      String title,

      String value,

      String unit,

      ) {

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

  Widget _empty() {

    return Card(

      color: const Color(0xff222831),

      child: const SizedBox(

        height: 320,

        child: Center(

          child: Text(

            "연비 데이터가 없습니다.",

            style: TextStyle(

              color: Colors.white54,

            ),

          ),

        ),

      ),

    );

  }

  double _avg(
      List<ChagebuEfficiencyPoint> rows){

    if(rows.isEmpty) return 0;

    double sum=0;

    for(final e in rows){

      sum+=e.efficiency;

    }

    return sum/rows.length;

  }

  double _max(
      List<ChagebuEfficiencyPoint> rows){

    if(rows.isEmpty) return 0;

    double value=rows.first.efficiency;

    for(final e in rows){

      if(e.efficiency>value){

        value=e.efficiency;

      }

    }

    return value;

  }

  double _min(
      List<ChagebuEfficiencyPoint> rows){

    if(rows.isEmpty) return 0;

    double value=rows.first.efficiency;

    for(final e in rows){

      if(e.efficiency<value){

        value=e.efficiency;

      }

    }

    return value;

  }

}