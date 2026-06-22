import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/ai_service.dart';
import '../services/firestore_service.dart';

class AdaptiveExamScreen extends StatefulWidget {
  const AdaptiveExamScreen({super.key});

  @override
  State<AdaptiveExamScreen> createState() => _AdaptiveExamScreenState();
}

class _AdaptiveExamScreenState extends State<AdaptiveExamScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoading = true;
  bool _isSubmitted = false;
  bool _isSaving = false;
  List<Map<String, dynamic>> _questions = [];
  final Map<int, int> _selectedAnswers = {};
  String _pickedSubjectsLabel = "";

  @override
  void initState() {
    super.initState();
    _buildAdaptiveExam();
  }

  void _buildAdaptiveExam() async {
    setState(() => _isLoading = true);
    try {
      final allSubjects = await _firestoreService.fetchAllSubjects();

      if (allSubjects.isEmpty) {
        setState(() {
          _questions = _fallbackQuestions();
          _pickedSubjectsLabel = "নমুনা বিষয়সমূহ";
          _isLoading = false;
        });
        return;
      }

      allSubjects.shuffle(Random());
      final pickedSubjects = allSubjects.take(4).toList();
      _pickedSubjectsLabel = pickedSubjects.map((s) => s['name'] ?? s['title'] ?? '').join(", ");

      final subjectNames = pickedSubjects.map((s) => (s['name'] ?? s['title'] ?? 'বিষয়').toString()).toList();
      final combinedContext =
          "নিচের বিষয়গুলো থেকে মিশ্রিতভাবে প্রশ্ন বানাও, প্রতিটি বিষয় থেকে প্রায় সমান সংখ্যক প্রশ্ন রাখবে: ${subjectNames.join(', ')}।";

      final data = await AiService.generateMcq(combinedContext, "Adaptive Mixed Exam");

      setState(() {
        _questions = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _questions = _fallbackQuestions();
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> _fallbackQuestions() {
    return [
      {
        "question": "বাংলাদেশের জাতীয় সংসদের সদস্য সংখ্যা কত?",
        "options": ["৩০০", "৩৫০", "৩৪৫", "৩২৫"],
        "answerIndex": 0,
      },
      {
        "question": "১ + ১ × ২ = ?",
        "options": ["২", "৩", "৪", "৫"],
        "answerIndex": 1,
      },
    ];
  }

  int _calculateScore() {
    int score = 0;
    for (int i = 0; i < _questions.length; i++) {
      if (_selectedAnswers[i] == _questions[i]["answerIndex"]) score++;
    }
    return score;
  }

  void _submitExam() async {
    setState(() => _isSubmitted = true);
  }

  void _saveResultToProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("ফলাফল সংরক্ষণ করতে লগইন করা আবশ্যক।")),
      );
      return;
    }

    setState(() => _isSaving = true);
    final score = _calculateScore();

    await _firestoreService.saveAttempt(
      userId: user.uid,
      examType: "adaptive",
      category: "Adaptive Mixed Exam",
      subject: _pickedSubjectsLabel,
      score: score,
      total: _questions.length,
    );

    if (mounted) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ ফলাফল আপনার প্রোফাইলে যুক্ত করা হয়েছে!")),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = const Color(0xFF6D28D9);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Adaptive Exam", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: themeColor,
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color(0xFF6D28D9)),
                  SizedBox(height: 16),
                  Text("সব ক্যাটাগরি থেকে মিশ্রিত প্রশ্ন তৈরি হচ্ছে...", style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _questions.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      "বিষয়সমূহ: $_pickedSubjectsLabel",
                      style: const TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
                    ),
                  );
                }
                final qIndex = index - 1;

                if (qIndex == _questions.length) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isSubmitted ? Colors.green : themeColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _isSaving
                          ? null
                          : () {
                              if (!_isSubmitted) {
                                _submitExam();
                              } else {
                                _saveResultToProfile();
                              }
                            },
                      child: _isSaving
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              _isSubmitted
                                  ? "ফলাফল প্রোফাইলে সংরক্ষণ করুন (স্কোর: ${_calculateScore()}/${_questions.length})"
                                  : "পরীক্ষা সাবমিট করুন",
                              style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                    ),
                  );
                }

                final item = _questions[qIndex];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("${qIndex + 1}. ${item["question"]}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        ...List.generate((item["options"] as List).length, (i) {
                          Color? tileColor;
                          if (_isSubmitted) {
                            if (i == item["answerIndex"]) {
                              tileColor = Colors.green.shade100;
                            } else if (_selectedAnswers[qIndex] == i) {
                              tileColor = Colors.red.shade100;
                            }
                          }
                          return Container(
                            margin: const EdgeInsets.only(bottom: 4),
                            decoration: BoxDecoration(color: tileColor, borderRadius: BorderRadius.circular(8)),
                            child: RadioListTile<int>(
                              title: Text(item["options"][i]),
                              value: i,
                              groupValue: _selectedAnswers[qIndex],
                              activeColor: themeColor,
                              onChanged: _isSubmitted
                                  ? null
                                  : (val) {
                                      setState(() => _selectedAnswers[qIndex] = val!);
                                    },
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}