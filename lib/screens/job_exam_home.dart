import 'package:flutter/material.dart';
import 'mcq_exam_screen.dart';
import 'cq_exam_screen.dart';
import 'voice_viva_screen.dart';

class JobExamHome extends StatefulWidget {
  const JobExamHome({super.key});

  @override
  State<JobExamHome> createState() => _JobExamHomeState();
}

class _JobExamHomeState extends State<JobExamHome> {
  final Map<String, List<String>> jobSubjects = {
    "BCS প্রিলিমিনারি": [
      "বাংলা ভাষা ও সাহিত্য",
      "English Language & Literature",
      "বাংলাদেশ বিষয়াবলী",
      "আন্তর্জাতিক বিষয়াবলী",
      "ভূগোল, পরিবেশ ও দুর্যোগ ব্যবস্থাপনা",
      "সাধারণ বিজ্ঞান",
      "কম্পিউটার ও তথ্যপ্রযুক্তি",
      "গাণিতিক যুক্তি ও মানসিক দক্ষতা",
      "নৈতিকতা, মূল্যবোধ ও সুশাসন"
    ],
    "ব্যাংক জবস": [
      "English Focus (Vocabulary & Grammar)",
      "Quantitative Aptitude (Math)",
      "Analytical Ability & Puzzles",
      "Banking & Financial Awareness",
      "ICT & Computer Networks",
      "বাংলা ব্যাকরণ ও সাহিত্য"
    ],
    "প্রাইমারি শিক্ষক": [
      "বাংলা (ব্যাকরণ ও সাহিত্য)",
      "ইংরেজি (Grammar & Literature)",
      "গণিত (পাটিগণিত, বীজগণিত ও জ্যামিতি)",
      "সাধারণ জ্ঞান (বাংলাদেশ ও আন্তর্জাতিক)",
      "দৈনন্দিন বিজ্ঞান ও আইসিটি"
    ],
    "কলেজ নিবন্ধন": [
      "স্কুল পর্যায়: বাংলা ও ইংরেজি",
      "স্কুল পর্যায়: গণিত ও সাধারণ জ্ঞান",
      "কলেজ পর্যায়: আবশ্যিক বিষয়সমূহ",
      "ঐচ্ছিক বিষয় (Subject Specific Test)"
    ],
  };

  final Map<String, Map<String, dynamic>> categoryStyles = {
    "BCS প্রিলিমিনারি": {"icon": Icons.gavel_rounded, "color": Colors.orange},
    "ব্যাংক জবস": {"icon": Icons.account_balance_rounded, "color": Colors.teal},
    "প্রাইমারি শিক্ষক": {"icon": Icons.school_rounded, "color": Colors.blue},
    "কলেজ নিবন্ধন": {"icon": Icons.menu_book_rounded, "color": Colors.purple},
  };

  void _startExamWorkflow(BuildContext context, String category, String subject) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(category, style: TextStyle(fontSize: 14, color: Colors.grey.shade600, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(subject, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            const Text("পরীক্ষার ধরণ নির্বাচন করুন", textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w500)),
            const SizedBox(height: 16),

            Card(
              elevation: 0,
              color: Colors.indigo.shade50,
              child: ListTile(
                leading: const Icon(Icons.quiz_rounded, color: Color(0xFF3730A3)),
                title: const Text("MCQ পরীক্ষা", style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text("AI স্বয়ংক্রিয়ভাবে মাল্টিপল চয়েস প্রশ্ন তৈরি করবে"),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => McqExamScreen(
                    contextText: "Provide high quality competitive job exam multiple choice questions on the topic: $category - $subject.",
                    subjectName: subject,
                    category: category,
                  )));
                },
              ),
            ),
            const SizedBox(height: 8),

            Card(
              elevation: 0,
              color: Colors.indigo.shade50,
              child: ListTile(
                leading: const Icon(Icons.border_color_rounded, color: Color(0xFF3730A3)),
                title: const Text("সৃজনশীল / লিখিত পরীক্ষা (CQ)", style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text("উদ্দীপক ও ব্যাখ্যামূলক লিখিত প্রশ্ন সমাধান"),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => CqExamScreen(
                    contextText: "Generate standard written/creative subjective layout for $category with special focus on $subject.",
                    subjectName: subject
                  )));
                },
              ),
            ),
            const SizedBox(height: 8),

            Card(
              elevation: 0,
              color: Colors.indigo.shade50,
              child: ListTile(
                leading: const Icon(Icons.mic_rounded, color: Color(0xFF3730A3)),
                title: const Text("লাইভ এআই ভাইভা বোর্ড", style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text("AI এক্সামিনারের সাথে সরাসরি ভয়েস ইন্টারভিউ"),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => VoiceVivaScreen(
                    contextText: "Act as an expert viva board member interviewing for $category focusing heavily on $subject knowledge.",
                    subjectName: subject
                  )));
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showSubjectDialog(String category) {
    final subjects = jobSubjects[category] ?? [];
    final style = categoryStyles[category] ?? {"icon": Icons.help, "color": Colors.grey};

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(style["icon"], color: style["color"]),
            const SizedBox(width: 10),
            Expanded(child: Text("$category এর বিষয়সমূহ", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: subjects.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) => ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              title: Text(subjects[i], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              leading: const Icon(Icons.book_outlined, color: Color(0xFF3730A3), size: 20),
              trailing: const Icon(Icons.chevron_right, color: Colors.grey),
              onTap: () {
                Navigator.pop(context);
                _startExamWorkflow(context, category, subjects[i]);
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text("জব এক্সাম ড্যাশবোর্ড", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF3730A3),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("পরীক্ষা জোন নির্বাচন করুন", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 4),
            const Text("যে কোনো ক্যাটাগরির ভেতর নির্দিষ্ট বিষয় সিলেক্ট করে পরীক্ষা শুরু করুন।", style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 16),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 1.15
              ),
              itemCount: jobSubjects.keys.length,
              itemBuilder: (context, index) {
                final categoryName = jobSubjects.keys.elementAt(index);
                final style = categoryStyles[categoryName] ?? {"icon": Icons.help, "color": Colors.grey};

                return Card(
                  elevation: 2,
                  shadowColor: Colors.black12,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _showSubjectDialog(categoryName),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: (style['color'] as Color).withValues(alpha: 0.1),
                          child: Icon(style['icon'], color: style['color'], size: 26)
                        ),
                        const SizedBox(height: 12),
                        Text(
                          categoryName,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black),
                          textAlign: TextAlign.center
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "${jobSubjects[categoryName]!.length} টি বিষয়",
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade600)
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}