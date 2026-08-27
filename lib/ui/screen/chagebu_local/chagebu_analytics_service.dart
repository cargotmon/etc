import 'package:etc/server/control/database_helper.dart';
import 'package:etc/ui/screen/chagebu_local/chagebu_model.dart';
import 'package:sqflite/sqflite.dart';

class ChagebuAnalyticsService {

  Future<ChagebuAnalyticsResult> load(String email) async {
    final rows = await _loadRows(email);
    final summaries = _buildSummaries(rows);
    final priceChart = _buildPriceChart(rows);
    final efficiencyChart = _buildEfficiencyChart(rows);
    final monthlyCost = _buildMonthlyCost(rows);
    //final List<ChagebuServiceHistory> serviceHistory;
    final serviceHistory = _buildServiceHistory(rows);

    return ChagebuAnalyticsResult(
      rows: rows,
      summaries: summaries,
      priceChart: priceChart,
      efficiencyChart: efficiencyChart,
      monthlyCostChart: monthlyCost,
      serviceHistory: serviceHistory,
    );
  }

  Future<List<Map<String, dynamic>>> _loadRows(String email) async {

    final Database db =
    await DatabaseHelper.instance.database;

    return await db.query(
      'chagebu',
      where: 'user_email=?',
      whereArgs: [email],
      orderBy: 'car_nm ASC, dttm ASC',
    );

  }

  ////////////////////////////////////////////////////////////////
  /// 차량별 그룹핑
  ////////////////////////////////////////////////////////////////

  Map<String, List<Map<String, dynamic>>> _groupByCar(
      List<Map<String, dynamic>> rows) {

    final Map<String, List<Map<String, dynamic>>> result = {};

    for (final row in rows) {

      final car = row['car_nm'].toString();

      result.putIfAbsent(car, () => []);

      result[car]!.add(row);

    }

    return result;

  }

  ////////////////////////////////////////////////////////////////
  /// 차량별 Summary
  ////////////////////////////////////////////////////////////////

  List<ChagebuSummary> _buildSummaries(
      List<Map<String, dynamic>> rows) {

    final grouped = _groupByCar(rows);

    final List<ChagebuSummary> result = [];

    for (final car in grouped.keys) {

      result.add(
        _buildSummary(grouped[car]!),
      );

    }

    return result;

  }

  ////////////////////////////////////////////////////////////////
  /// 차량 하나 Summary
  ////////////////////////////////////////////////////////////////

  ChagebuSummary _buildSummary(
      List<Map<String, dynamic>> rows) {

    if (rows.isEmpty) {

      return const ChagebuSummary(
        carName: '',
        fuelCount: 0,
        totalKm: 0,
        totalPrice: 0,
        avgEfficiency: 0,
        avgUnitPrice: 0,
        maxUnitPrice: 0,
        minUnitPrice: 0,
      );

    }

    int fuelCount = 0;
    int totalPrice = 0;
    double totalKm = 0;
    double totalLiter = 0;
    double totalTripKm = 0;
    double maxUnitPrice = 0;
    double minUnitPrice = double.infinity;
    double? prevKm;

    for (final row in rows) {

      if (row['div'] != '주유') {
        continue;
      }

      fuelCount++;

      final km = _toDouble(row['km']);
      final price = _toInt(row['price']);

      final unitPrice = _toDouble(row['unit_price']);

      totalKm = km;

      totalPrice += price;

      if (unitPrice > 0) {
        totalLiter += price / unitPrice;
      }

      if (unitPrice > maxUnitPrice) {
        maxUnitPrice = unitPrice;
      }

      if (unitPrice < minUnitPrice) {
        minUnitPrice = unitPrice;
      }

      if (prevKm != null) {
        totalTripKm += (km - prevKm);
      }

      prevKm = km;

    }

    if (minUnitPrice == double.infinity) {
      minUnitPrice = 0;
    }

    final double avgUnitPrice =
    totalLiter > 0
        ? totalPrice.toDouble() / totalLiter
        : 0.0;

    final double avgEfficiency =
    totalLiter > 0
        ? totalTripKm / totalLiter
        : 0.0;

    return ChagebuSummary(
      carName: rows.first['car_nm'] ?? '',
      fuelCount: fuelCount,
      totalKm: totalKm,
      totalPrice: totalPrice,
      avgEfficiency: avgEfficiency,
      avgUnitPrice: avgUnitPrice,
      maxUnitPrice: maxUnitPrice,
      minUnitPrice: minUnitPrice,
    );

  }


