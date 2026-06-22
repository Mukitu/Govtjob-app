import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'job_category_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool isLogin = true;
  bool isLoading = false;
  bool _obscurePassword = true;

  void _submit() async {
    if (_emailController.text.trim().isEmpty || _passwordController.text.trim().isEmpty) {
      _showSnackBar("অনুগ্রহ করে সব তথ্য সঠিকভাবে দিন।");
      return;
    }
    if (!isLogin && _nameController.text.trim().isEmpty) {
      _showSnackBar("অনুগ্রহ করে আপনার নাম লিখুন।");
      return;
    }

    setState(() => isLoading = true);
    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      } else {
        UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        await userCredential.user?.updateDisplayName(_nameController.text.trim());
      }
      
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const JobCategoryScreen()),
        );
      }
    } on FirebaseAuthException catch (e) {
      String message = "একটি সমস্যা হয়েছে।";
      if (e.code == 'configuration-not-found') {
        message = "ফায়ারবেস কনসোলে Email/Password Authentication চালু করুন।";
      } else if (e.code == 'weak-password') {
        message = "পাসওয়ার্ডটি অন্তত ৬ অক্ষরের হতে হবে।";
      } else if (e.code == 'email-already-in-use') {
        message = "এই ইমেইলটি দিয়ে ইতিমধ্যে অ্যাকাউন্ট তৈরি করা আছে।";
      } else if (e.code == 'user-not-found' || e.code == 'wrong-password') {
        message = "ভুল ইমেইল অথবা পাসওয়ার্ড।";
      } else {
        message = e.message ?? message;
      }
      _showSnackBar(message);
    } catch (e) {
      _showSnackBar("ভুল হয়েছে: ${e.toString()}");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = const Color(0xFF3730A3);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [themeColor.withValues(alpha: 0.1), Colors.white],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: themeColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.menu_book_rounded, size: 60, color: themeColor),
                ),
                const SizedBox(height: 16),
                Text(
                  "পরীক্ষক AI",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: themeColor, letterSpacing: 1),
                ),
                Text(
                  isLogin ? "আপনার অ্যাকাউন্টে লগইন করুন" : "নতুন একটি অ্যাকাউন্ট তৈরি করুন",
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 32),
                Card(
                  elevation: 8,
                  shadowColor: themeColor.withValues(alpha: 0.2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  child: Padding(
                    padding: const EdgeInsets.all(28.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!isLogin) ...[
                          TextField(
                            controller: _nameController,
                            keyboardType: TextInputType.name,
                            decoration: InputDecoration(
                              labelText: "আপনার নাম",
                              prefixIcon: Icon(Icons.person_outline, color: themeColor),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: "ইমেইল অ্যাড্রেস",
                            prefixIcon: Icon(Icons.mail_outline, color: themeColor),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: "পাসওয়ার্ড",
                            prefixIcon: Icon(Icons.lock_outline, color: themeColor),
                            suffixIcon: IconButton(
                              icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: themeColor),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                        ),
                        const SizedBox(height: 24),
                        isLoading
                            ? CircularProgressIndicator(color: themeColor)
                            : ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: themeColor,
                                  minimumSize: const Size.fromHeight(56),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                                onPressed: _submit,
                                child: Text(
                                  isLogin ? "লগইন" : "রেজিস্ট্রেশন করুন",
                                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: () => setState(() {
                            isLogin = !isLogin;
                            _emailController.clear();
                            _passwordController.clear();
                            _nameController.clear();
                          }),
                          child: Text(
                            isLogin ? "নতুন অ্যাকাউন্ট তৈরি করতে চান? রেজিস্টার করুন" : "ইতিমধ্যে অ্যাকাউন্ট আছে? লগইন করুন",
                            style: TextStyle(color: themeColor, fontWeight: FontWeight.w600),
                            textAlign: TextAlign.center, // এখানে এনাম ফিক্স করা হয়েছে
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
