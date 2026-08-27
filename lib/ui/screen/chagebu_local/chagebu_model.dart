//
class ChagebuAnalyticsResult {
  final List<Map<String, dynamic>> rows;
  //final ChagebuSummary summary;
  final List<ChagebuSummary> summaries;
  final List<ChagebuPricePoint> priceChart;
  final List<ChagebuEfficiencyPoint> efficiencyChart;
  final List<ChagebuMonthlyCost> monthlyCostChart;
  final List<ChagebuServiceHistory> serviceHistory;

  const ChagebuAnalyticsResult({
    required this.rows,
    required this.summaries,
    required this.priceChart,
    required this.efficiencyChart,
    required this.monthlyCostChart,
    required this.serviceHistory,
    //required List<ChagebuServiceHistory> serviceHistory,
  });
}


// 단가차트
class ChagebuPricePoint {
  final DateTime date;
  final double unitPrice;
  final String carName;
  final double liter;

  const ChagebuPricePoint({
    required this.date,
    required this.unitPrice,
    required this.carName,
    required this.liter,
  });
}


// 연비 차트
class ChagebuEfficiencyPoint {
  final DateTime date;
  final double efficiency;
  final String carName;
  final double tripKm;

  const ChagebuEfficiencyPoint({
    required this.date,
    required this.efficiency,
    required this.carName,
    required this.tripKm,
  });
}


// 울별 주유비
class ChagebuMonthlyCost {
  final String month;
  final int totalPrice;
  final double totalLiter;
  final int count;

  const ChagebuMonthlyCost({
    required this.month,
    required this.totalPrice,
    required this.totalLiter,
    required this.count,
  });
}


// 차량 요약
class ChagebuSummary {
  final String carName;
  final int fuelCount;
  final double totalKm;
  final int totalPrice;
  final double avgEfficiency;
  final double avgUnitPrice;
  final double maxUnitPrice;
  final double minUnitPrice;

  const ChagebuSummary({
    required this.carName,
    required this.fuelCount,
    required this.totalKm,
    required this.totalPrice,
    required this.avgEfficiency,
    required this.avgUnitPrice,
    required this.maxUnitPrice,
    required this.minUnitPrice,
  });
}


// 정비 히스토리
class ChagebuServiceHistory {
  final String carName;
  final DateTime date;
  final String div2;
  final double km;
  final int price;
  final String memo;
  final String location;

  const ChagebuServiceHistory({
    required this.carName,
    required this.date,
    required this.div2,
    required this.km,
    required this.price,
    required this.memo,
    required this.location,

  });





} // end of class