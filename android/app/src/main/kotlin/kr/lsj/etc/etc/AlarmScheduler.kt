package kr.lsj.etc.etc

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log
import java.util.Calendar

object AlarmScheduler {

    fun schedule(
        context: Context,
        table: TimeTable
    ) {

        val alarmManager =
            context.getSystemService(Context.ALARM_SERVICE)
                    as AlarmManager

        val intent = Intent(
            context,
            AlarmReceiver::class.java
        ).apply {

            putExtra("id", table.sn)
            putExtra("title", table.title)
            putExtra("body", table.memo ?: "")

        }

        val pendingIntent =
            PendingIntent.getBroadcast(

                context,

                table.sn,

                intent,

                PendingIntent.FLAG_UPDATE_CURRENT or
                        PendingIntent.FLAG_IMMUTABLE

            )

        val hm = table.time.split(":")

        val hour = hm[0].toInt()
        val minute = hm[1].toInt()

        val calendar = Calendar.getInstance().apply {

            set(Calendar.HOUR_OF_DAY, hour)
            set(Calendar.MINUTE, minute)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)

            if (before(Calendar.getInstance())) {
                add(Calendar.DAY_OF_YEAR, 1)
            }

        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {

            if (alarmManager.canScheduleExactAlarms()) {

                alarmManager.setExactAndAllowWhileIdle(

                    AlarmManager.RTC_WAKEUP,

                    calendar.timeInMillis,

                    pendingIntent

                )

            } else {

                Log.e("ETC", "정확 알람 권한 없음")

                return

            }

        } else {

            alarmManager.setExactAndAllowWhileIdle(

                AlarmManager.RTC_WAKEUP,

                calendar.timeInMillis,

                pendingIntent

            )

        }

        Log.d(
            "ETC",
            "AlarmScheduler 등록 ${table.title} ${calendar.time}"
        )

    }

    fun cancel(
        context: Context,
        id: Int
    ) {

        val alarmManager =
            context.getSystemService(Context.ALARM_SERVICE)
                    as AlarmManager

        val intent =
            Intent(
                context,
                AlarmReceiver::class.java
            )

        val pendingIntent =
            PendingIntent.getBroadcast(

                context,

                id,

                intent,

                PendingIntent.FLAG_UPDATE_CURRENT or
                        PendingIntent.FLAG_IMMUTABLE

            )

        alarmManager.cancel(pendingIntent)

    }

}