import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

// স্ক্রিনগুলোর ইম্পোর্ট
import 'screens/auth_screen.dart';
import 'screens/job_exam_home.dart';
import 'screens/profile_screen.dart';
import 'screens/leaderboard_screen.dart';

// VIP স্ক্রিনগুলোর ইম্পোর্ট
import 'screens/skill_gap_analysis_screen.dart';
import 'screens/quiz_battle_screen.dart';
import 'screens/career_roadmap_screen.dart';
import 'screens/voice_tutor_screen.dart';
import 'screens/adaptive_exam_screen.dart';
import 'screens/smart_notes_screen.dart';
import 'screens/certificate_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Firebase init error: $e");
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'স্মার্ট পরীক্ষক',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3730A3)),
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasData) {
            return const MainNavigationScreen();
          }
          return const AuthScreen();
        },
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const JobExamHome(),
    const VipFeaturesDashboard(),
    const ProfileScreen(),
    const LeaderboardScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFF3730A3),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_turned_in_rounded),
            label: 'Job Exam',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.psychology_rounded, color: Colors.amber),
            label: 'VIP AI',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.leaderboard_rounded),
            label: 'Leaderboard',
          ),
        ],
      ),
    );
  }
}

class VipFeaturesDashboard extends StatelessWidget {
  const VipFeaturesDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> vipFeatures = [
      {"title": "AI Analysis", "icon": Icons.analytics, "color": Colors.indigo, "screen": const SkillGapAnalysisScreen()},
      {"title": "1v1 Battle", "icon": Icons.bolt, "color": Colors.pinkAccent, "screen": const QuizBattleScreen()},
      {"title": "Career Roadmap", "icon": Icons.map, "color": Colors.teal, "screen": const CareerRoadmapScreen()},
      {"title": "AI Voice Tutor", "icon": Icons.mic, "color": Colors.blueAccent, "screen": const VoiceTutorScreen()},
      {"title": "Adaptive Exam", "icon": Icons.psychology, "color": Colors.deepPurple, "screen": const AdaptiveExamScreen()},
      {"title": "Cheat-Sheet", "icon": Icons.description, "color": Colors.orange, "screen": const SmartNotesScreen()},
      {"title": "Certificate", "icon": Icons.workspace_premium, "color": Colors.amber, "screen": const CertificateScreen()},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("🔥 Smart Prep Lab", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: const Color(0xFF1E1B4B),
        elevation: 0,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 1.1,
        ),
        itemCount: vipFeatures.length,
        itemBuilder: (context, index) {
          final feature = vipFeatures[index];
          return InkWell(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => feature["screen"]));
            },
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              color: Colors.white,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: [Colors.white, (feature["color"] as Color).withValues(alpha: 0.05)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: (feature["color"] as Color).withValues(alpha: 0.15),
                      child: Icon(feature["icon"], color: feature["color"], size: 28),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      feature["title"],
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B)),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}