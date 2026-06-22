import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/ai_service.dart';
import '../services/firestore_service.dart';

class SmartNotesScreen extends StatelessWidget {
  const SmartNotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Smart Cheat-Sheet", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('examCategories').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('কিছু ভুল হয়েছে! আবার চেষ্টা করুন।'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.teal));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('কোনো ক্যাটাগরি পাওয়া যায়নি।'));
          }

          final docs = snapshot.data!.docs;

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.05,
            ),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final categoryId = docs[index].id;
              final categoryName = data['name'] ?? 'অজানা ক্যাটাগরি';

              return Card(
                color: Colors.teal.shade50,
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(15),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => _CheatSheetSubjectListScreen(
                          categoryId: categoryId,
                          categoryName: categoryName,
                        ),
                      ),
                    );
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.menu_book_rounded, size: 50, color: Colors.teal),
                      const SizedBox(height: 10),
                      Text(categoryName, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _CheatSheetSubjectListScreen extends StatelessWidget {
  final String categoryId;
  final String categoryName;
  final FirestoreService _firestoreService = FirestoreService();

  _CheatSheetSubjectListScreen({required this.categoryId, required this.categoryName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(categoryName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestoreService.getSubjects(categoryId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('কিছু ভুল হয়েছে! আবার চেষ্টা করুন।'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.teal));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('এই ক্যাটাগরিতে এখনো কোনো বিষয় যুক্ত করা হয়নি।'));
          }

          final docs = snapshot.data!.docs;

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final subjectId = docs[index].id;
              final subjectName = data['name'] ?? data['title'] ?? 'অজানা বিষয়';
              final extractedText = data['extractedText'] ?? '';

              return ListTile(
                leading: const Icon(Icons.picture_as_pdf, color: Colors.teal),
                title: Text(subjectName, style: const TextStyle(fontWeight: FontWeight.w500)),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => _CheatSheetViewerScreen(
                        subjectId: subjectId,
                        subjectName: subjectName,
                        extractedText: extractedText,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _CheatSheetViewerScreen extends StatefulWidget {
  final String subjectId;
  final String subjectName;
  final String extractedText;

  const _CheatSheetViewerScreen({
    required this.subjectId,
    required this.subjectName,
    required this.extractedText,
  });

  @override
  State<_CheatSheetViewerScreen> createState() => _CheatSheetViewerScreenState();
}

class _CheatSheetViewerScreenState extends State<_CheatSheetViewerScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoading = true;
  String _content = "";

  @override
  void initState() {
    super.initState();
    _loadOrGenerate();
  }

  void _loadOrGenerate() async {
    try {
      final cached = await _firestoreService.getCheatSheet(widget.subjectId);
      if (cached != null && cached.trim().isNotEmpty) {
        setState(() {
          _content = cached;
          _isLoading = false;
        });
        return;
      }

      final sourceText = widget.extractedText.trim().isNotEmpty
          ? widget.extractedText
          : "এই বিষয়ের উপর প্রতিযোগিতামূলক চাকরির পরীক্ষার জন্য প্রয়োজনীয় গুরুত্বপূর্ণ সাধারণ জ্ঞান";

      final generated = await AiService.generateCheatSheet(widget.subjectName, sourceText);
      await _firestoreService.saveCheatSheet(widget.subjectId, widget.subjectName, generated);

      setState(() {
        _content = generated;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _content = "চিট-শিট তৈরি করতে সমস্যা হয়েছে, একটু পরে আবার চেষ্টা করুন।";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.subjectName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal,
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.teal),
                  SizedBox(height: 16),
                  Text("AI আপনার বই তৈরি করছে, একটু অপেক্ষা করুন...", style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Card(
                color: Colors.teal.shade50,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text(
                    _content,
                    style: const TextStyle(fontSize: 15, height: 1.7, color: Color(0xFF1E293B)),
                  ),
                ),
              ),
            ),
    );
  }
}