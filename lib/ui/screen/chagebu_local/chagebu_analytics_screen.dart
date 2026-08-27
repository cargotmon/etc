import 'package:flutter/material.dart';

import 'package:etc/core/gv.dart';

import 'package:etc/ui/screen/chagebu_local/chagebu_model.dart';
import 'package:etc/ui/screen/chagebu_local/chagebu_analytics_service.dart';

import 'package:etc/ui/screen/chagebu_local/box/analytics_summary_card.dart';
import 'package:etc/ui/screen/chagebu_local/box/analytics_price_chart.dart';
import 'package:etc/ui/screen/chagebu_local/box/analytics_efficiency_chart.dart';
import 'package:etc/ui/screen/chagebu_local/box/analytics_monthly_chart.dart';
import 'package:etc/ui/screen/chagebu_local/box/analytics_service_history.dart';

class ChagebuAnalyticsScreen extends StatefulWidget {

  const ChagebuAnalyticsScreen({
    super.key,
  });

  @override
  State<ChagebuAnalyticsScreen> createState() =>
      _ChagebuAnalyticsScreenState();

}

class _ChagebuAnalyticsScreenState
    extends State<ChagebuAnalyticsScreen> {

  final ChagebuAnalyticsService _service =
  ChagebuAnalyticsService();

  late ChagebuAnalyticsResult analytics;

  bool _loading = true;

  String? _selectedCar;

  final List<String> _cars = [];

  @override
  void initState() {
    super.initState();

    _load();
  }

  Future<void> _load() async {

    setState(() {
      _loading = true;
    });

    try {

      analytics = await _service.load(gv.email);

      print("summary : ${analytics.summaries.length}");

      _cars
        ..clear()
        ..addAll(
          analytics.summaries.map((e) => e.carName),
        );

      if (_cars.isNotEmpty) {
        _selectedCar ??= _cars.first;
      }

    } catch (e, s) {

      print(e);
      print(s);

    } finally {

      if (mounted) {
        setState(() {
          _loading = false;
        });
      }

    }

  }

  ChagebuSummary get currentSummary {
    return analytics.summaries.firstWhere(

          (e) => e.carName == _selectedCar,

    );
  }

  List<ChagebuPricePoint> get currentPriceChart {
    return analytics.priceChart

        .where(
          (e) =>
      e.carName ==
          _selectedCar,
    )

        .toList();
  }

  List<ChagebuEfficiencyPoint>
  get currentEfficiencyChart {
    return analytics.efficiencyChart

        .where(
          (e) =>
      e.carName ==
          _selectedCar,
    )

        .toList();
  }

  List<ChagebuMonthlyCost>
  get currentMonthlyChart {
    return analytics.monthlyCostChart;
  }

  List<ChagebuServiceHistory>
  get currentServiceHistory {
    return analytics.serviceHistory

        .where(
          (e) =>
      e.carName ==
          _selectedCar,
    )

        .toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(

        backgroundColor:
        Color(0xff1b1e23),

        body: Center(

          child:
          CircularProgressIndicator(),

        ),

      );
    }

    return DefaultTabController(

      length: 3,

      child: Scaffold(

        backgroundColor:
        const Color(0xff1b1e23),

        appBar: AppBar(

          backgroundColor:
          Colors.transparent,

          centerTitle: true,

          title: const Text(
            "차량 분석",
          ),

        ),

        body: Column(

          children: [
            Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),

              child:
              DropdownButtonFormField<String>(

                value:
                _selectedCar,

                dropdownColor:
                Colors.grey.shade900,

                decoration:
                const InputDecoration(

                  labelText:
                  "차량",

                  border:
                  OutlineInputBorder(),

                ),

                items: _cars

                    .map(

                      (e) =>

                      DropdownMenuItem(

                        value: e,

                        child:
                        Text(e),

                      ),

                )

                    .toList(),

                onChanged: (v) {
                  setState(() {
                    _selectedCar =
                        v;
                  });
                },

              ),

            ),

            Padding(

              padding:
              const EdgeInsets.symmetric(
                horizontal: 16,
              ),

              child:
              AnalyticsSummaryCard(

                summary:
                currentSummary,

              ),

            ),

            const SizedBox(
              height: 4,
            ),

            const TabBar(

              tabs: [

                Tab(
                  text: "주유",
                ),

                Tab(
                  text: "연비",
                ),

                Tab(
                  text: "정비",
                ),

              ],

            ),

            Expanded(

              child: SafeArea (
                top: false,
                  child:TabBarView(
                  children: [
                    _buildFuelTab(),
                    _buildEfficiencyTab(),
                    _buildServiceTab(),
                  ],
                ),

              ),

            ),

          ],

        ),

      ),

    );
  }

  Widget _buildFuelTab() {
    return RefreshIndicator(

      onRefresh: _load,

      child: ListView(

        padding: const EdgeInsets.all(16),

        children: [

          AnalyticsPriceChart(
            data: currentPriceChart,
          ),

          const SizedBox(height: 20),

          AnalyticsMonthlyChart(
            data: currentMonthlyChart,
          ),

        ],

      ),

    );
  }

  Widget _buildEfficiencyTab() {
    return RefreshIndicator(

      onRefresh: _load,

      child: ListView(

        padding: const EdgeInsets.all(16),

        children: [

          AnalyticsEfficiencyChart(
            data: currentEfficiencyChart,
          ),

        ],

      ),

    );
  }

  Widget _buildServiceTab() {
    return RefreshIndicator(

      onRefresh: _load,

      child: ListView(

        padding: const EdgeInsets.all(16),

        children: [

          AnalyticsServiceHistory(
            data: currentServiceHistory,
          ),

        ],

      ),

    );
  }

}