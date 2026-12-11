import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import '../models/app_record.dart';
import '../main.dart';

class NestPage extends StatefulWidget {
  const NestPage({super.key});

  @override
  State<NestPage> createState() => _NestPageState();
}

class _NestPageState extends State<NestPage> {
  final actionCtrl = TextEditingController();
  List<Map<String, dynamic>> actionList = [];

  @override
  void initState() {
    super.initState();
    loadAction();
  }

  Future<void> loadAction() async {
    final records = await isar.appRecords
        .filter()
        .typeEqualTo(RecordType.nestAction)
        .findAll();
    actionList = records.map((e) => Map<String, dynamic>.from(e.payloadJson)).toList();
    setState(() {});
  }

  Future<void> addAction() async {
    final content = actionCtrl.text.trim();
    if (content.isEmpty) return;

    final payload = {
      "content": content,
      "createTime": DateTime.now().millisecondsSinceEpoch,
    };
    await saveAndSync(RecordType.nestAction, payload);
    actionCtrl.clear();
    loadAction();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("情侶小窩")),
      body: Column(
        children: [
          Expanded(
            child: actionList.isEmpty
                ? const Center(child: Text("還沒有小窩紀錄，來寫下你們的小事吧"))
                : ListView.builder(
                    reverse: true,
                    itemCount: actionList.length,
                    itemBuilder: (context, index) {
                      final item = actionList[index];
                      final time = DateTime.fromMillisecondsSinceEpoch(item["createTime"]);
                      return ListTile(
                        title: Text(item["content"]),
                        subtitle: Text("${time.year}/${time.month}/${time.day}"),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: actionCtrl,
                    decoration: const InputDecoration(labelText: "寫下屬於你們的小事"),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: addAction, child: const Text("送出"))
              ],
            ),
          )
        ],
      ),
    );
  }
}
