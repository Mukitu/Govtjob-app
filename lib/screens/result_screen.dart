import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class ResultScreen extends StatefulWidget {
  final int totalQuestions;
  final int correctAnswers;
  final String subject;

  const ResultScreen({super.key, required this.totalQuestions, required this.correctAnswers, required this.subject});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool isSharing = false;

  void _shareScoreToCommunity() async {
    setState(() => isSharing = true);
    final prefs = await SharedPreferences.getInstance();
    String userName = prefs.getString("user_name") ?? "নামহীন পরীক্ষার্থী";
    String todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());

    // ক্লাউড ডেটাবেজে লাইভ পুশ (যা অন্য সব ইউজার দেখতে পাবে)
    await FirebaseFirestore.instance.collection('leaderboard').add({
      'name': userName,
      'score': widget.correctAnswers,
      'total': widget.totalQuestions,
      'subject': widget.subject,
      'date': todayStr,
      'timestamp': FieldValue.serverTimestamp(),
    });

    // লোকাল এক্সপি ও সেভ করা
    int currentXp = prefs.getInt("total_xp") ?? 0;
    await prefs.setInt("total_xp", currentXp + widget.correctAnswers);

    setState(() => isSharing = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("🚀 লিডারবোর্ডে আপনার লাইভ স্কোর শেয়ার করা হয়েছে!")));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    double percentage = (widget.correctAnswers / widget.totalQuestions) * 100;

    return Scaffold(
      appBar: AppBar(title: const Text("পরীক্ষার ফলাফল"), automaticallyImplyLeading: false),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text("আপনার পারফরম্যান্স রিপোর্ট", textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 150,
                  height: 150,
                  child: CircularProgressIndicator(
                    value: widget.correctAnswers / widget.totalQuestions,
                    strokeWidth: 12,
                    backgroundColor: Colors.red.shade100,
                    color: Colors.green,
                  ),
                ),
                Column(
                  children: [
                    Text("${percentage.toStringAsFixed(0)}%", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                    const Text("সফলতা"),
                  ],
                )
              ],
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard("মোট প্রশ্ন", "${widget.totalQuestions}", Colors.blue),
                _buildStatCard("সঠিক উত্তর", "${widget.correctAnswers}", Colors.green),
                _buildStatCard("ভুল উত্তর", "${widget.totalQuestions - widget.correctAnswers}", Colors.red),
              ],
            ),
            const SizedBox(height: 48),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(vertical: 16)),
              onPressed: isSharing ? null : _shareScoreToCommunity,
              icon: isSharing ? const CircularProgressIndicator(color: Colors.white) : const Icon(Icons.share_rounded, color: Colors.white),
              label: const Text("কমিউনিটিতে লাইভ শেয়ার করুন", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}
