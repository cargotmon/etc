import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:etc/ui/screen/chagebu_local/chagebu_model.dart';

class AnalyticsServiceHistory extends StatelessWidget {
  final List<ChagebuServiceHistory> data;

  const AnalyticsServiceHistory({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Card(
        color: Color(0xff222831),
        child: SizedBox(
          height: 180,
          child: Center(
            child: Text(
              "정비 이력이 없습니다.",
              style: TextStyle(color: Colors.white54),
            ),
          ),
        ),
      );
    }

    return Card(
      color: const Color(0xff222831),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            const Row(
              children: [
                Icon(Icons.build, color: Colors.orange),
                SizedBox(width: 8),
                Text(
                  "정비 이력",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: data.length,
              separatorBuilder: (_, __) => const Divider(
                color: Colors.white12,
              ),
              itemBuilder: (_, index) {

                final item = data[index];

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Container(
                      width: 10,
                      height: 10,
                      margin: const EdgeInsets.only(top: 8),
                      decoration: const BoxDecoration(
                        color: Colors.orange,
                        shape: BoxShape.circle,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Text(
                            item.div2,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            DateFormat('yyyy-MM-dd').format(item.date),
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            "${item.km.toStringAsFixed(0)} km",
                            style: const TextStyle(color: Colors.white70),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            NumberFormat('#,###').format(item.price) + " 원",
                            style: const TextStyle(
                              color: Colors.lightGreenAccent,
                            ),
                          ),

                          if (item.location.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              item.location,
                              style: const TextStyle(
                                color: Colors.white60,
                              ),
                            ),
                          ],

                          if (item.memo.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              item.memo,
                              style: const TextStyle(
                                color: Colors.white38,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}