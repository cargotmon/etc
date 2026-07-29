import 'package:etc/service/alarm_service.dart';
import 'package:etc/ui/screen/timetable/timetable_edit_screen.dart';
import 'package:flutter/material.dart';
import 'package:etc/server/control/database_helper.dart';
import 'timetable_add_screen.dart';

class TimeTableScreen_bakcup_260727 extends StatefulWidget
{
  const TimeTableScreen_bakcup_260727({super.key});

  @override
  State<TimeTableScreen_bakcup_260727> createState() => _TimeTableScreenState();
}

class _TimeTableScreenState extends State<TimeTableScreen_bakcup_260727> {

  List<Map<String,dynamic>> timetable = [];

  @override
  void initState(){
    super.initState();
    _loadTimeTable();
  }

  Future<void> _loadTimeTable() async {

    final data =
    await DatabaseHelper.instance.getTimeTables();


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

        backgroundColor: Colors.indigo,

        foregroundColor: Colors.white,
        actions: [

          IconButton(
            icon: const Icon(
              Icons.alarm_add,
            ),

            tooltip: '알람 등록',

            onPressed: () async {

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
              Icons.refresh,
            ),

            onPressed: _loadTimeTable,

          ),


        ],


      ),



      body: timetable.isEmpty


          ? const Center(

        child: Text(

          '등록된 일정이 없습니다.',

          style: TextStyle(
              color: Colors.grey,
              fontSize:16
          ),

        ),

      )



          :ListView.builder(
        padding:
        const EdgeInsets.all(10),

        itemCount: timetable.length,

        itemBuilder:(context,index){
          final row =
          timetable[index];



          return Dismissible(


            key: Key(
              row['uuid'],
            ),



            //direction: DismissDirection.endToStart,
            // 스와이프 방향 양쪽 허용.
            //direction: DismissDirection.horizontal,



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
                color:Colors.white,
              ),

            ),


            // 바로 삭제되는 로직 백업용
            // onDismissed:(direction) async {
            //   await AlarmService.cancel(
            //     row['sn'],
            //   );
            //   await DatabaseHelper.instance
            //       .deleteTimeTable(
            //     row['sn'],
            //   );
            //   _loadTimeTable();
            // },
            onDismissed: (direction) async {

              // 왼쪽 → 오른쪽 : 삭제 처리
              if(direction == DismissDirection.startToEnd){

                // 삭제 Undo를 위한 원본 데이터 백업
                final deletedRow = Map<String, dynamic>.from(row);

                // 등록된 알람 제거
                await AlarmService.cancel(row['sn']);

                // 타임테이블 삭제
                await DatabaseHelper.instance.deleteTimeTable(row['sn']);

                // 목록 갱신
                _loadTimeTable();

                if(!mounted) return;

                // 삭제 후 되돌리기 버튼 제공
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${row['title']} 삭제됨'),
                    action: SnackBarAction(
                      label: '되돌리기',
                      onPressed: () async {

                        // 기존 데이터 그대로 복원
                        await DatabaseHelper.instance.insertTimeTable(deletedRow);

                        // 알람 다시 등록
                        if(deletedRow['alarm_yn'] == 1){
                          await AlarmService.schedule(
                            id: deletedRow['sn'],
                            hour: int.parse(deletedRow['time'].split(':')[0]),
                            minute: int.parse(deletedRow['time'].split(':')[1]),
                            title: deletedRow['title'],
                            body: deletedRow['memo'] ?? '',
                          );
                        }

                        _loadTimeTable();
                      },
                    ),
                  ),
                );

              }


              // 오른쪽 → 왼쪽 : 오늘 수행 완료 처리
              if(direction == DismissDirection.endToStart){

                await _completeTimeTable(row);

                // 목록 다시 표시
                _loadTimeTable();

                // 삭제하지 않음
                return;
              }

            },


            child: Card(


              elevation:3,


              margin:
              const EdgeInsets.symmetric(
                vertical:6,
              ),



              child: ListTile(



                onTap:() async {


                  final result =
                  await Navigator.push(

                    context,

                    MaterialPageRoute(

                      builder:(context)=>

                          TimeTableEditScreen(

                            timetable: row,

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

                      child: Text(

                        row['title'],

                        style:
                        const TextStyle(

                          fontWeight:
                          FontWeight.bold,

                          fontSize:17,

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

                Column(

                  crossAxisAlignment:
                  CrossAxisAlignment.start,


                  children:[



                    const SizedBox(
                      height:8,
                    ),




                    Row(

                      children:[


                        const Icon(

                          Icons.access_time,

                          size:18,

                          color:
                          Colors.orange,

                        ),



                        const SizedBox(
                          width:5,
                        ),



                        Text(

                          row['time'],

                          style:
                          const TextStyle(

                            fontSize:16,

                            fontWeight:
                            FontWeight.bold,

                          ),

                        ),


                      ],

                    ),




                    if(row['memo'] != null &&
                        row['memo'].toString().isNotEmpty)

                      Padding(

                        padding:
                        const EdgeInsets.only(
                          top:6,
                        ),

                        child:Text(

                          row['memo'],

                          maxLines:2,

                          overflow:
                          TextOverflow.ellipsis,

                          style:
                          const TextStyle(

                            color:
                            Colors.grey,

                          ),

                        ),

                      ),



                  ],

                ),




                trailing:

                Icon(

                  row['alarm_yn']==1

                      ? Icons.notifications_active

                      : Icons.notifications_off,


                  color:

                  row['alarm_yn']==1

                      ? Colors.orange

                      : Colors.grey,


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


        onPressed:() async{


          final result =
          await Navigator.push(

            context,

            MaterialPageRoute(

              builder:(context)=>

              const TimeTableAddScreen(),

            ),

          );



          if(result==true){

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


  IconData _getIcon(String title){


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

  String _days(Map<String,dynamic> row){
    List<String> days=[];
    if(row['mon']==1) days.add('월');
    if(row['tue']==1) days.add('화');
    if(row['wed']==1) days.add('수');
    if(row['thu']==1) days.add('목');
    if(row['fri']==1) days.add('금');
    if(row['sat']==1) days.add('토');
    if(row['sun']==1) days.add('일');

    return days.join('');
  }


  // 완료 함수 추가.
  Future<void> _completeTimeTable( Map<String,dynamic> row ) async
  {
    final now = DateTime.now();

    final date =
        "${now.year.toString().padLeft(4,'0')}-"
        "${now.month.toString().padLeft(2,'0')}-"
        "${now.day.toString().padLeft(2,'0')}";


    await DatabaseHelper.instance.insertTimeTableLog({
      'uuid': row['uuid'],
      'userid': row['userid'],
      'execute_date': date,
      'status': 1,
      'done_dttm': now.toIso8601String(),
    });

    ScaffoldMessenger.of(context) .showSnackBar(
      SnackBar(
        content:
        Text(
          '${row['title']} 완료 👍',
        ),
      ),

    );

  }

}