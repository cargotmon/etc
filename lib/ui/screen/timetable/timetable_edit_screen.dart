import 'package:etc/service/alarm_service.dart';
import 'package:flutter/material.dart';
import 'package:etc/core/gv.dart';
import 'package:etc/server/control/database_helper.dart';


class TimeTableEditScreen extends StatefulWidget {

  final Map<String, dynamic> timetable;

  const TimeTableEditScreen({
    super.key,
    required this.timetable,
  });


  @override
  State<TimeTableEditScreen> createState() =>
      _TimeTableEditScreenState();

}



class _TimeTableEditScreenState
    extends State<TimeTableEditScreen> {


  final TextEditingController titleController =
  TextEditingController();


  final TextEditingController memoController =
  TextEditingController();


  TimeOfDay selectedTime =
  const TimeOfDay(
    hour: 6,
    minute: 30,
  );


  bool alarmYn = true;

  bool mon = true;
  bool tue = true;
  bool wed = true;
  bool thu = true;
  bool fri = true;
  bool sat = true;
  bool sun = true;



  @override
  void initState() {

    super.initState();


    final data = widget.timetable;


    titleController.text =
        data['title'] ?? '';


    memoController.text =
        data['memo'] ?? '';



    if(data['time'] != null){

      final arr =
      data['time'].toString().split(':');


      selectedTime =
          TimeOfDay(
            hour: int.parse(arr[0]),
            minute: int.parse(arr[1]),
          );

    }



    mon = data['mon'] == 1;
    tue = data['tue'] == 1;
    wed = data['wed'] == 1;
    thu = data['thu'] == 1;
    fri = data['fri'] == 1;
    sat = data['sat'] == 1;
    sun = data['sun'] == 1;


    alarmYn =
        data['alarm_yn'] == 1;

  }



  Future<void> _selectTime() async {

    final result =
    await showTimePicker(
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


    await gv.loadSettingsFromDb();


    if(titleController.text.trim().isEmpty){

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content:
          Text('제목을 입력하세요'),
        ),
      );

      return;

    }



    final time =
        '${selectedTime.hour.toString().padLeft(2,'0')}:'
        '${selectedTime.minute.toString().padLeft(2,'0')}';



    await DatabaseHelper.instance.updateTimeTable({

      'sn':
      widget.timetable['sn'],


      'userid':
      gv.email,


      'time':
      time,


      'title':
      titleController.text.trim(),


      'memo':
      memoController.text.trim(),


      'mon':
      mon ? 1 : 0,

      'tue':
      tue ? 1 : 0,

      'wed':
      wed ? 1 : 0,

      'thu':
      thu ? 1 : 0,

      'fri':
      fri ? 1 : 0,

      'sat':
      sat ? 1 : 0,

      'sun':
      sun ? 1 : 0,


      'alarm_yn':
      alarmYn ? 1 : 0,

    });

    // 수정 후 알림 다시 등록
    if (alarmYn) {

      await AlarmService.schedule(
        id: widget.timetable['sn'],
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

      label:
      Text(text),

      selected:
      value,

      onSelected:
      onChanged,

    );

  }





  @override
  Widget build(BuildContext context) {


    return Scaffold(

      appBar: AppBar(

        title:
        const Text(
          '타임테이블 수정',
        ),

        backgroundColor:
        Colors.indigo,

        foregroundColor:
        Colors.white,

      ),


      body:
      Padding(

        padding:
        const EdgeInsets.all(16),


        child:
        ListView(

          children: [


            ListTile(

              title:
              const Text('시간'),


              subtitle:
              Text(
                '${selectedTime.hour.toString().padLeft(2,'0')}:'
                    '${selectedTime.minute.toString().padLeft(2,'0')}',
              ),


              trailing:
              const Icon(Icons.access_time),


              onTap:
              _selectTime,

            ),



            const SizedBox(height:20),



            TextField(

              controller:
              titleController,

              decoration:
              const InputDecoration(

                labelText:'할 일',

                border:
                OutlineInputBorder(),

              ),

            ),



            const SizedBox(height:16),



            TextField(

              controller:
              memoController,

              maxLines:
              3,


              decoration:
              const InputDecoration(

                labelText:'메모',

                border:
                OutlineInputBorder(),

              ),

            ),



            const SizedBox(height:20),



            const Text(
              '반복 요일',
              style:
              TextStyle(
                fontWeight:
                FontWeight.bold,
              ),
            ),



            Wrap(

              spacing:
              8,


              children:[


                _dayButton('월',mon,(v)=>setState(()=>mon=v)),

                _dayButton('화',tue,(v)=>setState(()=>tue=v)),

                _dayButton('수',wed,(v)=>setState(()=>wed=v)),

                _dayButton('목',thu,(v)=>setState(()=>thu=v)),

                _dayButton('금',fri,(v)=>setState(()=>fri=v)),

                _dayButton('토',sat,(v)=>setState(()=>sat=v)),

                _dayButton('일',sun,(v)=>setState(()=>sun=v)),


              ],

            ),



            SwitchListTile(

              title:
              const Text('알림 사용'),


              value:
              alarmYn,


              onChanged:
                  (v){

                setState(() {

                  alarmYn=v;

                });

              },

            ),



            const SizedBox(height:30),



            ElevatedButton.icon(

              icon:
              const Icon(Icons.save),


              label:
              const Text('수정 저장'),


              style:
              ElevatedButton.styleFrom(

                backgroundColor:
                Colors.indigo,

                foregroundColor:
                Colors.white,

              ),


              onPressed:
              _save,

            )


          ],

        ),

      ),

    );


  }


}