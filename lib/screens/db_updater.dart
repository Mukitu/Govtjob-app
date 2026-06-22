import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DbUpdaterScreen extends StatefulWidget {
  const DbUpdaterScreen({Key? key}) : super(key: key);

  @override
  State<DbUpdaterScreen> createState() => _DbUpdaterScreenState();
}

class _DbUpdaterScreenState extends State<DbUpdaterScreen> {
  String _status = "বাটন চাপুন, ডাটাবেজ এক ক্লিকে আপডেট হয়ে যাবে।";
  bool _isLoading = false;

  Future<void> _updateDatabase() async {
    setState(() {
      _isLoading = true;
      _status = "আপডেট হচ্ছে... দয়া করে অপেক্ষা করুন।";
    });

    try {
      // ১. আপনার ফায়ারস্টোরে থাকা "subjects" কালেকশনের রেফারেন্স
      final subjectsRef = FirebaseFirestore.instance.collection('subjects');
      
      // ২. সব ডকুমেন্ট তুলে আনা
      final snapshot = await subjectsRef.get();

      if (snapshot.docs.isEmpty) {
        setState(() {
          _status = "❌ ডাটাবেজে কোনো সাবজেক্ট ডকুমেন্ট খুঁজে পাওয়া যায়নি!";
          _isLoading = false;
        });
        return;
      }

      // ৩. লুপ চালিয়ে প্রতিটা ডকুমেন্টে একবারে নতুন ফিল্ড সেটাপ করা
      for (var doc in snapshot.docs) {
        await subjectsRef.doc(doc.id).update({
          // এখানে আপনার আসল পিডিএফ স্টোরেজ লিংকটি বসিয়ে দিন
          "pdfStorageUrl": "https://firebasestorage.googleapis.com/v0/b/porikkhok-app.appspot.com/o/book.pdf?alt=media",
          
          // এখানে এআই প্রশ্ন তৈরি করার জন্য আপনার বইয়ের কন্টেন্ট বা ডেমো টেক্সট
          "extractedText": "Noun is a naming word. Examples: Rahim, Dhaka, Water. Tense changes actions based on time: Past, Present, Future. Right forms of verbs depend on number and person.",
        });
      }

      setState(() {
        _status = "✅ সফলভাবে সবগুলো সাবজেক্ট আপডেট হয়ে গেছে! এখন ফায়ারবেস কনসোল রিফ্রেশ দিয়ে চেক করুন।";
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _status = "❌ এরর ঘটেছে: $e";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Firebase DB Quick Fixer")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_status, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 30),
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton.icon(
                      onPressed: _updateDatabase,
                      icon: const Icon(Icons.flash_on),
                      label: const Text("এক ক্লিকে ডাটা ফিক্স করুন"),
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14)),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
