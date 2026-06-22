import 'package:flutter/material.dart';
import 'mcq_exam_screen.dart';
import 'cq_exam_screen.dart';
import 'voice_viva_screen.dart';

class JobCategoryScreen extends StatefulWidget {
  const JobCategoryScreen({super.key});

  @override
  State<JobCategoryScreen> createState() => _JobCategoryScreenState();
}

class _JobCategoryScreenState extends State<JobCategoryScreen> {
  String? selectedJob;
  String? selectedSubject;

  final Map<String, List<String>> jobData = {
    "BCS (বিসিএস)": ["বাংলা ভাষা ও সাহিত্য", "ইংরেজি ভাষা ও সাহিত্য", "বাংলাদেশ বিষয়াবলী", "আন্তর্জাতিক বিষয়াবলী", "সাধারণ বিজ্ঞান", "গাণিতিক যুক্তি"],
    "Bank Job (ব্যাংক)": ["Mathematics", "English Focus", "General Knowledge & IT", "Analytical Ability"],
    "Primary Teacher (প্রাইমারি)": ["বাংলা", "গণিত", "ইংরেজি", "সাধারণ জ্ঞান"],
    "NTRCA (শিক্ষক নিবন্ধন)": ["সাধারণ স্কুল বিষয়", "কলেজ নিবন্ধন বিষয়"],
  };

  @override
  Widget build(BuildContext context) {
    final themeColor = const Color(0xFF3730A3);

    return Scaffold(
      appBar: AppBar(
        title: const Text("ক্যাটাগরি ও বিষয় নির্বাচন", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: themeColor,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text("পরীক্ষার ক্যাটাগরি সিলেক্ট করুন:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: selectedJob,
              hint: const Text("চাকরির ধরন বেছে নিন"),
              items: jobData.keys.map((job) => DropdownMenuItem(value: job, child: Text(job))).toList(),
              onChanged: (val) => setState(() {
                selectedJob = val;
                selectedSubject = null;
              }),
              decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            ),
            const SizedBox(height: 24),
            if (selectedJob != null) ...[
              const Text("বিষয় সিলেক্ট করুন:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: selectedSubject,
                hint: const Text("বিষয় বেছে নিন"),
                items: jobData[selectedJob]!.map((sub) => DropdownMenuItem(value: sub, child: Text(sub))).toList(),
                onChanged: (val) => setState(() => selectedSubject = val),
                decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
              ),
            ],
            const SizedBox(height: 30),
            if (selectedJob != null && selectedSubject != null) ...[
              const Divider(height: 40),
              const Text("আপনার এআই ফিচারটি বেছে নিন:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF3730A3))),
              const SizedBox(height: 16),
              _buildFeatureButton(
                context,
                title: "📝 MCQ পরীক্ষা দিন",
                subtitle: "সিলেক্টেড বিষয়ের ওপর এআই জেনারেটেড বহুনির্বাচনী প্রশ্ন",
                color: const Color(0xFF0F766E),
                targetScreen: McqExamScreen(
                  contextText: "এটি ${selectedJob} পরীক্ষার ${selectedSubject} বিষয়ের সিলেবাস ভিত্তিক বিশেষ কন্টেন্ট।",
                  subjectName: selectedSubject!,
                ),
              ),
              const SizedBox(height: 12),
              _buildFeatureButton(
                context,
                title: "✍️ লিখিত (CQ) পরীক্ষা দিন",
                subtitle: "উদ্দীপক ভিত্তিক এআই মূল্যায়ন ও ফিডব্যাক",
                color: const Color(0xFF6D28D9),
                targetScreen: CqExamScreen(
                  contextText: "এটি ${selectedJob} পরীক্ষার ${selectedSubject} বিষয়ের সিলেবাস ভিত্তিক বিশেষ কন্টেন্ট।",
                  subjectName: selectedSubject!,
                ),
              ),
              const SizedBox(height: 12),
              _buildFeatureButton(
                context,
                title: "🎤 লাইভ ভাইভা প্র্যাকটিস",
                subtitle: "বাস্তবধর্মী ধারাবাহিক এআই ফলো-আপ কথোপকথন",
                color: const Color(0xFFC2410C),
                targetScreen: VoiceVivaScreen(
                  contextText: "এটি ${selectedJob} পরীক্ষার ${selectedSubject} বিষয়ের সিলেবাস ভিত্তিক বিশেষ কন্টেন্ট।",
                  subjectName: selectedSubject!,
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureButton(BuildContext context, {required String title, required String subtitle, required Color color, required Widget targetScreen}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: color,
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => targetScreen)),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 20.0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.85))),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
