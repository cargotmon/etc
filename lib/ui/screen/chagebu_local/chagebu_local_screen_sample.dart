import 'package:flutter/material.dart';

class ChagebuLocalScreen_sample extends StatefulWidget {
  const ChagebuLocalScreen_sample({super.key});

  @override
  State<ChagebuLocalScreen_sample> createState() =>
      _ChagebuLocalScreenState();
}

class _ChagebuLocalScreenState
    extends State<ChagebuLocalScreen_sample> {

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xff121212),

      appBar: AppBar(
        backgroundColor: const Color(0xff121212),
        elevation: 0,
        title: const Text(
          "차계부",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [

          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),

          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () {},
          ),

          PopupMenuButton(
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 0,
                child: Text("동기화"),
              ),
              const PopupMenuItem(
                value: 1,
                child: Text("설정"),
              ),
            ],
          )
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.red,
        onPressed: () {},
        child: const Icon(Icons.add),
      ),

      body: Column(

        children: [

          //--------------------------------------
          // 상단 Summary
          //--------------------------------------

          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(18),

            decoration: BoxDecoration(
              color: const Color(0xff1E1E1E),
              borderRadius: BorderRadius.circular(16),
            ),

            child: Column(

              children: [

                Row(

                  children: [

                    const Icon(
                      Icons.motorcycle,
                      color: Colors.red,
                    ),

                    const SizedBox(width: 8),

                    const Text(
                      "CT125",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const Spacer(),

                    Text(
                      "2026.07",
                      style: TextStyle(
                        color: Colors.grey.shade400,
                      ),
                    )

                  ],
                ),

                const SizedBox(height: 24),

                _summaryRow(
                    "이번달",
                    "₩ 128,500"),

                const SizedBox(height: 12),

                _summaryRow(
                    "총누적",
                    "₩ 5,231,000"),

                const SizedBox(height: 12),

                _summaryRow(
                    "총주행",
                    "18,235 km"),

              ],
            ),
          ),

          //--------------------------------------
          // Filter
          //--------------------------------------

          SizedBox(
            height: 42,

            child: ListView(

              scrollDirection: Axis.horizontal,

              children: [

                _chip("전체", true),
                _chip("주유", false),
                _chip("정비", false),
                _chip("보험", false),
                _chip("세금", false),
                _chip("용품", false),

              ],
            ),
          ),

          const SizedBox(height: 8),

          //--------------------------------------
          // List
          //--------------------------------------

          Expanded(

            child: ListView.builder(

              itemCount: 20,

              itemBuilder: (_, i){

                return Card(

                  color: const Color(0xff1D1D1D),

                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),

                  child: ListTile(

                    leading: const CircleAvatar(
                      backgroundColor: Colors.red,
                      child: Icon(
                        Icons.local_gas_station,
                        color: Colors.white,
                      ),
                    ),

                    title: const Text(
                      "좋은기름나라",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    subtitle: const Text(
                      "2026.07.29   •   18,235 km",
                    ),

                    trailing: const Text(
                      "18,000원",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),

                  ),

                );

              },

            ),

          ),

        ],

      ),

    );

  }

  Widget _summaryRow(
      String title,
      String value){

    return Row(

      children: [

        Text(
          title,
          style: TextStyle(
            color: Colors.grey.shade400,
          ),
        ),

        const Spacer(),

        Text(
          value,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),

      ],

    );

  }

  Widget _chip(
      String text,
      bool selected){

    return Padding(

      padding: const EdgeInsets.only(
        left: 12,
      ),

      child: ChoiceChip(

        selected: selected,

        label: Text(text),

        selectedColor: Colors.red,

        backgroundColor: const Color(0xff2A2A2A),

        labelStyle: TextStyle(
          color: selected
              ? Colors.white
              : Colors.grey.shade300,
        ),

        onSelected: (_){},

      ),

    );

  }

}