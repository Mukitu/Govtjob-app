import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? _profileImage;
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  String totalXp = "0";

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  void _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      final imgPath = prefs.getString("profile_image") ?? "";
      if (imgPath.isNotEmpty) _profileImage = File(imgPath);
      _nameController.text = prefs.getString("user_name") ?? "স্মার্ট পরীক্ষার্থী";
      _phoneController.text = prefs.getString("user_phone") ?? "01XXXXXXXXX";
      totalXp = (prefs.getInt("total_xp") ?? 0).toString();
    });
  }

  void _saveProfile() async {
    final prefs = await SharedPreferences.getInstance();
    if (_profileImage != null) await prefs.setString("profile_image", _profileImage!.path);
    await prefs.setString("user_name", _nameController.text.trim());
    await prefs.setString("user_phone", _phoneController.text.trim());
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ প্রোফাইল ও মোবাইল নম্বর সফলভাবে আপডেট হয়েছে!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = const Color(0xFF3730A3);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(title: const Text("আমার প্রোফাইল", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)), backgroundColor: themeColor, elevation: 0),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(color: themeColor, borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32))),
              padding: const EdgeInsets.only(bottom: 32, top: 16),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () async {
                      final photo = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
                      if (photo != null) setState(() => _profileImage = File(photo.path));
                    },
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 55,
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: 52,
                            backgroundColor: Colors.indigo.shade100,
                            backgroundImage: _profileImage != null && _profileImage!.existsSync() ? FileImage(_profileImage!) : null,
                            child: _profileImage == null ? Icon(Icons.person, size: 50, color: themeColor) : null,
                          ),
                        ),
                        const Positioned(bottom: 0, right: 4, child: CircleAvatar(backgroundColor: Colors.amber, radius: 16, child: Icon(Icons.edit, size: 14, color: Colors.black)))
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(_nameController.text, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
                    child: Text("🏆 মোট স্কোর: $totalXp সঠিক উত্তর", style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("ব্যক্তিগত তথ্য", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54)),
                  const SizedBox(height: 12),
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          TextField(controller: _nameController, decoration: const InputDecoration(labelText: "আপনার নাম", prefixIcon: Icon(Icons.person))),
                          const SizedBox(height: 16),
                          TextField(controller: _phoneController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: "মোবাইল নম্বর", prefixIcon: Icon(Icons.phone))),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: themeColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                      onPressed: _saveProfile,
                      icon: const Icon(Icons.save_rounded, color: Colors.white),
                      label: const Text("সংরক্ষণ করুন", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
