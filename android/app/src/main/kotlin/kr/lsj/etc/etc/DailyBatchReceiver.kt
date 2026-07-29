package kr.lsj.etc.etc

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

import android.appwidget.AppWidgetManager
import android.content.ComponentName

import kr.lsj.etc.etc.DatabaseHelper

class DailyBatchReceiver : BroadcastReceiver() {

    override fun onReceive(
        context: Context,
        intent: Intent
    ) {
        Log.d("ETC", "🔥 DailyBatchReceiver 실행")

        //val timeTables = DatabaseHelper().getTodayTimeTables(context)

        val timeTables = DatabaseHelper.getTodayTimeTables(context)

        Log.d(
            "ETC",
            "조회된 타임테이블 = ${timeTables.size}"
        )

        // 테이블 파일 없으면, 수행 하지 않음.
//        if (!DatabaseHelper.hasTable(db, "time_table")) {
//            Log.d("ETC", "time_table 없음 - 알람 처리 Skip")
//            return
//        }

        // TODO
        // 1. 위젯 업데이트


        // 2. Flutter에게 DailyBatch 실행 요청
        // 3. 내일 새벽4시 다시 예약
        val list = DatabaseHelper.getTodayTimeTables(context)

        for(table in list){

            Log.d(
                "ETC",
                "등록 -> id=${table.sn}, ${table.time}, ${table.title}"
            )


            AlarmScheduler.schedule(context, table)

//            Log.d(
//                "ETC",
//                """
//==============================
//알람 등록
//sn=${table.sn}
//title=${table.title}
//time=${table.time}
//mon=${table.mon}
//tue=${table.tue}
//wed=${table.wed}
//thu=${table.thu}
//fri=${table.fri}
//sat=${table.sat}
//sun=${table.sun}
//==============================
//""".trimIndent()
//            )

        }

        Log.d("ETC", "🔥 DailyBatchReceiver 호출 완료")


        // 위젯 업데이트.
        val appWidgetManager =
            AppWidgetManager.getInstance(context)

        val componentName =
            ComponentName(
                context,
                HomeWidgetProvider::class.java
            )

        val ids =
            appWidgetManager.getAppWidgetIds(componentName)

        val intent =
            Intent(
                context,
                HomeWidgetProvider::class.java
            ).apply {

                action = AppWidgetManager.ACTION_APPWIDGET_UPDATE

                putExtra(
                    AppWidgetManager.EXTRA_APPWIDGET_IDS,
                    ids
                )

            }

        context.sendBroadcast(intent)


        Log.d("ETC", "위젯 업데이트!!!")

    }

}