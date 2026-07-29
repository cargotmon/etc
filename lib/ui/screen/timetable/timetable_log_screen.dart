import 'package:flutter/material.dart';
import 'package:etc/server/control/database_helper.dart';
import 'package:etc/core/gv.dart';

class TimeTableLogScreen extends StatefulWidget {

  const TimeTableLogScreen({ super.key, });


  @override
  State<TimeTableLogScreen> createState() => _TimeTableLogScreenState();

}

class _TimeTableLogScreenState
    extends State<TimeTableLogScreen> {

  List<Map<String,dynamic>> logs = [];

  @override
  void initState(){
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    final now = DateTime.now();

    final date =
        "${now.year.toString().padLeft(4,'0')}-"
        "${now.month.toString().padLeft(2,'0')}-"
        "${now.day.toString().padLeft(2,'0')}";


    final data =
    await DatabaseHelper.instance.getTimeTableLogs(
      date,
      gv.email, //gv.userId,
    );

    if(!mounted) return;

    setState(() {
      logs = data;
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title:
        const Text(
          '하루일과 기록',
        ),

        backgroundColor:
        Colors.indigo,

        foregroundColor:
        Colors.white,

      ),


      body: logs.isEmpty ?

      const Center(

        child:
        Text(
          '수행 기록이 없습니다.',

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
        const EdgeInsets.all(12),

        itemCount:
        logs.length,

        itemBuilder:
            (context,index){


          final row = logs[index];

          final int status = row['status'] ?? 0;

          debugPrint(
              '${row['title']} '
                  'uuid=${row['uuid']} '
                  'log_uuid=${row['log_uuid']} '
                  'status=${row['status']}'
          );

          debugPrint(
              '${row['title']} status=${row['status']} type=${row['status'].runtimeType}'
          );

          return Card(

            margin: const EdgeInsets.symmetric(
              vertical: 3,
            ),

            elevation: 1,

            child: ListTile(

              dense: true,

              visualDensity: const VisualDensity(
                vertical: -2,
              ),

              leading: Icon(
                row['status'] == 1
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,

                color:
                row['status'] == 1
                    ? Colors.green
                    : Colors.grey,
              ),


              title: Text(
                row['title'] ?? '',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),


              subtitle: Text(
                '${row['execute_date']}  ${row['done_dttm']?.toString().substring(11,16) ?? ''}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),


            ),

          );

          // return Card(
          //   margin: const EdgeInsets.symmetric(
          //     vertical: 2,
          //     horizontal: 8,
          //   ),
          //
          //   child: ListTile(
          //     dense: true,
          //
          //     contentPadding:
          //     const EdgeInsets.symmetric(
          //       horizontal: 12,
          //       vertical: 0,
          //     ),
          //
          //     leading: Icon(
          //       status == 1
          //           ? Icons.check_circle
          //           : Icons.radio_button_unchecked,
          //       color:
          //       status == 1
          //           ? Colors.green
          //           : Colors.grey,
          //       size: 22,
          //     ),
          //
          //     title: Text(
          //       row['title'] ?? '',
          //       style: const TextStyle(
          //         fontSize: 14,
          //       ),
          //     ),
          //
          //     trailing: Text(
          //       row['time'] ?? '',
          //       style: const TextStyle(
          //         fontSize: 12,
          //         color: Colors.grey,
          //       ),
          //     ),
          //   ),
          // );

        },


      ),


    );


  }


}