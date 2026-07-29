import 'package:etc/core/gv.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import 'package:etc/server/control/database_helper.dart';

import 'package:etc/service/alarm_service.dart';


class TimeTableAddScreen extends StatefulWidget {

  const TimeTableAddScreen({
    super.key,
  });


  @override
  State<TimeTableAddScreen> createState() =>
      _TimeTableAddScreenState();

}



class _TimeTableAddScreenState
    extends State<TimeTableAddScreen> {


  final TextEditingController titleController =
  TextEditingController();


  final TextEditingController memoController =
  TextEditingController();


  // TimeOfDay selectedTime =
  // const TimeOfDay(
  //   hour: 6,
  //   minute: 30,
  // );

  TimeOfDay selectedTime = TimeOfDay.now();

  bool alarmYn = true;


  bool mon = true;
  bool tue = true;
  bool wed = true;
  bool thu = true;
  bool fri = true;
  bool sat = true;
  bool sun = true;



  Future<void> _selectTime() async {


    final result = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );


    if(result != null){

      setState(() {
        selectedTime = result;
      });

    }

  }



  Future<void> _save() async {

    // final box = Hive.box('settings');
    //
    // final userid = box.get(
    //   'user_email',
    //   defaultValue: '',
    // );
    await gv.loadSettingsFromDb();
    //if (gv.email != "guest@gmail.com" && gv.email.isNotEmpty) {
    //  await FirebaseAnalytics.instance.setUserId(id: gv.email);
    //}


    if(titleController.text.trim().isEmpty){

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text('제목을 입력하세요'),
        ),
      );

      return;
    }



    final time =
        '${selectedTime.hour.toString().padLeft(2,'0')}:'
        '${selectedTime.minute.toString().padLeft(2,'0')}';



    //await DatabaseHelper.instance.insertTimeTable({
    final sn = await DatabaseHelper.instance.insertTimeTable({

      'uuid': const Uuid().v4(),

      'userid': gv.email,

      'time': time,

      'title': titleController.text.trim(),

      'memo': memoController.text.trim(),

      'mon': mon ? 1 : 0,
      'tue': tue ? 1 : 0,
      'wed': wed ? 1 : 0,
      'thu': thu ? 1 : 0,
      'fri': fri ? 1 : 0,
      'sat': sat ? 1 : 0,
      'sun': sun ? 1 : 0,

      'alarm_yn': alarmYn ? 1 : 0,

    });

    // 알람 사용이면 즉시 등록
    if (alarmYn) {
      await AlarmService.schedule(
        id: sn,
        hour: selectedTime.hour,
        minute: selectedTime.minute,
        title: titleController.text.trim(),
        body: memoController.text.trim(),
      );
    }


    if(!mounted) return;


    Navigator.pop(
      context,
      true,
    );


  }





  Widget _dayButton(
      String text,
      bool value,
      Function(bool) onChanged,
      ){

    return FilterChip(

      label: Text(text),

      selected: value,

      onSelected: onChanged,

    );

  }





  @override
  Widget build(BuildContext context) {


    return Scaffold(


      appBar: AppBar(

        title: const Text(
          '타임테이블 추가',
        ),

        backgroundColor: Colors.indigo,

        foregroundColor: Colors.white,

      ),



      body: Padding(

        padding:
        const EdgeInsets.all(16),


        child: ListView(


          children: [



            // 시간

            ListTile(

              title: const Text(
                '시간',
              ),

              subtitle: Text(
                '${selectedTime.hour.toString().padLeft(2,'0')}:'
                    '${selectedTime.minute.toString().padLeft(2,'0')}',
              ),


              trailing:
              const Icon(
                Icons.access_time,
              ),


              onTap: _selectTime,

            ),




            const SizedBox(
              height:20,
            ),




            TextField(

              controller:titleController,

              decoration:
              const InputDecoration(

                labelText:'할 일',

                border:
                OutlineInputBorder(),

              ),

            ),




            const SizedBox(
              height:16,
            ),




            TextField(

              controller:memoController,

              maxLines:3,

              decoration:
              const InputDecoration(

                labelText:'메모',

                border:
                OutlineInputBorder(),

              ),

            ),




            const SizedBox(
              height:20,
            ),




            const Text(
              '반복 요일',
              style:
              TextStyle(
                fontWeight:
                FontWeight.bold,
              ),
            ),



            Wrap(

              spacing:8,

              children: [


                _dayButton(
                    '월',
                    mon,
                        (v)=>setState(()=>mon=v)
                ),

                _dayButton(
                    '화',
                    tue,
                        (v)=>setState(()=>tue=v)
                ),

                _dayButton(
                    '수',
                    wed,
                        (v)=>setState(()=>wed=v)
                ),

                _dayButton(
                    '목',
                    thu,
                        (v)=>setState(()=>thu=v)
                ),

                _dayButton(
                    '금',
                    fri,
                        (v)=>setState(()=>fri=v)
                ),

                _dayButton(
                    '토',
                    sat,
                        (v)=>setState(()=>sat=v)
                ),

                _dayButton(
                    '일',
                    sun,
                        (v)=>setState(()=>sun=v)
                ),

              ],

            ),




            SwitchListTile(

              title:
              const Text(
                '알림 사용',
              ),

              value:
              alarmYn,

              onChanged:(v){

                setState(() {
                  alarmYn=v;
                });

              },

            ),




            const SizedBox(
              height:30,
            ),




            ElevatedButton.icon(

              icon:
              const Icon(
                Icons.save,
              ),

              label:
              const Text(
                '저장',
              ),


              style:
              ElevatedButton.styleFrom(

                backgroundColor:
                Colors.indigo,

                foregroundColor:
                Colors.white,

                padding:
                const EdgeInsets.all(15),

              ),


              onPressed:_save,

            )

          ],

        ),

      ),

    );

  }

}