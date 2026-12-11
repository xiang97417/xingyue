import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/app_record.dart';
import '../main.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late DateTime _focusedDay;
  DateTime? _selectedDay;
  List<Map<String, dynamic>> eventList = [];
  final titleCtrl = TextEditingController();
  final noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime.now();
    _selectedDay = DateTime.now();
    loadEvent();
  }

  Future<void> loadEvent() async {
    final allRecord = await isar.appRecords
        .filter()
        .typeEqualTo(RecordType.calendar)
        .findAll();
    eventList = allRecord
        .map((e) => Map<String, dynamic>.from(e.payloadJson))
        .toList();
    setState(() {});
  }

  Future<void> addEvent() async {
    if (titleCtrl.text.trim().isEmpty || _selectedDay == null) return;
    final payload = {
      "title": titleCtrl.text.trim(),
      "note": noteCtrl.text.trim(),
      "date": _selectedDay!.millisecondsSinceEpoch,
    };
    await saveAndSync(RecordType.calendar, payload);
    titleCtrl.clear();
    noteCtrl.clear();
    loadEvent();
  }

  List<Map<String, dynamic>> getEventByDay(DateTime day) {
    return eventList.where((item) {
      final eventTime = DateTime.fromMillisecondsSinceEpoch(item["date"]);
      return isSameDay(eventTime, day);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("日曆")),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2035, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
            onDaySelected: (selected, focused) {
              setState(() {
                _selectedDay = selected;
                _focusedDay = focused;
              });
            },
            onPageChanged: (focused) {
              _focusedDay = focused;
            },
            eventLoader: getEventByDay,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: getEventByDay(_selectedDay!).length,
              itemBuilder: (context, index) {
                final item = getEventByDay(_selectedDay!)[index];
                return ListTile(
                  title: Text(item["title"]),
                  subtitle: Text(item["note"]),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: "標題"),
                ),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(labelText: "備註"),
                ),
                ElevatedButton(onPressed: addEvent, child: const Text("新增行程"))
              ],
            ),
          )
        ],
      ),
    );
  }
}
