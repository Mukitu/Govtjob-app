import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/ai_service.dart';
import '../services/firestore_service.dart';

class SkillGapAnalysisScreen extends StatefulWidget {
  const SkillGapAnalysisScreen({super.key});

  @override
  State<SkillGapAnalysisScreen> createState() => _SkillGapAnalysisScreenState();
}

class _SkillGapAnalysisScreenState extends State<SkillGapAnalysisScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoading = true;
  String _report = "";
  int _totalAttempts = 0;

  @override
  void initState() {
    super.initState();
    _loadAnalysis();
  }

  void _loadAnalysis() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _report = "বিশ্লেষণ দেখতে অনুগ্রহ করে লগইন করুন।";
        _isLoading = false;
      });
      return;
    }

    try {
      final history = await _firestoreService.fetchAttemptHistoryOnce(user.uid);

      if (history.isEmpty) {
        setState(() {
          _report = "আপনি এখনো কোনো MCQ বা Adaptive পরীক্ষা সম্পন্ন করেননি। অন্তত একটি পরীক্ষা সম্পন্ন করুন, তাহলে AI আপনার দুর্বলতা ও শক্তিশালী জায়গাগুলো বিশ্লেষণ করে দেখাতে পারবে।";
          _isLoading = false;
          _totalAttempts = 0;
        });
        return;
      }

      final scoreBasedData = history.where((h) => h['examType'] == 'mcq' || h['examType'] == 'adaptive').toList();
      final summaryOnlyCount = history.where((h) => h['examType'] == 'cq' || h['examType'] == 'viva').length;

      final compactHistory = scoreBasedData.map((h) => {
            'subject': h['subject'],
            'category': h['category'],
            'score': h['score'],
            'total': h['total'],
          }).toList();

      final historyJson = jsonEncode({
        'mcqAndAdaptiveAttempts': compactHistory,
        'cqAndVivaCompletedCount': summaryOnlyCount,
      });

      final report = await AiService.getPerformanceReport(historyJson);

      setState(() {
        _report = report;
        _totalAttempts = history.length;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _report = "রিপোর্ট তৈরি করতে সমস্যা হয়েছে, একটু পরে আবার চেষ্টা করুন।";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("AI Analysis", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white70),
            onPressed: _isLoading
                ? null
                : () {
                    setState(() => _isLoading = true);
                    _loadAnalysis();
                  },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : Padding(
              padding: const EdgeInsets.all(20.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "আপনার পারফরম্যান্স রিপোর্ট (AI Insights)",
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "মোট $_totalAttempts টি পরীক্ষার ডেটার ভিত্তিতে তৈরি",
                      style: const TextStyle(color: Colors.white38, fontSize: 12),
                    ),
                    const SizedBox(height: 20),
                    Card(
                      color: const Color(0xFF1E293B),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          _report,
                          style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.6),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}