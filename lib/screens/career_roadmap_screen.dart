import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/ai_service.dart';
import '../services/firestore_service.dart';

class CareerRoadmapScreen extends StatefulWidget {
  const CareerRoadmapScreen({super.key});

  @override
  State<CareerRoadmapScreen> createState() => _CareerRoadmapScreenState();
}

class _CareerRoadmapScreenState extends State<CareerRoadmapScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoading = true;
  String _roadmap = "";

  @override
  void initState() {
    super.initState();
    _loadRoadmap();
  }

  void _loadRoadmap() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _roadmap = "ক্যারিয়ার রোডম্যাপ দেখতে অনুগ্রহ করে লগইন করুন।";
        _isLoading = false;
      });
      return;
    }

    try {
      final history = await _firestoreService.fetchAttemptHistoryOnce(user.uid);

      if (history.isEmpty) {
        setState(() {
          _roadmap =
              "আপনার এখনো কোনো পরীক্ষার ইতিহাস নেই। অন্তত একটি পরীক্ষা (MCQ বা Adaptive Exam) সম্পন্ন করুন, "
              "তাহলে AI আপনার পড়াশোনার অবস্থা বিশ্লেষণ করে একটি বাস্তবসম্মত ক্যারিয়ার রোডম্যাপ তৈরি করতে পারবে।";
        });
        return;
      }

      final compactHistory = history
          .map((h) => {
                'subject': h['subject'],
                'category': h['category'],
                'examType': h['examType'],
                'score': h['score'],
                'total': h['total'],
              })
          .toList();

      final roadmap = await AiService.getCareerRoadmap(jsonEncode(compactHistory));
      setState(() => _roadmap = roadmap);
    } catch (e) {
      setState(() => _roadmap = "রোডম্যাপ তৈরি করতে সমস্যা হয়েছে, একটু পরে আবার চেষ্টা করুন।");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: const Text("Career Roadmap"),
        backgroundColor: Colors.indigo,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading
                ? null
                : () {
                    setState(() => _isLoading = true);
                    _loadRoadmap();
                  },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.indigo))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.map, color: Colors.indigo),
                          SizedBox(width: 8),
                          Text("আপনার ব্যক্তিগত রোডম্যাপ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                        ],
                      ),
                      const Divider(height: 24),
                      Text(
                        _roadmap,
                        style: const TextStyle(fontSize: 15, height: 1.7, color: Color(0xFF1E293B)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}