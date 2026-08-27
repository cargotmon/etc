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

  Future<bool> syncDownload(
      String serverEmail,
      String localEmail
  ) async {

    try {


      final response = await http.get(
        Uri.parse('$_url?userid=$serverEmail'),
      ).timeout(
        const Duration(seconds: 40),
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


          final map = _convertLocalData(item, localEmail);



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
      Map<String,dynamic> item,
      String localEmail) {


    return {

      // SQLite 필수
      'uuid':
      '${item['user_id']}_${item['car_nm']}_${item['dttm']}_${item['div']}',


      'user_id':
      item['user_id'],

      'user_email':
      localEmail,
      //item['user_id'],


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


  /***
   * 로컬에서 마리아 디비로 저장로직. 기존 세이브 로직 그대로 활용함.
   * **/
  static const String _saveUrl =
      'https://lsj.kr/nexa/save_chagebu.php';


  /// Local SQLite -> MariaDB 동기화
  Future<bool> syncUpload(
      String serverEmail,
      String localEmail
      ) async {

    try {

      final Database db =
      await DatabaseHelper.instance.database;


      // 미동기 데이터 조회
      final List<Map<String,dynamic>> rows =
      await db.query(
        'chagebu',
        where: 'user_email = ? AND sync_yn = ?',
        whereArgs: [
          localEmail,
          'N'
        ],
        orderBy: 'dttm ASC',
      );


      if(rows.isEmpty){

        print("✅ 업로드 할 데이터 없음");

        return true;
      }


      print("🚀 업로드 대상 : ${rows.length}건");



      int successCount = 0;



      for(final item in rows){


        // SQLite -> PHP 데이터 변환
        final Map<String,dynamic> sendData = {

          // PHP에서 explode('@') 처리
          "userid":
          item['user_email'],

          "car_nm":
          item['car_nm'],

          "dttm":
          item['dttm'],

          "km":
          item['km'] ?? 0,

          "price":
          item['price'] ?? 0,

          "unit_price":
          item['unit_price'] ?? 0,


          "loc":
          item['loc'] ?? '',

          "remk":
          item['remk'] ?? '',


          // PHP에서 주유/정비 변환
          "div2":
          item['div2'] ?? '',

        };



        final bool result =
        await _uploadOne(sendData);



        if(result){


          await db.update(
            'chagebu',
            {

              "sync_yn":"Y",

              "sync_dt":
              DateTime.now()
                  .toIso8601String(),

            },

            where:
            "uuid = ?",

            whereArgs:[
              item['uuid']
            ],

          );


          successCount++;

        }

        else {

          print(
              "❌ 업로드 실패 : ${item['uuid']}"
          );

        }


      }



      print(
          "✅ 업로드 완료 $successCount / ${rows.length}"
      );


      return successCount == rows.length;


    }
    catch(e){

      print(
          "❌ Sync Upload 오류 : $e"
      );

      return false;

    }

  }



  /// 단일 데이터 서버 저장
  Future<bool> _uploadOne(
      Map<String,dynamic> data
      ) async {


    try {

      print("====== Upload Request ======");
      print(jsonEncode(data));




      final response =
      await http.post(

        Uri.parse(_saveUrl),

        headers:{
          "Content-Type":"application/json"
        },

        body:
        jsonEncode(data),

      )
          .timeout(
          const Duration(seconds:40)
      );


      print("====== Upload Response ======");
      print(response.body);


      if(response.statusCode != 200){

        print(
            "HTTP 오류 : ${response.statusCode}"
        );

        return false;

      }



      final Map<String,dynamic> json =
      jsonDecode(
          utf8.decode(response.bodyBytes)
      );



      if(json['ErrorCode']==0){

        return true;

      }


      print(
          "PHP 저장 실패 : ${json['ErrorMsg']}"
      );


      return false;



    }
    catch(e){

      print(
          "업로드 통신 오류 : $e"
      );

      return false;

    }


  }


  static const String _deleteUrl =
      'https://lsj.kr/nexa/delete_chagebu.php';


  /// 삭제 버퍼 -> MariaDB 삭제
  Future<bool> syncDelete(String email) async {

    try {

      final Database db =
      await DatabaseHelper.instance.database;

      final List<Map<String, dynamic>> rows =
      await db.query(
        'chagebu_delete_queue',
        where: 'user_email = ? AND sync_yn = ?',
        whereArgs: [
          email,
          'N',
        ],
        orderBy: 'delete_dt ASC',
      );

      if (rows.isEmpty) {
        print("✅ 삭제 Sync 대상 없음");
        return true;
      }

      print("🗑 삭제 Sync ${rows.length}건");

      int successCount = 0;

      for (final item in rows) {

        final bool result =
        await _deleteOne(item);

        if (result) {

          await db.update(
            'chagebu_delete_queue',
            {
              'sync_yn': 'Y',
            },
            where: 'id = ?',
            whereArgs: [
              item['id'],
            ],
          );

          successCount++;

        } else {

          print("❌ 삭제 실패 : ${item['car_nm']} ${item['dttm']}");

        }

      }

      // 성공한 삭제 버퍼 정리
      await db.delete(
        'chagebu_delete_queue',
        where: "sync_yn='Y'",
      );

      print("✅ 삭제 Sync 완료 : $successCount / ${rows.length}");

      return successCount == rows.length;

    } catch (e) {

      print("❌ syncDelete 오류 : $e");

      return false;

    }

  }



  Future<bool> _deleteOne(
      Map<String, dynamic> item) async {

    try {

      final response = await http.post(
        Uri.parse(_deleteUrl),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({

          "userid": item['user_email'],

          "car_nm": item['car_nm'],

          "dttm": item['dttm'],

        }),
      ).timeout(
        const Duration(seconds: 20),
      );

      if (response.statusCode != 200) {

        print("HTTP 삭제 오류 : ${response.statusCode}");

        return false;

      }

      final Map<String, dynamic> json =
      jsonDecode(
        utf8.decode(response.bodyBytes),
      );

      if (json['ErrorCode'] == 0) {

        return true;

      }

      print("PHP 삭제 실패 : ${json['ErrorMsg']}");

      return false;

    } catch (e) {

      print("삭제 통신 오류 : $e");

      return false;

    }

  }

}