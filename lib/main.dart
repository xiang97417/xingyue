import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'models/app_record.dart';
import 'pages/calendar_page.dart';
import 'pages/bill_page.dart';

late Isar isar;
late FlutterLocalNotificationsPlugin notificationPlugin;
WebSocketChannel? syncChannel;
String? activePairCode;
const String serverUrl = "ws://替換成你的後端位址:8080";

Future<void> initNotify() async {
  notificationPlugin = FlutterLocalNotificationsPlugin();
  const androidSetting = AndroidInitializationSettings('@mipmap/ic_launcher');
  const initSetting = InitializationSettings(android: androidSetting);
  await notificationPlugin.initialize(initSetting);
}

Future<void> initDB() async {
  final dir = await getApplicationDocumentsDirectory();
  isar = await Isar.open([AppRecordSchema], directory: dir.path);
  await cleanOldRecords();
}

Future<void> cleanOldRecords() async {
  final expireTime = AppRecord.cutoff;
  await isar.writeTxn(() {
    return isar.appRecords.filter().createdAtLessThan(expireTime).deleteAll();
  });
}

void showNotify(String title, String content) async {
  const channel = AndroidNotificationDetails(
    "couple_main",
    "情侶通知",
    channelDescription: "訊息、來電、操作提醒",
    importance: Importance.max,
    priority: Priority.high,
  );
  final detail = NotificationDetails(android: channel);
  await notificationPlugin.show(DateTime.now().millisecond, title, content, detail);
}

void connectPair(String code) {
  activePairCode = code.trim();
  syncChannel = WebSocketChannel.connect(Uri.parse(serverUrl));
  syncChannel?.sink.add(jsonEncode({"type": "join", "code": activePairCode}));

  syncChannel?.stream.listen((raw) {
    try {
      final data = jsonDecode(raw);
      if (data["type"] == "callNotify") {
        showNotify("來電通知", "伴侶正在呼叫你");
      }
      saveRemoteRecord(data);
    } catch (_) {}
  });
}

Future<void> saveRemoteRecord(Map<String, dynamic> data) async {
  final typeName = data["recordType"];
  final type = RecordType.values.firstWhere((e) => e.name == typeName);
  final record = AppRecord()
    ..type = type
    ..payloadJson = jsonEncode(data["payload"])
    ..createdAt = data["createdAt"];
  await isar.writeTxn(() => isar.appRecords.put(record));
}

Future<void> saveAndSync(RecordType type, Map<String, dynamic> payload) async {
  final now = DateTime.now().millisecondsSinceEpoch;
  final record = AppRecord()
    ..type = type
    ..payloadJson = jsonEncode(payload)
    ..createdAt = now;
  await isar.writeTxn(() => isar.appRecords.put(record));

  syncChannel?.sink.add(jsonEncode({
    "type": "sync",
    "recordType": type.name,
    "payload": payload,
    "createdAt": now
  }));
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initNotify();
  await initDB();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "CoupleNest",
      theme: ThemeData(primarySwatch: Colors.pink),
      home: const PairPage(),
    );
  }
}

class PairPage extends StatefulWidget {
  const PairPage({super.key});

  @override
  State<PairPage> createState() => _PairPageState();
}

class _PairPageState extends State<PairPage> {
  final codeCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("配對連線")),
      body: Padding(import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'models/app_record.dart';
import 'pages/calendar_page.dart';
import 'pages/bill_page.dart';
import 'pages/nest_page.dart';

late Isar isar;
late FlutterLocalNotificationsPlugin notificationPlugin;
WebSocketChannel? syncChannel;
String? activePairCode;
const String serverUrl = "ws://替換成你的後端位址:8080";

Future<void> initNotify() async {
  notificationPlugin = FlutterLocalNotificationsPlugin();
  const androidSetting = AndroidInitializationSettings('@mipmap/ic_launcher');
  const initSetting = InitializationSettings(android: androidSetting);
  await notificationPlugin.initialize(initSetting);
}

Future<void> initDB() async {
  final dir = await getApplicationDocumentsDirectory();
  isar = await Isar.open([AppRecordSchema], directory: dir.path);
  await cleanOldRecords();
}

Future<void> cleanOldRecords() async {
  final expireTime = AppRecord.cutoff;
  await isar.writeTxn(() {
    return isar.appRecords.filter().createdAtLessThan(expireTime).deleteAll();
  });
}

void showNotify(String title, String content) async {
  const channel = AndroidNotificationDetails(
    "couple_main",
    "情侶通知",
    channelDescription: "訊息、來電、操作提醒",
    importance: Importance.max,
    priority: Priority.high,
  );
  final detail = NotificationDetails(android: channel);
  await notificationPlugin.show(DateTime.now().millisecond, title, content, detail);
}

void connectPair(String code) {
  activePairCode = code.trim();
  syncChannel = WebSocketChannel.connect(Uri.parse(serverUrl));
  syncChannel?.sink.add(jsonEncode({"type": "join", "code": activePairCode}));

  syncChannel?.stream.listen((raw) {
    try {
      final data = jsonDecode(raw);
      if (data["type"] == "callNotify") {
        showNotify("來電通知", "伴侶正在呼叫你");
      }
      saveRemoteRecord(data);
    } catch (_) {}
  });
}

Future<void> saveRemoteRecord(Map<String, dynamic> data) async {
  final typeName = data["recordType"];
  final type = RecordType.values.firstWhere((e) => e.name == typeName);
  final record = AppRecord()
    ..type = type
    ..payloadJson = jsonEncode(data["payload"])
    ..createdAt = data["createdAt"];
  await isar.writeTxn(() => isar.appRecords.put(record));
}

Future<void> saveAndSync(RecordType type, Map<String, dynamic> payload) async {
  final now = DateTime.now().millisecondsSinceEpoch;
  final record = AppRecord()
    ..type = type
    ..payloadJson = jsonEncode(payload)
    ..createdAt = now;
  await isar.writeTxn(() => isar.appRecords.put(record));

  syncChannel?.sink.add(jsonEncode({
    "type": "sync",
    "recordType": type.name,
    "payload": payload,
    "createdAt": now
  }));
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initNotify();
  await initDB();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "CoupleNest",
      theme: ThemeData(primarySwatch: Colors.pink),
      home: const PairPage(),
    );
  }
}

class PairPage extends StatefulWidget {
  const PairPage({super.key});

  @override
  State<PairPage> createState() => _PairPageState();
}

class _PairPageState extends State<PairPage> {
  final codeCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("配對連線")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: codeCtrl,
              decoration: const InputDecoration(labelText: "配對碼，兩人要相同"),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                connectPair(codeCtrl.text);
                Navigator.push(context, MaterialPageRoute(builder: (_) => HomePage()));
              },
              child: const Text("配對"),
            )
          ],
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  final List<Widget> pageList = const [
    CalendarPage(),
    BillPage(),
    NestPage(),
    Center(child: Text("聊天頁（待開發）")),
    Center(child: Text("遊戲頁（待開發）")),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("情侶小窩")),
      body: pageList[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (idx) => setState(() => selectedIndex = idx),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: "日曆"),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance), label: "帳本"),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "小窩"),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: "聊天"),
          BottomNavigationBarItem(icon: Icon(Icons.games), label: "遊戲"),
        ],
      ),
    );
  }
}


      ]),
    );
  }
}
