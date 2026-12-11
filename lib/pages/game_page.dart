import 'package:flutter/material.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("情侶小遊戲")),
      body: const Center(
        child: Text("遊戲功能後續新增，例如：情侶問答、抽籤、默契測驗"),
      ),
    );
  }
}
