import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../services/ai_service.dart';

class VoiceVivaScreen extends StatefulWidget {
  final String contextText;
  final String subjectName;

  const VoiceVivaScreen({super.key, required this.contextText, required this.subjectName});

  @override
  State<VoiceVivaScreen> createState() => _VoiceVivaScreenState();
}

class _VoiceVivaScreenState extends State<VoiceVivaScreen> {
  CameraController? _cameraController;
  final FlutterTts _flutterTts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();
  
  String aiQuestionText = "ভাইভা বোর্ড প্রিপেয়ার হচ্ছে...";
  String userSpokenText = "আপনার উত্তর শোনার জন্য মাইক্রোফোন অন আছে...";

  @override
  void initState() {
    super.initState();
    _initializeCameraAndViva();
  }

  void _initializeCameraAndViva() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        _cameraController = CameraController(cameras.first, ResolutionPreset.high);
        await _cameraController!.initialize();
        if (mounted) setState(() {});
      }
    } catch (e) {
      print("Camera permission or initialization error: $e");
    }
    
    await _flutterTts.setLanguage("bn-BD");
    await _flutterTts.setSpeechRate(0.5);
    _askAiNextQuestion("START_VIVA");
  }

  void _askAiNextQuestion(String userResponse) async {
    setState(() => aiQuestionText = "AI ভাবছে...");
    final nextQuestion = await AiService.fetchVivaConversation(widget.contextText, userResponse);
    
    if (mounted) {
      setState(() {
        aiQuestionText = nextQuestion;
      });
    }

    await _flutterTts.speak(aiQuestionText);
    _startListeningUserAnswer();
  }

  void _startListeningUserAnswer() async {
    bool available = await _speech.initialize();
    if (available) {
      _speech.listen(
        onResult: (val) {
          setState(() {
            userSpokenText = val.recognizedWords;
          });
          if (_speech.isNotListening && userSpokenText.isNotEmpty) {
            _askAiNextQuestion(userSpokenText);
          }
        },
        localeId: "bn_BD",
      );
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _flutterTts.stop();
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: CameraPreview(_cameraController!),
          ),
          Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.black.withOpacity(0.75), borderRadius: BorderRadius.circular(16)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.psychology, color: Colors.amber),
                          SizedBox(width: 8),
                          Text("AI এক্সামিনারের প্রশ্ন:", style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(aiQuestionText, style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.4)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.indigo.withOpacity(0.85), borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [
                      const Icon(Icons.mic, color: Colors.greenAccent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "আপনার উত্তর: $userSpokenText", 
                          style: const TextStyle(color: Colors.white70, fontSize: 13, fontStyle: FontStyle.italic)
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
