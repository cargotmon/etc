package kr.lsj.etc.etc

import android.util.Log
//import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Intent
import android.os.Build
import java.util.Calendar

import android.content.Context

class MainActivity : FlutterActivity() {

    private lateinit var alarmManager: AlarmManager

    companion object {
        private const val CHANNEL = "kr.lsj.etc/alarm"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        alarmManager =
            getSystemService(
                Context.ALARM_SERVICE
            ) as AlarmManager

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->

            Log.d("ETC", "Method = ${call.method}")

            when (call.method) {

                "ping" -> {
                    Log.d("ETC", "PING SUCCESS")
                    result.success("Android OK")
                }

                // AlarmScheduler.schedule(...)
                "scheduleDailyBatch" -> {

                    Log.i("ETC", "★★★★★ scheduleDailyBatch 호출됨 ★★★★★")

                    scheduleDailyBatch()

                    result.success(true)

                }

                "schedule" -> {

                    val table = TimeTable(

                        sn = call.argument<Int>("id") ?: 0,

                        uuid = "",

                        userid = "",

                        time = String.format(
                            "%02d:%02d",
                            call.argument<Int>("hour") ?: 0,
                            call.argument<Int>("minute") ?: 0
                        ),

                        title = call.argument<String>("title") ?: "",

                        memo = call.argument<String>("body") ?: "",

                        mon = 1,
                        tue = 1,
                        wed = 1,
                        thu = 1,
                        fri = 1,
                        sat = 1,
                        sun = 1,

                        alarmYn = 1

                    )

                    AlarmScheduler.schedule(this, table)

                    result.success(true)

                }

                "cancel" -> {

                    val id = call.argument<Int>("id") ?: 0

                    AlarmScheduler.cancel(this, id)

                    result.success(true)

                }

                "schedule_back" -> {

                    val id = call.argument<Int>("id") ?: 0
                    val hour = call.argument<Int>("hour") ?: 0
                    val minute = call.argument<Int>("minute") ?: 0
                    val title = call.argument<String>("title") ?: ""
                    val body = call.argument<String>("body") ?: ""

                    Log.d(
                        "ETC",
                        "예약 id=$id $hour:$minute $title"
                    )

                    val alarmManager =
                        getSystemService(ALARM_SERVICE) as AlarmManager


                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                        Log.d(
                            "ETC",
                            "exact alarm 가능 = ${alarmManager.canScheduleExactAlarms()}"
                        )
                    }


                    val intent = Intent(
                        this,
                        AlarmReceiver::class.java
                    ).apply {

                        putExtra("id", id)
                        putExtra("title", title)
                        putExtra("body", body)
                    }


                    val pendingIntent = PendingIntent.getBroadcast(
                        this,
                        id,
                        intent,
                        PendingIntent.FLAG_UPDATE_CURRENT or
                                PendingIntent.FLAG_IMMUTABLE
                    )


                    val calendar = Calendar.getInstance().apply {

                        set(Calendar.HOUR_OF_DAY, hour)
                        set(Calendar.MINUTE, minute)
                        set(Calendar.SECOND, 0)
                        set(Calendar.MILLISECOND, 0)


                        // 이미 지난 시간이면 내일
                        if (before(Calendar.getInstance())) {
                            add(Calendar.DAY_OF_YEAR, 1)
                        }
                    }


                    // 코클린. 스케쥴러.
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {

                        if (alarmManager.canScheduleExactAlarms()) {

                            alarmManager.setExactAndAllowWhileIdle(
                                AlarmManager.RTC_WAKEUP,
                                calendar.timeInMillis,
                                pendingIntent
                            )

                            Log.d("ETC", "정확 알람 등록 성공")

                        } else {

                            Log.e("ETC", "정확 알람 권한 없음")

                            result.error(
                                "NO_EXACT_ALARM_PERMISSION",
                                "정확 알람 권한이 없습니다.",
                                null
                            )

                            return@setMethodCallHandler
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
                        "알람 등록 완료 ${calendar.time}"
                    )

                    result.success(true)
                }

                "cancel_bakcup" -> {

                    val id = call.argument<Int>("id")

                    if(id != null){

                        val intent = Intent(
                            this,
                            AlarmReceiver::class.java
                        )


                        val pendingIntent =
                            PendingIntent.getBroadcast(
                                this,
                                id,
                                intent,
                                PendingIntent.FLAG_UPDATE_CURRENT or
                                        PendingIntent.FLAG_IMMUTABLE
                            )


                        alarmManager.cancel(
                            pendingIntent
                        )


                        Log.d(
                            "ETC",
                            "알람 취소 완료 id=$id"
                        )


                        result.success(true)

                    } else {

                        result.error(
                            "ERROR",
                            "id 없음",
                            null
                        )

                    }

                }

                "cancel_backup" -> {

                    val id = call.argument<Int>("id")!!

                    val alarmManager =
                        getSystemService(
                            Context.ALARM_SERVICE
                        ) as AlarmManager


                    val intent = Intent(
                        this,
                        AlarmReceiver::class.java
                    )


                    val pendingIntent =
                        PendingIntent.getBroadcast(
                            this,
                            id,
                            intent,
                            PendingIntent.FLAG_UPDATE_CURRENT or
                                    PendingIntent.FLAG_IMMUTABLE
                        )


                    alarmManager.cancel(
                        pendingIntent
                    )


                    Log.d(
                        "ETC",
                        "알람 취소 완료 id=$id"
                    )


                    result.success(true)

                }

                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun scheduleDailyBatch() {

        Log.i("ETC", "★★★★★ scheduleDailyBatch 시작 ★★★★★")

        Log.d("ETC", "Daily Batch 예약 시작")

        val alarmManager =
            getSystemService(ALARM_SERVICE) as AlarmManager

        val intent = Intent(
            this,
            DailyBatchReceiver::class.java
        )

        val pendingIntent = PendingIntent.getBroadcast(
            this,
            999999,      // DailyBatch 고정 ID
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or
                    PendingIntent.FLAG_IMMUTABLE
        )

        val calendar = Calendar.getInstance().apply {

            val calendar = Calendar.getInstance().apply {

                val now = Calendar.getInstance()

                set(Calendar.YEAR, now.get(Calendar.YEAR))
                set(Calendar.MONTH, now.get(Calendar.MONTH))
                set(Calendar.DAY_OF_MONTH, now.get(Calendar.DAY_OF_MONTH))
                set(Calendar.HOUR_OF_DAY, now.get(Calendar.HOUR_OF_DAY))
                set(Calendar.MINUTE, now.get(Calendar.MINUTE) + 1)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }

            /*
            timeInMillis = System.currentTimeMillis()

            set(Calendar.HOUR_OF_DAY, 4)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)

            // 이미 4시가 지났으면 내일 4시
            if (before(Calendar.getInstance())) {
                add(Calendar.DATE, 1)
            }

            // 바로 테스트
            val now = Calendar.getInstance()

            */

        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {

            if (!alarmManager.canScheduleExactAlarms()) {
                Log.d("ETC", "Exact Alarm 권한 없음")
                return
            }
        }

        Log.d("ETC", calendar.time.toString())
        Log.d("ETC", "Daily Batch 실행 시간 = ${calendar.time}")

        alarmManager.setExactAndAllowWhileIdle(
            AlarmManager.RTC_WAKEUP,
            calendar.timeInMillis,
            pendingIntent
        )

        Log.d(
            "ETC",
            "다음 DailyBatch = ${calendar.time}"
        )
    }

}