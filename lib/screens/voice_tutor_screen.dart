import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../services/ai_service.dart';

class VoiceTutorScreen extends StatefulWidget {
  const VoiceTutorScreen({super.key});

  @override
  State<VoiceTutorScreen> createState() => _VoiceTutorScreenState();
}

class _VoiceTutorScreenState extends State<VoiceTutorScreen> {
  final FlutterTts _flutterTts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();

  bool _isListening = false;
  bool _isThinking = false;
  String _liveWords = "";
  String _aiReply = "বলুন, আমি 'পরীক্ষক' — আপনার AI Voice Tutor। কোনো বিষয়ে প্রশ্ন থাকলে মাইক চেপে বলুন।";

  final List<String> _historyLines = [];

  @override
  void initState() {
    super.initState();
    _flutterTts.setLanguage("bn-BD");
    _flutterTts.setSpeechRate(0.48);
  }

  @override
  void dispose() {
    _flutterTts.stop();
    _speech.stop();
    super.dispose();
  }

  void _toggleListening() async {
    if (_isListening) {
      _speech.stop();
      setState(() => _isListening = false);
      return;
    }

    bool available = await _speech.initialize();
    if (!available) {
      setState(() => _aiReply = "মাইক্রোফোন চালু করা যায়নি। অনুমতি (Permission) চেক করুন।");
      return;
    }

    setState(() {
      _isListening = true;
      _liveWords = "";
    });

    _speech.listen(
      onResult: (val) {
        setState(() => _liveWords = val.recognizedWords);
        if (val.finalResult && val.recognizedWords.trim().isNotEmpty) {
          _isListening = false;
          _speech.stop();
          _sendToAi(val.recognizedWords);
        }
      },
      localeId: "bn_BD",
    );
  }

  void _sendToAi(String userMessage) async {
    setState(() => _isThinking = true);

    final historySnippet = _historyLines.take(6).join(" | ");
    final reply = await AiService.chatWithVoiceTutor(historySnippet, userMessage);

    _historyLines.insert(0, "শিক্ষার্থী: $userMessage");
    _historyLines.insert(0, "টিউটর: $reply");

    setState(() {
      _aiReply = reply;
      _isThinking = false;
    });

    await _flutterTts.speak(reply);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("পরীক্ষক Voice Tutor", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: _toggleListening,
              child: Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (_isListening ? Colors.redAccent : Colors.blueAccent).withValues(alpha: 0.2),
                  boxShadow: [
                    BoxShadow(
                      color: (_isListening ? Colors.redAccent : Colors.blueAccent).withValues(alpha: 0.5),
                      blurRadius: 40,
                    ),
                  ],
                ),
                child: Icon(
                  _isListening ? Icons.mic : Icons.mic_none_rounded,
                  size: 80,
                  color: _isListening ? Colors.redAccent : Colors.blueAccent,
                ),
              ),
            ),
            const SizedBox(height: 30),
            Text(
              _isListening ? "শুনছি..." : (_isThinking ? "ভাবছি..." : "বলতে মাইকে চাপ দিন"),
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            if (_liveWords.isNotEmpty && _isListening)
              Text(
                "আপনি বলছেন: $_liveWords",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.amber, fontSize: 14, fontStyle: FontStyle.italic),
              ),
            const SizedBox(height: 20),
            if (_isThinking)
              const CircularProgressIndicator(color: Colors.blueAccent)
            else
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  _aiReply,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.5),
                ),
              ),
          ],
        ),
      ),
    );
  }
}