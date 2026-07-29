package kr.lsj.etc.etc

data class TimeTable(

    val sn: Int,

    val uuid: String,

    val userid: String,

    val time: String,

    val title: String,

    val memo: String?,

    val mon: Int,
    val tue: Int,
    val wed: Int,
    val thu: Int,
    val fri: Int,
    val sat: Int,
    val sun: Int,

    val alarmYn: Int

)