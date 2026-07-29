package kr.lsj.etc.etc

import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.util.Log

object DatabaseHelper {

    private const val DB_NAME = "etc.db"

    private fun open(context: Context): SQLiteDatabase {

        val db = context.openOrCreateDatabase(
            DB_NAME,
            Context.MODE_PRIVATE,
            null
        )

        Log.d("ETC", "DB Open = ${db.path}")

        return db
    }

    fun getTodayTimeTables_backup(
        context: Context
    ): List<TimeTable> {

        val list = mutableListOf<TimeTable>()

        val db = open(context)

        // TODO

        db.close()

        return list
    }


    fun getTodayTimeTables(
        context: Context
    ): List<TimeTable> {

        val list = mutableListOf<TimeTable>()

        val db = open(context)

        // Flutter DB migration 전이면 테이블 없음
        if (!hasTable(db, "time_table")) {

            Log.d(
                "ETC",
                "time_table 없음 - 알람 조회 Skip"
            )

            db.close()

            return emptyList()
        }

        //
        val cursor = db.rawQuery(
            """
        SELECT *
        FROM time_table
        WHERE alarm_yn = 1
        ORDER BY time
        """.trimIndent(),
            null
        )

        while (cursor.moveToNext()) {

            list.add(

                TimeTable(

                    sn = cursor.getInt(
                        cursor.getColumnIndexOrThrow("sn")
                    ),

                    uuid = cursor.getString(
                        cursor.getColumnIndexOrThrow("uuid")
                    ),

                    userid = cursor.getString(
                        cursor.getColumnIndexOrThrow("userid")
                    ),

                    time = cursor.getString(
                        cursor.getColumnIndexOrThrow("time")
                    ),

                    title = cursor.getString(
                        cursor.getColumnIndexOrThrow("title")
                    ),

                    memo = cursor.getString(
                        cursor.getColumnIndexOrThrow("memo")
                    ),

                    mon = cursor.getInt(
                        cursor.getColumnIndexOrThrow("mon")
                    ),

                    tue = cursor.getInt(
                        cursor.getColumnIndexOrThrow("tue")
                    ),

                    wed = cursor.getInt(
                        cursor.getColumnIndexOrThrow("wed")
                    ),

                    thu = cursor.getInt(
                        cursor.getColumnIndexOrThrow("thu")
                    ),

                    fri = cursor.getInt(
                        cursor.getColumnIndexOrThrow("fri")
                    ),

                    sat = cursor.getInt(
                        cursor.getColumnIndexOrThrow("sat")
                    ),

                    sun = cursor.getInt(
                        cursor.getColumnIndexOrThrow("sun")
                    ),

                    alarmYn = cursor.getInt(
                        cursor.getColumnIndexOrThrow("alarm_yn")
                    )

                )

            )

        }

        cursor.close()
        db.close()

        Log.d("ETC", "조회 건수 = ${list.size}")

        return list

    }


    fun hasTable(
        db: SQLiteDatabase,
        tableName: String
    ): Boolean {

        val cursor = db.rawQuery(
            """
        SELECT name 
        FROM sqlite_master 
        WHERE type='table'
        AND name=?
        """.trimIndent(),
            arrayOf(tableName)
        )

        val exists = cursor.moveToFirst()

        cursor.close()

        return exists
    }


}