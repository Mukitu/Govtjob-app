import 'package:flutter/material.dart';

class McqResultScreen extends StatelessWidget {
  final List<Map<String, dynamic>> questions;
  final List<int?> userAnswers;
  const McqResultScreen({Key? key, required this.questions, required this.userAnswers}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    int score = 0;
    for (int i = 0; i < questions.length; i++) {
      if (userAnswers[i] == questions[i]['answerIndex']) score++;
    }
    return Scaffold(
      appBar: AppBar(title: const Text("ফলাফল পর্যালোচনা"), backgroundColor: Colors.teal),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text("স্কোর: $score / ${questions.length}", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.teal)),
            const Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: questions.length,
                itemBuilder: (context, index) {
                  final q = questions[index];
                  final isCorrect = userAnswers[index] == q['answerIndex'];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("প্রশ্ন ${index + 1}: ${q['question']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text("আপনার উত্তর: ${userAnswers[index] != null ? q['options'][userAnswers[index]!] : 'উত্তর দেননি'}", style: TextStyle(color: isCorrect ? Colors.green : Colors.red)),
                          Text("সঠিক উত্তর: ${q['options'][q['answerIndex']]}", style: const TextStyle(color: Colors.green)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
