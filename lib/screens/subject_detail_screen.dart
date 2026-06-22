import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'mcq_exam_screen.dart';
import 'cq_exam_screen.dart';
import 'voice_viva_screen.dart';

class SubjectDetailScreen extends StatefulWidget {
  final String subjectId;
  final String subjectName;
  final String pdfUrl;
  final String extractedText;

  const SubjectDetailScreen({
    super.key,
    required this.subjectId,
    required this.subjectName,
    required this.pdfUrl,
    required this.extractedText,
  });

  @override
  State<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends State<SubjectDetailScreen> {
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(widget.subjectName, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF3730A3),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 5,
            child: Container(
              margin: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: widget.pdfUrl.isNotEmpty
                  ? SfPdfViewer.network(
                      widget.pdfUrl,
                      key: _pdfViewerKey,
                      canShowScrollHead: true,
                      canShowScrollStatus: true,
                    )
                  : const Center(
                      child: Text("পিডিএফ বই পাওয়া যায়নি!", style: TextStyle(color: Colors.grey)),
                    ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildExamCard(
                    title: "📝 MCQ পরীক্ষা দিন",
                    subtitle: "২০ মিনিটে ১০টি এআই জেনারেটেড বহুনির্বাচনী প্রশ্ন",
                    color: const Color(0xFF0F766E),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => McqExamScreen(
                            contextText: widget.extractedText,
                            subjectName: widget.subjectName,
                          ),
                        ),
                      );
                    },
                  ),
                  _buildExamCard(
                    title: "✍️ লিখিত (CQ) পরীক্ষা দিন",
                    subtitle: "উদ্দীপক ভিত্তিক এআই মূল্যায়ন ও রুব্রিক্স ফিডব্যাক",
                    color: const Color(0xFF6D28D9),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CqExamScreen(
                            contextText: widget.extractedText,
                            subjectName: widget.subjectName,
                          ),
                        ),
                      );
                    },
                  ),
                  _buildExamCard(
                    title: "🎤 ভাইভা প্র্যাকটিস করুন",
                    subtitle: "বাস্তবধর্মী ধারাবাহিক এআই ফলো-আপ কথোপকথন",
                    color: const Color(0xFFC2410C),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => VoiceVivaScreen(
                            contextText: widget.extractedText,
                            subjectName: widget.subjectName,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExamCard({
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: color,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 20.0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.85))),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
