import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';
import 'subject_detail_screen.dart';

class SubjectListScreen extends StatelessWidget {
  final String categoryId;
  final String categoryName;
  final FirestoreService _firestoreService = FirestoreService();

  SubjectListScreen(this.categoryId, this.categoryName, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(categoryName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF3730A3),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestoreService.getSubjects(categoryId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('কিছু ভুল হয়েছে! আবার চেষ্টা করুন।'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF3730A3)));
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
              final String subjectId = docs[index].id;
              final String subjectName = data['name'] ?? data['title'] ?? 'অজানা বিষয়';
              final String pdfUrl = data['pdfUrl'] ?? '';
              final String extractedText = data['extractedText'] ?? '';

              return ListTile(
                leading: const Icon(Icons.book_outlined, color: Color(0xFF3730A3)),
                title: Text(subjectName, style: const TextStyle(fontWeight: FontWeight.w500)),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SubjectDetailScreen(
                        subjectId: subjectId,
                        subjectName: subjectName,
                        pdfUrl: pdfUrl,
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