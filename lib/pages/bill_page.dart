import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import '../models/app_record.dart';
import '../main.dart';

class BillPage extends StatefulWidget {
  const BillPage({super.key});

  @override
  State<BillPage> createState() => _BillPageState();
}

class _BillPageState extends State<BillPage> {
  final titleCtrl = TextEditingController();
  final amountCtrl = TextEditingController();
  String selectedType = "支出";
  List<Map<String, dynamic>> billList = [];

  @override
  void initState() {
    super.initState();
    loadBill();
  }

  Future<void> loadBill() async {
    final records = await isar.appRecords
        .filter()
        .typeEqualTo(RecordType.bill)
        .findAll();
    billList = records.map((e) => Map<String, dynamic>.from(e.payloadJson)).toList();
    setState(() {});
  }

  Future<void> addBill() async {
    final title = titleCtrl.text.trim();
    final amountText = amountCtrl.text.trim();
    if (title.isEmpty || amountText.isEmpty) return;

    final payload = {
      "title": title,
      "amount": double.parse(amountText),
      "billType": selectedType,
      "time": DateTime.now().millisecondsSinceEpoch,
    };
    await saveAndSync(RecordType.bill, payload);

    titleCtrl.clear();
    amountCtrl.clear();
    loadBill();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("共同帳本")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: "項目名稱"),
                ),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "金額"),
                ),
                Row(
                  children: [
                    const Text("類型："),
                    Radio(
                      value: "支出",
                      groupValue: selectedType,
                      onChanged: (v) => setState(() => selectedType = v!),
                    ),
                    const Text("支出"),
                    Radio(
                      value: "收入",
                      groupValue: selectedType,
                      onChanged: (v) => setState(() => selectedType = v!),
                    ),
                    const Text("收入"),
                  ],
                ),
                ElevatedButton(onPressed: addBill, child: const Text("新增帳目")),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView.builder(
              itemCount: billList.length,
              itemBuilder: (context, index) {
                final item = billList[index];
                final time = DateTime.fromMillisecondsSinceEpoch(item["time"]);
                return ListTile(
                  title: Text(item["title"]),
                  subtitle: Text("${time.month}/${time.day}"),
                  trailing: Text(
                    "${item["billType"] == '支出' ? '-' : '+'} ${item["amount"]}",
                    style: TextStyle(
                      color: item["billType"] == "支出" ? Colors.red : Colors.green,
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
}
