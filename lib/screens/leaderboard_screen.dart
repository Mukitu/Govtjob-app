import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  String selectedFilter = "Today"; 
  DateTime selectedCustomDate = DateTime.now();

  Stream<QuerySnapshot> _getLeaderboardStream() {
    String todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    String customStr = DateFormat('yyyy-MM-dd').format(selectedCustomDate);

    var collection = FirebaseFirestore.instance.collection('leaderboard');

    if (selectedFilter == "Today") {
      return collection.where('date', isEqualTo: todayStr).snapshots();
    } else if (selectedFilter == "Custom") {
      return collection.where('date', isEqualTo: customStr).snapshots();
    }
    return collection.snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("লাইভ ট্র্যাকিং লিডারবোর্ড", style: TextStyle(fontWeight: FontWeight.bold))),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            color: Colors.indigo.shade50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ChoiceChip(
                  label: const Text("আজকের লাইভ"),
                  selected: selectedFilter == "Today",
                  onSelected: (s) => setState(() => selectedFilter = "Today"),
                ),
                ChoiceChip(
                  label: const Text("সর্বকালের"),
                  selected: selectedFilter == "All Time",
                  onSelected: (s) => setState(() => selectedFilter = "All Time"),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.calendar_month, size: 20),
                  label: Text(selectedFilter == "Custom" ? DateFormat('dd MMM').format(selectedCustomDate) : "তারিখ"),
                  onPressed: () async {
                    final date = await showDatePicker(context: context, initialDate: selectedCustomDate, firstDate: DateTime(2025), lastDate: DateTime.now());
                    if (date != null) {
                      setState(() {
                        selectedCustomDate = date;
                        selectedFilter = "Custom";
                      });
                    }
                  },
                )
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _getLeaderboardStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("এখনও কেউ লাইভ স্কোর শেয়ার করেনি।"));

                // ক্লায়েন্ট সাইড সর্টিং (যাতে ইন্ডেক্স ফেইল এরর না আসে)
                var docs = snapshot.data!.docs;
                docs.sort((a, b) => (b.data() as Map)['score'].compareTo((a.data() as Map)['score']));

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: index == 0 ? Colors.amber : (index == 1 ? Colors.blueGrey.shade100 : Colors.indigo.shade50),
                          child: Text("${index + 1}", style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        title: Text(data["name"] ?? "পরীক্ষার্থী", style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("বিষয়: ${data["subject"] ?? 'জেনারেল'}"),
                        trailing: Text(
                          "${data["score"] ?? 0}/${data["total"] ?? 0} সঠিক",
                          style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
