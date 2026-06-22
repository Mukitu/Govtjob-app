import 'package:flutter/material.dart';
import '../services/ai_service.dart';

class AiExamScreen extends StatefulWidget {
  final String jobCategory;
  final String subjectName;

  const AiExamScreen({
    super.key, 
    required this.jobCategory, 
    required this.subjectName
  });

  @override
  State<AiExamScreen> createState() => _AiExamScreenState();
}

class _AiExamScreenState extends State<AiExamScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _questions = [];
  final Map<int, int> _selectedAnswers = {};

  @override
  void initState() {
    super.initState();
    _fetchAiQuestions();
  }

  void _fetchAiQuestions() async {
    setState(() => _isLoading = true);
    try {
      // AiService.generateQuestions স্ট্যাটিক মেথড, তাই ক্লাস দিয়েই কল করতে হবে, instance দিয়ে নয়
      final data = await AiService.generateQuestions(widget.jobCategory, widget.subjectName);
      setState(() {
        _questions = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _questions = [
          {
            "question": "বাংলা ভাষার আদি নিদর্শনের নাম কি?",
            "options": ["চর্যাপদ", "শ্রীকৃষ্ণকীর্তন", "মৈমনসিংহ গীতিকা", "পদ্মাবতী"],
            "answerIndex": 0
          },
          {
            "question": "কোনটি রবীন্দ্রনাথ ঠাকুরের রচিত নাটক?",
            "options": ["রক্তকরবী", "ছায়ানট", "অগ্নিবীণা", "কবর"],
            "answerIndex": 0
          }
        ];
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text("${widget.subjectName} (AI Exam)"),
        backgroundColor: const Color(0xFF3730A3),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3730A3))),
                  SizedBox(height: 16),
                  Text("এআই প্রশ্ন তৈরি করছে, একটু অপেক্ষা করুন...", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _questions.length,
              itemBuilder: (context, qIndex) {
                final q = _questions[qIndex];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${qIndex + 1}. ${q['question']}",
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                        ),
                        const SizedBox(height: 12),
                        ...List.generate((q['options'] as List).length, (oIndex) {
                          return RadioListTile<int>(
                            title: Text(q['options'][oIndex]),
                            value: oIndex,
                            groupValue: _selectedAnswers[qIndex],
                            activeColor: const Color(0xFF3730A3),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _selectedAnswers[qIndex] = val;
                                });
                              }
                            },
                          );
                        }),
                      ],
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: _isLoading 
          ? null 
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("পরীক্ষা সফলভাবে সাবমিট হয়েছে!")),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3730A3),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("পরীক্ষা সাবমিট করুন", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
    );
  }
}