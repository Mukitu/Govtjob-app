import 'package:flutter/material.dart';

class PracticeHubScreen extends StatelessWidget {
  const PracticeHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Practice Hub")),
      body: const Center(
        child: Text("এই স্ক্রিনটির কাজ এখন Subject Detail স্ক্রিনে স্থানান্তরিত হয়েছে।"),
      ),
    );
  }
}
