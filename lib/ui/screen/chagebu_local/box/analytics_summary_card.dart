import 'package:flutter/material.dart';
import 'package:etc/ui/screen/chagebu_local/chagebu_model.dart';

class AnalyticsSummaryCard extends StatelessWidget {

  final ChagebuSummary summary;

  const AnalyticsSummaryCard({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {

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

            Text(
              summary.carName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            // Row(
            //   children: [
            //
            //     Expanded(
            //       child: _item(
            //         "평균연비",
            //         "${summary.avgEfficiency.toStringAsFixed(1)} km/L",
            //         Icons.speed,
            //         Colors.lightBlue,
            //       ),
            //     ),
            //
            //     Expanded(
            //       child: _item(
            //         "평균단가",
            //         "${summary.avgUnitPrice.toStringAsFixed(0)} 원",
            //         Icons.local_gas_station,
            //         Colors.orange,
            //       ),
            //     ),
            //
            //   ],
            // ),
            //
            // const SizedBox(height: 16),
            //
            // Row(
            //   children: [
            //
            //     Expanded(
            //       child: _item(
            //         "주유횟수",
            //         "${summary.fuelCount} 회",
            //         Icons.receipt_long,
            //         Colors.green,
            //       ),
            //     ),
            //
            //     Expanded(
            //       child: _item(
            //         "총주유비",
            //         "${summary.totalPrice.toString()} 원",
            //         Icons.attach_money,
            //         Colors.redAccent,
            //       ),
            //     ),
            //
            //   ],
            // ),
            Row(
              children: [

                Expanded(
                  child: _item(
                    "평균연비",
                    "${summary.avgEfficiency.toStringAsFixed(1)} km/L",
                    Icons.speed,
                    Colors.lightBlue,
                  ),
                ),

                Expanded(
                  child: _item(
                    "평균단가",
                    "${summary.avgUnitPrice.toStringAsFixed(0)} 원",
                    Icons.local_gas_station,
                    Colors.orange,
                  ),
                ),

                Expanded(
                  child: _item(
                    "주유횟수",
                    "${summary.fuelCount} 회",
                    Icons.receipt_long,
                    Colors.green,
                  ),
                ),

                Expanded(
                  child: _item(
                    "총주유비",
                    "${summary.totalPrice} 원",
                    Icons.attach_money,
                    Colors.redAccent,
                  ),
                ),

              ],
            ),

          ],

        ),

      ),

    );

  }

  Widget _item(
      String title,
      String value,
      IconData icon,
      Color color,
      ) {

    return Column(

      children: [

        Icon(
          icon,
          color: color,
          size: 28,
        ),

        const SizedBox(height: 6),

        Text(
          title,
          style: const TextStyle(
            color: Colors.white60,
            fontSize: 12,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          value,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),

      ],

    );

  }

}