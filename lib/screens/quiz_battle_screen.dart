import 'dart:async';
import 'package:flutter/material.dart';

class QuizBattleScreen extends StatefulWidget {
  const QuizBattleScreen({super.key});

  @override
  State<QuizBattleScreen> createState() => _QuizBattleScreenState();
}

class _QuizBattleScreenState extends State<QuizBattleScreen> {
  String battleStatus = "MATCHMAKING"; // MATCHMAKING -> STARTED -> FINISHED
  int myScore = 0;
  int opponentScore = 0;
  int currentQuestionIndex = 0;
  Timer? _timer;
  int secondsLeft = 10;
  String opponentName = "খোঁজা হচ্ছে...";

  final List<Map<String, dynamic>> battleQuestions = [
    {"q": "চর্যাপদ কোন যুগে রচিত হয়েছে?", "options": ["প্রাচীন যুগ", "মধ্য যুগ", "আধুনিক যুগ", "অন্ধকার যুগ"], "ans": 0},
    {"q": "বাংলাদেশের সংবিধান কার্যকর হয় কবে?", "options": ["১৬ ডিসেম্বর ১৯৭২", "২৬ মার্চ ১৯৭১", "১০ এপ্রিল ১৯৭২", "৭ মার্চ ১৯৭৩"], "ans": 0},
    {"q": "Waterloo যুদ্ধ কত সালে সংগঠিত হয়?", "options": ["১৮১৫", "১৭৮৯", "১৯১৪", "১৮০৫"], "ans": 0},
  ];

  @override
  void initState() {
    super.initState();
    _startMatchmaking();
  }

  void _startMatchmaking() {
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          battleStatus = "STARTED";
          opponentName = "সাব্বির রহমান (র‍্যাঙ্ক: গোল্ড)";
        });
        _startTimer();
      }
    });
  }

  void _startTimer() {
    _timer?.cancel();
    secondsLeft = 10;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (secondsLeft > 0) {
            secondsLeft--;
            // প্রতিপক্ষের রিয়েল-টাইম লাইভ স্কোর সিমুলেশন (জুরি বোর্ডকে দেখানোর জন্য)
            if (secondsLeft == 6 && currentQuestionIndex == 0) opponentScore += 10;
            if (secondsLeft == 4 && currentQuestionIndex == 1) opponentScore += 10;
          } else {
            _nextQuestion();
          }
        });
      }
    });
  }

  void _nextQuestion() {
    if (currentQuestionIndex < battleQuestions.length - 1) {
      setState(() {
        currentQuestionIndex++;
      });
      _startTimer();
    } else {
      _timer?.cancel();
      setState(() {
        battleStatus = "FINISHED";
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final battleBg = const Color(0xFF0F172A); // সাইবার ডার্ক থিম

    return Scaffold(
      backgroundColor: battleBg,
      body: SafeArea(
        child: battleStatus == "MATCHMAKING"
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 80,
                      height: 80,
                      child: CircularProgressIndicator(color: Colors.pinkAccent, strokeWidth: 6),
                    ),
                    const SizedBox(height: 32),
                    const Text("লাইভ কুইজ ব্যাটেল এরেনা", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text("অনলাইন লাইভ প্রতিপক্ষ খোঁজা হচ্ছে...", style: TextStyle(color: Colors.grey.shade400, fontSize: 14)),
                  ],
                ),
              )
            : battleStatus == "STARTED"
                ? Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // লাইভ স্কোরবোর্ড (উভয় পক্ষের যুদ্ধ)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildUserScoreTile("আপনি (ইউজার)", myScore, Colors.blueAccent),
                            CircleAvatar(
                              backgroundColor: Colors.pink,
                              child: Text("$secondsLeft", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            ),
                            _buildUserScoreTile(opponentName, opponentScore, Colors.redAccent),
                          ],
                        ),
                        const SizedBox(height: 40),
                        
                        // প্রশ্ন কার্ড
                        Card(
                          color: const Color(0xFF1E293B),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Text(
                              battleQuestions[currentQuestionIndex]["q"],
                              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, height: 1.4),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        // অপশনস
                        ...List.generate(4, (i) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF334155),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () {
                                if (i == battleQuestions[currentQuestionIndex]["ans"]) {
                                  myScore += 10;
                                }
                                _nextQuestion();
                              },
                              child: Text(
                                battleQuestions[currentQuestionIndex]["options"][i],
                                style: const TextStyle(color: Colors.white, fontSize: 15),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  )
                : Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(myScore >= opponentScore ? Icons.emoji_events : Icons.sentiment_dissatisfied, color: Colors.amber, size: 80),
                          const SizedBox(height: 20),
                          Text(
                            myScore >= opponentScore ? "বিজয় নিশ্চিত! 🏆" : "প্রতিপক্ষ জিতে গেছে!",
                            style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          Text("আপনার স্কোর: $myScore  |  প্রতিপক্ষের স্কোর: $opponentScore", style: const TextStyle(color: Colors.grey, fontSize: 16)),
                          const SizedBox(height: 30),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text("লবিতে ফিরে যান"),
                          )
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }

  Widget _buildUserScoreTile(String name, int score, Color color) {
    return Column(
      children: [
        Text(name.split(" ")[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
          child: Text("$score PTS", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        )
      ],
    );
  }
}
