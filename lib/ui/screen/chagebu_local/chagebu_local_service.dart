import 'package:sqflite/sqflite.dart';
import 'package:etc/server/control/database_helper.dart';

class ChagebuLocalService {

  /// 차량별 연비 데이터 조회
  /// 기존 get_car_efficiency.php 결과와 호환
  Future<List<Map<String, dynamic>>> fetchCarEfficiency(
      String email) async {

    try {

      final Database db = await DatabaseHelper.instance.database;

      // 추후 추가 할 녀석들.
      //Map<String, double> tireMap;
      //Map<String, double> brakeMap;
      //Map<String, double> chainMap;

      // 오일교환 조회.
      final oilRows = await db.rawQuery('''
      SELECT
          car_nm,
          MAX(km) AS last_oil_km
      FROM chagebu
      WHERE user_email=?
        AND div2='엔진오일'
      GROUP BY car_nm
      ''', [email]);

      final Map<String, double> oilMap = {};

      for (final row in oilRows) {
        oilMap[row['car_nm'].toString()] =
            (row['last_oil_km'] as num).toDouble();
      }


      final List<Map<String, dynamic>> rows =
      await db.query(
        'chagebu',
        where: 'user_email = ?',
        whereArgs: [email],
        //orderBy: 'car_nm ASC, dttm ASC',    // DESC
        orderBy: 'car_nm ASC, km ASC, dttm ASC',
      );

      Map<String,double> previousKm = {};

      List<Map<String,dynamic>> result = [];


      for(final row in rows) {

        final String car =
            row['car_nm']?.toString() ?? 'Unknown';


        final double currentKm =
            double.tryParse(
                row['km'].toString()
            ) ?? 0;


        double tripKm = 0;


        // 이전 주유 대비 거리 계산
        if(previousKm.containsKey(car)) {

          tripKm =
              previousKm[car]! - currentKm;

          // 정렬 방향 때문에 음수가 나오면 보정
          if(tripKm < 0) {
            tripKm = currentKm - previousKm[car]!;
          }
        }


        previousKm[car] = currentKm;



        final double price =
            double.tryParse(
                row['price'].toString()
            ) ?? 0;


        final double unitPrice =
            double.tryParse(
                row['unit_price'].toString()
            ) ?? 0;



        double liters = 0;

        if(unitPrice > 0) {
          liters = price / unitPrice;
        }



        double efficiency = 0;

        if(liters > 0 && tripKm > 0) {
          efficiency = tripKm / liters;
        }



        result.add({

          // 기본 데이터
          'id': row['id'],
          'uuid': row['uuid'],

          'car_nm': car,
          'dttm': row['dttm'],

          'div2': row['div2'],

          'price': price,
          'unit_price': unitPrice,

          'total_km': currentKm,


          // 계산 데이터
          'trip_km': tripKm,
          'liters': liters,
          'fuel_efficiency': efficiency,


          // 정비용
          //'last_oil_km': 0,
          'last_oil_km': oilMap[car] ?? 0,

          'loc': row['loc'],
          'remk': row['remk'],

        });

      }


      // 데이터가 없을 때 기본 차량 제공
      if (result.isEmpty) {

        final defaultCars = [
          'MINI',
          'CT125',
          'Lesley',
        ];

        for (final car in defaultCars) {
          result.add({
            'id': null,
            'uuid': null,

            'car_nm': car,
            'dttm': '',

            'div2': '',

            'price': 0,
            'unit_price': 0,

            'total_km': 0,

            'trip_km': 0,
            'liters': 0,
            'fuel_efficiency': 0,

            'last_oil_km': 0,

            'loc': '',
            'remk': '',

            // 신규 데이터 여부 표시
            'empty': true,
          });
        }
      }

      // 데이터 뒤집기. 계산후에..
      result = result.reversed.toList();




      return result;


    } catch(e) {

      print("❌ Local 차계부 조회 오류 : $e");

      return [];

    }

  }





  /// 저장 (추가 / 수정)
  Future<bool> saveChagebu(
      Map<String,dynamic> data) async {


    try {

      final Database db = await DatabaseHelper.instance.database;

      // div2에 따라 div 자동 결정
      final String div2 = data['div2']?.toString() ?? '일반유';

      const maintenanceTypes = {
        '엔진오일',
        '미션오일',
        '브레이크오일',
        '냉각수',
        '타이어',
        '에어필터',
        '오일필터',
        '플러그',
        '배터리',
        '기타정비',
      };

      // final String div = switch (div2) {
      //   '엔진오일' ||
      //   '미션오일' ||
      //   '브레이크오일' ||
      //   '냉각수' ||
      //   '타이어' ||
      //   '기타정비'
      //   => '정비',
      //   _ => '주유',
      // };
      final String div = maintenanceTypes.contains(div2) ? '정비' : '주유';


      await db.insert(
        'chagebu',
        {

          'uuid':
          data['uuid']
              ??
              DateTime.now()
                  .millisecondsSinceEpoch
                  .toString(),


          'user_id':
          data['user_id'],


          'user_email':
          data['userid'],


          'car_nm':
          data['car_nm'],


          'dt':
          data['dttm']
              ?.toString()
              .substring(0,10),


          'dttm':
          data['dttm'],


          'div': div,
          //data['div'] ?? '주유',


          'div2': div2,
          //data['div2'],


          'unit_price':
          data['unit_price'] ?? 0,


          'price':
          data['price'] ?? 0,


          'km':
          data['km'] ?? 0,


          'loc':
          data['loc'],


          'remk':
          data['remk'],


          'sync_yn':
          'N',


          'create_dt':
          DateTime.now()
              .toString(),


          'update_dt':
          DateTime.now()
              .toString(),

        },

        conflictAlgorithm:
        ConflictAlgorithm.replace,

      );


      return true;


    } catch(e) {

      print("❌ Local 저장 오류 : $e");

      return false;

    }

  }


  /// 삭제
  Future<bool> deleteChagebu(
      Map<String,dynamic> data) async {


    try {

      final Database db = await DatabaseHelper.instance.database;

      return await db.transaction((txn) async {


        // 1. 삭제 Sync 용 버퍼 저장
        await txn.insert(
          'chagebu_delete_queue',
          {

            'uuid':
            data['uuid'],

            'user_email':
            data['userid'],

            'car_nm':
            data['car_nm'],

            'dttm':
            data['dttm'],

            'div':
            data['div'] ?? '주유',

            'delete_dt':
            DateTime.now()
                .toIso8601String(),

            'sync_yn':
            'N',

          },

        );
        // 2. 실제 로컬 데이터 삭제
        final count =
        await txn.delete(
          'chagebu',

          where:
          '''
        user_email = ?
        AND car_nm = ?
        AND dttm = ?
        ''',

          whereArgs: [

            data['userid'],

            data['car_nm'],

            data['dttm'],

          ],

        );
        return count > 0;

      });

    } catch(e) {
      print( "❌ Local 삭제 오류 : $e");
      return false;

    }

  //     final count =
  //     await db.delete(
  //       'chagebu',
  //
  //       where:
  //       '''
  //       user_email = ?
  //       AND car_nm = ?
  //       AND dttm = ?
  //       ''',
  //
  //       whereArgs: [
  //
  //         data['userid'],
  //
  //         data['car_nm'],
  //
  //         data['dttm'],
  //
  //       ],
  //
  //     );
  //
  //
  //     return count > 0;
  //
  //
  //   } catch(e) {
  //
  //     print("❌ Local 삭제 오류 : $e");
  //
  //     return false;
  //
  //   }
  //


  }

}