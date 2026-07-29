import 'package:flutter/material.dart';


class TimeTableScreen extends StatefulWidget {
  const TimeTableScreen({super.key});

  @override
  State<TimeTableScreen> createState() => _TimeTableScreenState();
}


class _TimeTableScreenState extends State<TimeTableScreen> {


  // 임시 데이터 (나중에 SQLite 연결)
  final List<Map<String, dynamic>> timetable = [

    {
      "day": "월",
      "time": "09:00",
      "title": "영어 공부",
      "memo": "회화 30분"
    },

    {
      "day": "월",
      "time": "12:30",
      "title": "점심시간",
      "memo": "약 먹기"
    },

    {
      "day": "화",
      "time": "18:00",
      "title": "운동",
      "memo": "걷기"
    },

  ];


  final List<String> days = [
    "월",
    "화",
    "수",
    "목",
    "금",
    "토",
    "일"
  ];


  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("나의 타임테이블"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),


      body: ListView.builder(

        padding: const EdgeInsets.all(12),

        itemCount: days.length,

        itemBuilder: (context, index) {

          final day = days[index];


          final items = timetable
              .where((e) => e["day"] == day)
              .toList();


          return Card(

            elevation: 2,

            margin:
            const EdgeInsets.only(bottom: 12),


            child: ExpansionTile(

              leading: CircleAvatar(

                backgroundColor:
                Colors.indigo,

                child: Text(
                  day,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),


              title: Text(
                "$day요일",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),


              children: items.isEmpty

                  ? [

                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    "등록된 일정 없음",
                    style:
                    TextStyle(color: Colors.grey),
                  ),
                )

              ]

                  : items.map((item) {


                return ListTile(

                  leading: Column(

                    mainAxisAlignment:
                    MainAxisAlignment.center,

                    children: [

                      Text(
                        item["time"],
                        style:
                        const TextStyle(
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                    ],
                  ),


                  title: Text(
                    item["title"],
                    style:
                    const TextStyle(
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),


                  subtitle:
                  Text(
                    item["memo"] ?? "",
                  ),


                  trailing:
                  IconButton(

                    icon:
                    const Icon(
                      Icons.notifications_active,
                      color: Colors.indigo,
                    ),

                    onPressed: () {

                      // 나중에 여기서
                      // AlarmService.schedule()
                      // 연결

                    },
                  ),

                );


              }).toList(),

            ),

          );

        },

      ),


      floatingActionButton:
      FloatingActionButton(

        backgroundColor:
        Colors.indigo,

        child:
        const Icon(
          Icons.add,
          color: Colors.white,
        ),


        onPressed: () {

          // TODO:
          // TimeTableAddScreen 이동

        },

      ),

    );

  }

}