import 'package:etc/service/alarm_service.dart';
import 'package:etc/ui/screen/timetable/timetable_edit_screen.dart';
import 'package:etc/ui/screen/timetable/timetable_log_screen.dart';
import 'package:flutter/material.dart';
import 'package:etc/server/control/database_helper.dart';
import 'timetable_add_screen.dart';

class TimeTableScreen extends StatefulWidget {

  const TimeTableScreen({
    super.key,
  });

  @override
  State<TimeTableScreen> createState() =>
      _TimeTableScreenState();

}

class _TimeTableScreenState extends State<TimeTableScreen> {
  List<Map<String,dynamic>> timetable = [];

  @override
  void initState(){
    super.initState();
    _loadTimeTable();
  }

  Future<void> _loadTimeTable() async {

    final data = await DatabaseHelper.instance.getTimeTables();

    if(!mounted) return;

    setState(() {

      timetable = data;

    });


  }


  @override
  Widget build(BuildContext context) {


    return Scaffold(


      appBar: AppBar(


        title: const Text(
          '하루일과',
        ),


        backgroundColor:
        Colors.indigo,


        foregroundColor:
        Colors.white,



        actions: [



          // 수동 알람 전체 등록
          IconButton(

            icon:
            const Icon(
              Icons.alarm_add,
            ),


            tooltip:
            '알람 등록',

            onPressed:
                () async {

              await AlarmService.registerTimeTables();

              if(!mounted) return;

              ScaffoldMessenger.of(context)
                  .showSnackBar(

                const SnackBar(

                  content:
                  Text(
                    '타임테이블 알람 등록 완료',
                  ),

                ),

              );

            },


          ),


          IconButton(

            icon: const Icon(
              Icons.history,
            ),

            tooltip:
            '수행 기록',

            onPressed:
                () async {

              await Navigator.push(

                context,

                MaterialPageRoute(

                  builder: (context) =>
                  const TimeTableLogScreen(),

                ),

              );

            },

          ),

          // 새로고침
          IconButton(

            icon:
            const Icon(
              Icons.refresh,
            ),


            onPressed:
            _loadTimeTable,


          ),


        ],


      ),




      body:


      timetable.isEmpty


          ?

      const Center(

        child:

        Text(

          '등록된 일정이 없습니다.',


          style:

          TextStyle(

            color:
            Colors.grey,


            fontSize:
            16,

          ),

        ),

      )



          :


      ListView.builder(


        padding:
        const EdgeInsets.all(10),


        itemCount:
        timetable.length,



        itemBuilder:
            (context,index){


          final row =
          timetable[index];



          return Dismissible(


            key:
            Key(
              row['uuid'],
            ),



            // 양쪽 스와이프 허용
            direction:
            DismissDirection.horizontal,



            // 왼쪽으로 밀기
            // 오른쪽 → 왼쪽
            // 완료 처리 표시
            secondaryBackground:


            Container(

              alignment:
              Alignment.centerLeft,


              padding:
              const EdgeInsets.only(
                left:20,
              ),


              color:
              Colors.green,


              child:

              const Icon(

                Icons.check,

                color:
                Colors.white,

              ),


            ),




            // 오른쪽으로 밀기
            // 왼쪽 → 오른쪽
            // 삭제 표시
            background:
            Container(

              alignment:
              Alignment.centerRight,


              padding:
              const EdgeInsets.only(
                right:20,
              ),


              color:
              Colors.red,


              child:

              const Icon(

                Icons.delete,

                color:
                Colors.white,

              ),


            ),




            confirmDismiss:
                (direction) async {

              // ==================================
              // 왼쪽 → 오른쪽
              // 삭제 처리
              // ==================================
              if(direction == DismissDirection.startToEnd)
              {
                return await _deleteConfirm(row);
              }

              // ==================================
              // 오른쪽 → 왼쪽
              // 오늘 수행 완료 처리
              // ==================================
              if(direction == DismissDirection.endToStart)
              {
                await _completeTimeTable(row);

                // false 반환
                // => 삭제 안 됨
                return false;
              }

              return false;

            },



            child:


            Card(

              elevation:
              3,


              margin:
              const EdgeInsets.symmetric(
                vertical:6,
              ),



              child:

              ListTile(


                onTap:
                    () async {


                  final result =
                  await Navigator.push(


                    context,


                    MaterialPageRoute(


                      builder:
                          (context)=>

                          TimeTableEditScreen(

                            timetable:
                            row,

                          ),


                    ),


                  );



                  if(result==true){

                    _loadTimeTable();

                  }


                },



                leading:


                CircleAvatar(


                  backgroundColor:
                  Colors.indigo,


                  child:

                  Icon(

                    _getIcon(
                      row['title'],
                    ),


                    color:
                    Colors.white,


                  ),


                ),




                title:


                Row(

                  children:[


                    Expanded(

                      child:

                      Text(

                        row['title'],


                        style:

                        const TextStyle(

                          fontWeight:
                          FontWeight.bold,


                          fontSize:
                          17,

                        ),


                      ),

                    ),



                    Text(

                      _days(row),


                      style:

                      const TextStyle(

                        color:
                        Colors.indigo,


                        fontWeight:
                        FontWeight.bold,

                      ),

                    ),



                  ],


                ),




                subtitle:


                Text(

                  row['memo'] ?? '',

                ),



                trailing:


                Icon(

                  row['alarm_yn']==1

                      ?

                  Icons.notifications_active

                      :

                  Icons.notifications_off,


                  color:

                  row['alarm_yn']==1

                      ?

                  Colors.orange

                      :

                  Colors.grey,


                ),



              ),


            ),


          );


        },


      ),

      floatingActionButton:

      FloatingActionButton(

        backgroundColor:
        Colors.indigo,

        onPressed:
            () async {


          final result =
          await Navigator.push(


            context,


            MaterialPageRoute(


              builder:
                  (context) =>

              const TimeTableAddScreen(),


            ),


          );



          if(result == true){

            _loadTimeTable();

          }


        },


        child:

        const Icon(

          Icons.add,

          color:
          Colors.white,

        ),


      ),


    );


  }





