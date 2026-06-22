import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';
import 'subject_list_screen.dart';

class ExamCategoryScreen extends StatelessWidget {
  final FirestoreService _firestoreService = FirestoreService();

  ExamCategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('পরীক্ষক (Porikkhok)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF3730A3),
        centerTitle: true,
      ),
      body: Container(
        color: Colors.grey[50],
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _firestoreService.getExamCategories() as Stream<QuerySnapshot<Map<String, dynamic>>>?,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('কিছু ভুল হয়েছে! আবার চেষ্টা করুন।'));
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Color(0xFF3730A3)));
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(child: Text('কোনো ক্যাটাগরি পাওয়া যায়নি।'));
            }

            final docs = snapshot.data!.docs;

            return GridView.builder(
              padding: const EdgeInsets.all(16.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.1,
              ),
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final data = docs[index].data();
                final String id = docs[index].id;
                final String name = data['name'] ?? 'অজানা ক্যাটাগরি';

                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  color: Colors.white,
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          // এখানে নামধারী আর্গুমেন্টের বদলে পজিশনাল আর্গুমেন্ট দেওয়া হলো এরর দূর করতে
                          builder: (context) => SubjectListScreen(id, name),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircleAvatar(
                            backgroundColor: Color(0xFFE0E7FF),
                            radius: 28,
                            child: Icon(Icons.menu_book_rounded, color: Color(0xFF3730A3), size: 28),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            name,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E1B4B)),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