  ////////////////////////////////////////////////////////////////
  /// 단가 차트
  ////////////////////////////////////////////////////////////////

  List<ChagebuPricePoint> _buildPriceChart(
      List<Map<String, dynamic>> rows) {

    final List<ChagebuPricePoint> result = [];

    for (final row in rows) {

      // 주유만
      if (row['div'] != '주유') {
        continue;
      }

      result.add(
        ChagebuPricePoint(
          date: _toDate(row['dttm']),
          unitPrice: _toDouble(row['unit_price']),
          carName: row['car_nm'].toString(),
          liter: _toDouble(row['liter']),
        ),
      );
    }

    // 날짜순 정렬
    result.sort(
          (a, b) => a.date.compareTo(b.date),
    );

    return result;
  }



  // 히스토리
  // List<ChagebuPricePoint> _buildServiceHistory(
  //     List<Map<String, dynamic>> rows) {
  //
  //   final List<ChagebuPricePoint> result = [];
  //
  //   return result;
  // }
  List<ChagebuServiceHistory> _buildServiceHistory(
      List<Map<String,dynamic>> rows){

    final List<ChagebuServiceHistory> result=[];

    for(final row in rows){
      // 정비만
      if(row['div']!='정비'){
        continue;
      }

      result.add(
        ChagebuServiceHistory(
          carName: row['car_nm']?.toString() ?? '',
          date: _toDate(row['dttm']),
          div2: row['div2']?.toString() ?? '',
          km: _toDouble(row['km']),
          price: _toInt(row['price']),
          memo: row['remk']?.toString() ?? '',
          location: row['loc']?.toString() ?? '',
        ),
      );
    }

    result.sort(
            (a,b)=>
            b.date.compareTo(a.date));

    return result;

  }



  ////////////////////////////////////////////////////////////////
  /// 연비 차트
  ////////////////////////////////////////////////////////////////
  List<ChagebuEfficiencyPoint> _buildEfficiencyChart(
      List<Map<String, dynamic>> rows) {

    final List<ChagebuEfficiencyPoint> result = [];
    final grouped = _groupByCar(rows);

    for (final carRows in grouped.values) {

      double? prevKm;

      for (final row in carRows) {

        // 주유만 계산
        if (row['div'] != '주유') {
          continue;
        }

        final km = _toDouble(row['km']);
        final price = _toDouble(row['price']);
        final unitPrice = _toDouble(row['unit_price']);

        if (prevKm == null) {
          prevKm = km;
          continue;
        }

        final tripKm = km - prevKm;
        prevKm = km;
        double liter = 0;

        if (unitPrice > 0) {
          liter = price / unitPrice;
        }

        final efficiency =
        liter == 0
            ? 0.0
            : tripKm / liter;

        result.add(
          ChagebuEfficiencyPoint(
            date: _toDate(row['dttm']),
            efficiency: efficiency,
            carName: row['car_nm'].toString(),
            tripKm: tripKm,
          ),

        );

      }

    }

    result.sort(
          (a, b) => a.date.compareTo(b.date),
    );

    return result;

  }





  ////////////////////////////////////////////////////////////////
  /// 월별 주유비
  ////////////////////////////////////////////////////////////////
  List<ChagebuMonthlyCost> _buildMonthlyCost(
      List<Map<String, dynamic>> rows) {

    final Map<String, Map<String, dynamic>> map = {};

    for (final row in rows) {

      if (row['div'] != '주유') {
        continue;
      }

      final DateTime dt = _toDate(row['dttm']);

      final String month =
          "${dt.year}-${dt.month.toString().padLeft(2, '0')}";

      final int price = _toInt(row['price']);

      final double unitPrice =
      _toDouble(row['unit_price']);

      final double liter =
      unitPrice == 0
          ? 0
          : price / unitPrice;

      map.putIfAbsent(month, () => {

        'price': 0,

        'liter': 0.0,

        'count': 0,

      });

      map[month]!['price'] += price;

      map[month]!['liter'] += liter;

      map[month]!['count']++;

    }

    final List<ChagebuMonthlyCost> result = [];

    for (final e in map.entries) {

      result.add(

        ChagebuMonthlyCost(

          month: e.key,

          totalPrice: e.value['price'],

          totalLiter: e.value['liter'],

          count: e.value['count'],

        ),

      );

    }

    result.sort(
          (a, b) => a.month.compareTo(b.month),
    );

    return result;

  }




  int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  DateTime _toDate(dynamic value) {
    return DateTime.parse(value.toString());
  }




} // end of class