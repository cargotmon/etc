import 'package:sqflite/sqflite.dart';
import 'package:etc/server/control/database_helper.dart';
import 'package:etc/core/gv.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

/***
 * 마리아 디비 나스 디비랑 동기화를 위함.
 * 마리아디비 => 조회. 로컬디비에 업데이트.
 * 키값은
 * */
class ChagebuSyncService {

  static const String _url = 'https://lsj.kr/nexa/get_chagebu_sync.php';

  Future<bool> syncDownload(String email) async {

    try {


      final response = await http.get(
        Uri.parse('$_url?userid=$email'),
      ).timeout(
        const Duration(seconds: 10),
      );


      if(response.statusCode != 200) {

        print("❌ Sync HTTP 오류 : ${response.statusCode}");
        return false;

      }



      final Map<String,dynamic> json =
      jsonDecode(
          utf8.decode(response.bodyBytes)
      );



      if(json['ErrorCode'] != 0) {

        print(
            "❌ Sync PHP 오류 : ${json['ErrorMsg']}"
        );

        return false;
      }



      final List<dynamic> rows =
          json['data'] ?? [];



      if(rows.isEmpty) {

        print("동기화 할 데이터 없음");

        return true;
      }



      final Database db =
      await DatabaseHelper.instance.database;



      await db.transaction((txn) async {


        for(final item in rows) {


          final map =
          _convertLocalData(item);



          // 기존 데이터 확인
          final exists = await txn.query(
            'chagebu',
            where:
            'user_email=? AND car_nm=? AND dttm=? AND div=?',
            whereArgs: [
              map['user_email'],
              map['car_nm'],
              map['dttm'],
              map['div'],
            ],
          );



          if(exists.isEmpty) {

            await txn.insert(
              'chagebu',
              map,
              conflictAlgorithm:
              ConflictAlgorithm.ignore,
            );

          }
          else {

            await txn.update(
              'chagebu',
              map,
              where:
              'user_email=? AND car_nm=? AND dttm=? AND div=?',
              whereArgs: [
                map['user_email'],
                map['car_nm'],
                map['dttm'],
                map['div'],
              ],
            );

          }

        }

      });



      print(
          "✅ 차계부 Sync 완료 : ${rows.length}건"
      );


      return true;



    } catch(e) {

      print(
          "❌ 차계부 Sync 오류 : $e"
      );

      return false;

    }

  }



  Map<String,dynamic> _convertLocalData(
      Map<String,dynamic> item) {


    return {

      // SQLite 필수
      'uuid':
      '${item['user_id']}_${item['car_nm']}_${item['dttm']}_${item['div']}',


      'user_id':
      item['user_id'],

      'user_email':
      item['user_id'],


      'car_nm':
      item['car_nm'],


      'dt':
      item['dt'],


      'dttm':
      item['dttm'],


      'div':
      item['div'],

      'div2':
      item['div2'],


      'unit_price':
      item['unit_price'] ?? 0,

      'price':
      item['price'] ?? 0,


      'km':
      item['km'] ?? 0,


      'loc':
      item['loc'],


      'remk':
      item['remk'],


      // 서버에서 온 데이터는 이미 동기화 상태
      'sync_yn':
      'Y',

      'sync_dt':
      DateTime.now()
          .toIso8601String(),


      'update_dt':
      item['update_dt'],

      'create_dt':
      item['create_dt'],

    };

  }


}