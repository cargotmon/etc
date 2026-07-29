import 'package:etc/server/control/database_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class AlarmService {
  AlarmService._();

  static const MethodChannel _channel =
  MethodChannel('kr.lsj.etc/alarm');

  static Future<void> ping() async {
    try {
      final result = await _channel.invokeMethod<String>('ping');
      debugPrint("✅ Android 응답 = $result");
    } catch (e, s) {
      debugPrint("❌ MethodChannel 오류 : $e");
      debugPrint("$s");
    }
  }

  // 매일 새벽 4시 Daily Batch 예약
  static Future<void> scheduleDailyBatch() async {
    try {
      await _channel.invokeMethod(
        'scheduleDailyBatch',
      );

      debugPrint('✅ Daily Batch 예약 완료');

    } catch (e) {

      debugPrint('❌ Daily Batch 예약 실패 : $e');

    }
  }

  //
  static Future<void> schedule({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    await _channel.invokeMethod(
      'schedule',
      {
        'id': id,
        'hour': hour,
        'minute': minute,
        'title': title,
        'body': body,
      },
    );
  }

  // 알람 등록
  static Future<void> registerTimeTables() async {


    print("🔥🔥🔥 registerTimeTables 시작");

    final list = await DatabaseHelper.instance.getAlarmTimeTables();

    print("🔥🔥 데이터 개수 = ${list.length}");


    for(var row in list){

      debugPrint("""
title=${row['title']}
mon=${row['mon']}
tue=${row['tue']}
wed=${row['wed']}
thu=${row['thu']}
fri=${row['fri']}
sat=${row['sat']}
sun=${row['sun']}
weekday=${DateTime.now().weekday}
""");

      final weekday = DateTime.now().weekday;

      bool todayEnable = false;

      switch(weekday){

        case 1:
          todayEnable = row['mon'] == 1;
          break;

        case 2:
          todayEnable = row['tue'] == 1;
          break;

        case 3:
          todayEnable = row['wed'] == 1;
          break;

        case 4:
          todayEnable = row['thu'] == 1;
          break;

        case 5:
          todayEnable = row['fri'] == 1;
          break;

        case 6:
          todayEnable = row['sat'] == 1;
          break;

        case 7:
          todayEnable = row['sun'] == 1;
          break;

      }


      debugPrint(
          '''
title=${row['title']}
weekday=$weekday
todayEnable=$todayEnable
'''
      );


      if(!todayEnable){
        continue;
      }


      await schedule(
        id: row['sn'],
        hour: int.parse(row['time'].split(':')[0]),
        minute: int.parse(row['time'].split(':')[1]),
        title: row['title'],
        body: row['memo'] ?? '',
      );

    }

  }

  // 알림 캔슬
  static Future<void> cancel(int id) async {

    try {

      await _channel.invokeMethod(
        'cancel',
        {
          'id': id,
        },
      );

      debugPrint('✅ 알람 취소 완료 id=$id');

    } catch(e){

      debugPrint('❌ 알람 취소 실패: $e');

    }

  }


}