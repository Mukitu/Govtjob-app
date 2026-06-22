import 'package:flutter/material.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("পরীক্ষার ইতিহাস", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF3730A3),
      ),
      body: Center(
        child: TextButton(
          style: ButtonStyle(
            foregroundColor: WidgetStateProperty.all<Color>(Colors.white), // এররটি ফিক্স করা হলো
            backgroundColor: WidgetStateProperty.all<Color>(const Color(0xFF3730A3)),
          ),
          onPressed: () {},
          child: const Text("ইতিহাস দেখুন"),
        ),
      ),
    );
  }
}
