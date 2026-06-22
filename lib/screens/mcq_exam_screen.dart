import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../services/ai_service.dart';
import '../services/firestore_service.dart';

class McqExamScreen extends StatefulWidget {
  final String contextText;
  final String subjectName;
  final String category;

  const McqExamScreen({
    super.key,
    required this.contextText,
    required this.subjectName,
    this.category = "সাধারণ অনুশীলন",
  });

  @override
  State<McqExamScreen> createState() => _McqExamScreenState();
}

class _McqExamScreenState extends State<McqExamScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  bool isLoading = true;
  List<Map<String, dynamic>> questions = [];
  Map<int, int> selectedAnswers = {};
  bool isSubmitted = false;
  bool isShared = false;

  @override
  void initState() {
    super.initState();
    _loadMcqQuestions();
  }

  void _loadMcqQuestions() async {
    final data = await AiService.generateMcq(widget.contextText, widget.subjectName);
    setState(() {
      questions = data;
      isLoading = false;
    });
  }

  int _calculateCorrectAnswers() {
    int score = 0;
    for (int i = 0; i < questions.length; i++) {
      if (selectedAnswers[i] == questions[i]["answerIndex"]) {
        score++;
      }
    }
    return score;
  }

  void _shareToLeaderboard() async {
    setState(() => isShared = true);
    final prefs = await SharedPreferences.getInstance();
    String userName = prefs.getString("user_name") ?? "পরীক্ষার্থী";
    String todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    int correct = _calculateCorrectAnswers();

    // ১. লিডারবোর্ডে স্কোর শেয়ার (আগের মতোই)
    await FirebaseFirestore.instance.collection('leaderboard').add({
      'name': userName,
      'score': correct,
      'total': questions.length,
      'subject': widget.subjectName,
      'date': todayStr,
      'timestamp': FieldValue.serverTimestamp(),
    });

    int currentXp = prefs.getInt("total_xp") ?? 0;
    await prefs.setInt("total_xp", currentXp + correct);

    // ২. AI Analysis ও Career Roadmap এর জন্য attempts কালেকশনে সংরক্ষণ
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await _firestoreService.saveAttempt(
        userId: user.uid,
        examType: "mcq",
        category: widget.category,
        subject: widget.subjectName,
        score: correct,
        total: questions.length,
      );
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("🚀 সফলভাবে আপনার স্কোর লিডারবোর্ডে লাইভ শেয়ার করা হয়েছে!"))
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = const Color(0xFF3730A3);

    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.subjectName} (MCQ)", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: themeColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color(0xFF3730A3)),
                  SizedBox(height: 16),
                  Text("AI প্রশ্ন তৈরি করছে, একটু অপেক্ষা করুন...", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: questions.length + 1,
              itemBuilder: (context, index) {
                if (index == questions.length) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isSubmitted ? Colors.green : themeColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        if (!isSubmitted) {
                          setState(() => isSubmitted = true);
                        } else if (!isShared) {
                          _shareToLeaderboard();
                        }
                      },
                      child: Text(
                        isSubmitted ? "লিডারবোর্ডে স্কোর শেয়ার করুন" : "পরীক্ষা সাবমিট করুন",
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                }

                final item = questions[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("${index + 1}. ${item["question"]}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        ...List.generate((item["options"] as List).length, (i) {
                          Color? tileColor;
                          if (isSubmitted) {
                            if (i == item["answerIndex"]) {
                              tileColor = Colors.green.shade100;
                            } else if (selectedAnswers[index] == i) {
                              tileColor = Colors.red.shade100;
                            }
                          }

                          return Container(
                            margin: const EdgeInsets.only(bottom: 4),
                            decoration: BoxDecoration(color: tileColor, borderRadius: BorderRadius.circular(8)),
                            child: RadioListTile<int>(
                              title: Text(item["options"][i]),
                              value: i,
                              groupValue: selectedAnswers[index],
                              activeColor: themeColor,
                              onChanged: isSubmitted ? null : (val) {
                                setState(() => selectedAnswers[index] = val!);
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