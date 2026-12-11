import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import '../models/app_record.dart';
import '../main.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final msgCtrl = TextEditingController();
  List<Map<String, dynamic>> msgList = [];

  @override
  void initState() {
    super.initState();
    loadMessage();
  }

  Future<void> loadMessage() async {
    final records = await isar.appRecords
        .filter()
        .typeEqualTo(RecordType.chat)
        .findAll();
    msgList = records.map((e) => Map<String, dynamic>.from(e.payloadJson)).toList();
    setState(() {});
  }

  Future<void> sendMessage() async {
    final content = msgCtrl.text.trim();
    if (content.isEmpty) return;

    final payload = {
      "content": content,
      "sendTime": DateTime.now().millisecondsSinceEpoch,
    };
    await saveAndSync(RecordType.chat, payload);
    msgCtrl.clear();
    loadMessage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("情侶聊天")),
      body: Column(
        children: [
          Expanded(
            child: msgList.isEmpty
                ? const Center(child: Text("還沒有訊息，開始聊天吧"))
                : ListView.builder(
                    reverse: true,
                    itemCount: msgList.length,
                    itemBuilder: (context, index) {
                      final item = msgList[index];
                      final time = DateTime.fromMillisecondsSinceEpoch(item["sendTime"]);
                      return Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.pink.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(item["content"]),
                              Text(
                                "${time.hour}:${time.minute.toString().padLeft(2, '0')}",
                                style: const TextStyle(fontSize: 10, color: Colors.grey),
                              )
                            ],
                          ),
                        ),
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
                    controller: msgCtrl,
                    decoration: const InputDecoration(labelText: "輸入訊息"),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: sendMessage, child: const Text("傳送"))
              ],
            ),
          )
        ],
      ),
    );
  }
}
