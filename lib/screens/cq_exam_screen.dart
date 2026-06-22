import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/ai_service.dart';

class CqExamScreen extends StatefulWidget {
  final String contextText;
  final String subjectName;

  const CqExamScreen({super.key, required this.contextText, required this.subjectName});

  @override
  State<CqExamScreen> createState() => _CqExamScreenState();
}

class _CqExamScreenState extends State<CqExamScreen> {
  bool isLoading = true;
  String generatedQuestion = "";
  final TextEditingController _answerController = TextEditingController();
  File? _uploadedImage;
  bool isEvaluating = false;
  String evaluationResult = "";

  @override
  void initState() {
    super.initState();
    _generateCqQuestion();
  }

  void _generateCqQuestion() async {
    final question = await AiService.generateCq(widget.contextText, widget.subjectName);
    setState(() {
      generatedQuestion = question;
      isLoading = false;
    });
  }

  void _pickAnswerImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 80);
    if (image != null) {
      setState(() => _uploadedImage = File(image.path));
    }
  }

  void _submitCq() async {
    setState(() => isEvaluating = true);
    
    // এআই ভিশন মূল্যায়নের জন্য ইমেজ এবং টেক্সট ডেটা এআই সার্ভিসে পাঠানো হচ্ছে
    final result = await AiService.evaluateCqResponse(
      question: generatedQuestion,
      textAnswer: _answerController.text,
      imageFile: _uploadedImage,
    );

    setState(() {
      evaluationResult = result;
      isEvaluating = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = const Color(0xFF3730A3);

    return Scaffold(
      appBar: AppBar(title: Text("${widget.subjectName} (লিখিত)")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    color: Colors.amber.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(generatedQuestion, style: const TextStyle(fontSize: 15, height: 1.5, fontWeight: FontWeight.w500)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _answerController,
                    maxLines: 6,
                    decoration: const InputDecoration(
                      hintText: "আপনার উত্তর এখানে লিখুন অথবা নিচে খাতার ছবি আপলোড করুন...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _pickAnswerImage,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text("খাতার ছবি তুলুন (ক্যামেরা)"),
                  ),
                  if (_uploadedImage != null) ...[
                    const SizedBox(height: 12),
                    Image.file(_uploadedImage!, height: 150, fit: BoxFit.cover),
                  ],
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: themeColor, padding: const EdgeInsets.symmetric(vertical: 14)),
                    onPressed: isEvaluating ? null : _submitCq,
                    child: isEvaluating 
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("AI খাতা মূল্যায়ন শুরু করুক", style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                  if (evaluationResult.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(12)),
                      child: Text(evaluationResult, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    )
                  ]
                ],
              ),
            ),
    );
  }
}