  // ==========================================
  // 삭제 처리
  // 왼쪽 -> 오른쪽 스와이프
  // ==========================================
  Future<bool> _deleteConfirm(
      Map<String,dynamic> row
      ) async {


    final deletedRow =
    Map<String,dynamic>.from(row);



    await AlarmService.cancel(
      row['sn'],
    );


    await DatabaseHelper.instance
        .deleteTimeTable(
      row['sn'],
    );


    _loadTimeTable();



    if(!mounted){

      return true;

    }



    ScaffoldMessenger.of(context)
        .showSnackBar(


      SnackBar(

        content:

        Text(

          '${row['title']} 삭제됨',

        ),



        action:

        SnackBarAction(

          label:
          '되돌리기',



          onPressed:
              () async {


            await DatabaseHelper.instance
                .insertTimeTable(
              deletedRow,
            );



            if(deletedRow['alarm_yn'] == 1){


              final time =
              deletedRow['time']
                  .split(':');



              await AlarmService.schedule(

                id:
                deletedRow['sn'],


                hour:
                int.parse(
                    time[0]
                ),


                minute:
                int.parse(
                    time[1]
                ),


                title:
                deletedRow['title'],


                body:
                deletedRow['memo'] ?? '',


              );


            }



            _loadTimeTable();


          },


        ),


      ),


    );



    return true;


  }







  // ==========================================
  // 하루일과 수행 완료 기록
  // time_table_logs 저장
  // ==========================================
  Future<void> _completeTimeTable(
      Map<String,dynamic> row
      ) async {


    final now =
    DateTime.now();



    final date =

        "${now.year.toString().padLeft(4,'0')}-"
        "${now.month.toString().padLeft(2,'0')}-"
        "${now.day.toString().padLeft(2,'0')}";





    await DatabaseHelper.instance
        .insertTimeTableLog({


      'uuid':
      row['uuid'],


      'userid':
      row['userid'],


      'execute_date':
      date,


      'status':
      1,


      'done_dttm':
      now.toIso8601String(),


    });




    if(!mounted){

      return;

    }




    ScaffoldMessenger.of(context)
        .showSnackBar(


      SnackBar(

        content:

        Text(

          '${row['title']} 완료 👍',

        ),


      ),


    );


  }







  IconData _getIcon(
      String title
      ){


    if(title.contains('약')){

      return Icons.medication;

    }


    if(title.contains('출근')){

      return Icons.work;

    }


    if(title.contains('점심')){

      return Icons.restaurant;

    }


    if(title.contains('운동')){

      return Icons.fitness_center;

    }


    if(title.contains('잠')){

      return Icons.bed;

    }


    return Icons.event;


  }







  String _days(
      Map<String,dynamic> row
      ){


    List<String> days = [];



    if(row['mon']==1){

      days.add('월');

    }


    if(row['tue']==1){

      days.add('화');

    }


    if(row['wed']==1){

      days.add('수');

    }


    if(row['thu']==1){

      days.add('목');

    }


    if(row['fri']==1){

      days.add('금');

    }


    if(row['sat']==1){

      days.add('토');

    }


    if(row['sun']==1){

      days.add('일');

    }



    return days.join('');

  }


}