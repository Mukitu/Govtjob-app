import 'dart:convert';
import 'package:http/http.dart' as http;

class AiService {
  // ⚠️ গুরুত্বপূর্ণ: এই কী গুলো এখানে hardcode করে রাখা সেফ না, কারণ এই কোড
  // GitHub এ পুশ করলে যে কেউ আপনার কী চুরি করে ব্যবহার করতে পারবে এবং
  // আপনার ফ্রি কোটা শেষ করে দিতে পারবে। কাজ শেষ হলে flutter_dotenv দিয়ে
  // .env ফাইলে নিয়ে .gitignore এ রাখুন।
  static const String _groqApiKey = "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";
  static const String _orApiKey = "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";

  /// মূল মেথড: Groq আগে ট্রাই করবে, না পারলে OpenRouter দিয়ে ফলব্যাক করবে।
  static Future<String> _callAI(String prompt, {double temperature = 0.7}) async {
    try {
      final response = await http
          .post(
            Uri.parse("https://api.groq.com/openai/v1/chat/completions"),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $_groqApiKey',
            },
            body: jsonEncode({
              "model": "llama-3.3-70b-versatile",
              "messages": [
                {"role": "user", "content": prompt}
              ],
              "temperature": temperature,
            }),
          )
          .timeout(const Duration(seconds: 20));

      final decoded = jsonDecode(response.body);
      if (decoded['choices'] == null) {
        throw Exception("Groq invalid response: ${response.body}");
      }
      return decoded['choices'][0]['message']['content'];
    } catch (e) {
      // Groq ফেইল করলে OpenRouter ফলব্যাক
      try {
        final res = await http
            .post(
              Uri.parse("https://openrouter.ai/api/v1/chat/completions"),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $_orApiKey',
              },
              body: jsonEncode({
                "model": "openai/gpt-oss-120b:free",
                "messages": [
                  {"role": "user", "content": prompt}
                ],
              }),
            )
            .timeout(const Duration(seconds: 20));
        final decoded = jsonDecode(res.body);
        return decoded['choices'][0]['message']['content'];
      } catch (e2) {
        return "এআই সার্ভিস এই মুহূর্তে ব্যস্ত আছে, একটু পরে আবার চেষ্টা করুন।";
      }
    }
  }

  /// JSON কোড ব্লক থেকে ```json ফেন্স মুছে ফেলে।
  static String _cleanJson(String text) {
    String clean = text.trim();
    if (clean.startsWith("```json")) {
      clean = clean.substring(7);
    } else if (clean.startsWith("```")) {
      clean = clean.substring(3);
    }
    if (clean.endsWith("```")) {
      clean = clean.substring(0, clean.length - 3);
    }
    return clean.trim();
  }

  /// AI থেকে আসা MCQ JSON কে নিরাপদে parse করে, ভুল হলে fallback প্রশ্ন দেয়।
  static List<Map<String, dynamic>> _parseMcqList(String raw) {
    try {
      final parsed = jsonDecode(_cleanJson(raw));
      final list = List<Map<String, dynamic>>.from(parsed);
      if (list.isEmpty) throw Exception("empty list");
      return list;
    } catch (e) {
      return [
        {
          "question": "বাংলা ভাষার আদি নিদর্শনের নাম কি?",
          "options": ["চর্যাপদ", "শ্রীকৃষ্ণকীর্তন", "মৈমনসিংহ গীতিকা", "পদ্মাবতী"],
          "answerIndex": 0,
        },
      ];
    }
  }

  // ---------------------------------------------------------------------
  // ১. সাধারণ AI পরীক্ষা (job category + subject ভিত্তিক, ২০টি প্রশ্ন)
  // ---------------------------------------------------------------------
  static Future<List<Map<String, dynamic>>> generateQuestions(
    String jobCategory,
    String subjectName,
  ) async {
    final prompt =
        "তুমি একজন বাংলাদেশের সরকারি চাকরির পরীক্ষা প্রস্তুতকারক বিশেষজ্ঞ। "
        "'$jobCategory' পরীক্ষার '$subjectName' বিষয়ের উপর ২০টি (20) উচ্চমানের MCQ প্রশ্ন বাংলায় তৈরি করো। "
        "অবশ্যই কেবলমাত্র valid JSON array রিটার্ন করবে, কোনো অতিরিক্ত টেক্সট ছাড়া। "
        "প্রতিটি object এর key থাকবে: question (String), options (4 টি String এর List), answerIndex (0-3 ভিত্তিক সঠিক উত্তরের ইন্ডেক্স)।";
    final raw = await _callAI(prompt);
    return _parseMcqList(raw);
  }

  // ---------------------------------------------------------------------
  // ২. কনটেক্সট-ভিত্তিক MCQ (subject + context text থেকে, ২০টি প্রশ্ন)
  // ---------------------------------------------------------------------
  static Future<List<Map<String, dynamic>>> generateMcq(
    String contextText,
    String subjectName,
  ) async {
    final prompt =
        "তুমি একজন বাংলাদেশের সরকারি চাকরির পরীক্ষা প্রস্তুতকারক বিশেষজ্ঞ। "
        "বিষয়: '$subjectName'। প্রসঙ্গ/নির্দেশনা: '$contextText'। "
        "এই বিষয়ের উপর সম্পূর্ণ ২০টি (20) ভিন্ন ভিন্ন উচ্চমানের MCQ প্রশ্ন বাংলায় তৈরি করো। "
        "শুধুমাত্র এই বিষয়ের সাথে সম্পর্কিত প্রশ্ন বানাবে, ভিন্ন ভাষা বা ভিন্ন বিষয়ের প্রশ্ন মেশাবে না। "
        "অবশ্যই কেবলমাত্র valid JSON array রিটার্ন করবে, কোনো preamble বা মার্কডাউন ছাড়া। "
        "প্রতিটি object এর key থাকবে: question (String), options (4 টি String এর List), answerIndex (0-3 ভিত্তিক সঠিক উত্তরের ইন্ডেক্স)।";
    final raw = await _callAI(prompt);
    return _parseMcqList(raw);
  }

  // ---------------------------------------------------------------------
  // ৩. সৃজনশীল প্রশ্ন (CQ) তৈরি
  // ---------------------------------------------------------------------
  static Future<String> generateCq(String contextText, String subjectName) async {
    final prompt =
        "তুমি একজন অভিজ্ঞ পরীক্ষক। বিষয়: '$subjectName'। প্রসঙ্গ: '$contextText'। "
        "এই বিষয়ের উপর একটি উদ্দীপকসহ সম্পূর্ণ সৃজনশীল প্রশ্ন (CQ) বাংলায় তৈরি করো, যাতে ক, খ, গ, ঘ এর মতো উপ-প্রশ্ন থাকবে। "
        "শুধু প্রশ্নটি লিখবে, অতিরিক্ত ব্যাখ্যা দেবে না।";
    return await _callAI(prompt);
  }

  // ---------------------------------------------------------------------
  // ৪. সৃজনশীল প্রশ্নের উত্তর মূল্যায়ন (টেক্সট/ইমেজ)
  // ---------------------------------------------------------------------
  static Future<String> evaluateCqResponse({
    required String question,
    required String textAnswer,
    dynamic imageFile,
  }) async {
    final hasImage = imageFile != null;
    final answerPart = textAnswer.trim().isNotEmpty
        ? textAnswer
        : (hasImage
            ? "(শিক্ষার্থী হাতে লেখা খাতার ছবি আপলোড করেছে, ছবির বিস্তারিত বিশ্লেষণ এই মুহূর্তে এই মডেলে সম্ভব না, তাই সাধারণ মূল্যায়ন দাও এবং খাতা সরাসরি টেক্সট আকারে লিখতে উৎসাহ দাও)"
            : "(কোনো উত্তর দেওয়া হয়নি)");

    final prompt =
        "তুমি একজন কঠোর কিন্তু ন্যায্য পরীক্ষক। প্রশ্ন: '$question'। "
        "শিক্ষার্থীর উত্তর: '$answerPart'। "
        "বাংলায় উত্তরের মান যাচাই করে ১০ এর মধ্যে নাম্বার দাও, এবং ২-৩ লাইনে কী ভুল হয়েছে ও কীভাবে উন্নতি করা যায় তা বলো।";
    return await _callAI(prompt);
  }

  // ---------------------------------------------------------------------
  // ৫. লাইভ ভয়েস ভাইভা কনভারসেশন (পরবর্তী প্রশ্ন তৈরি)
  // ---------------------------------------------------------------------
  static Future<String> fetchVivaConversation(
    String contextText,
    String userResponse,
  ) async {
    final isStart = userResponse == "START_VIVA";
    final prompt = isStart
        ? "তুমি একজন কঠোর কিন্তু ভদ্র ভাইভা বোর্ড সদস্য। প্রসঙ্গ: '$contextText'। "
            "শিক্ষার্থীকে স্বাগত জানিয়ে প্রথম প্রশ্নটি বাংলায় জিজ্ঞেস করো। ছোট ও স্পষ্ট রাখো, ১-২ লাইনের বেশি না।"
        : "তুমি একজন কঠোর কিন্তু ভদ্র ভাইভা বোর্ড সদস্য, একটি লাইভ কথোপকথন চলছে। প্রসঙ্গ: '$contextText'। "
            "শিক্ষার্থী এইমাত্র উত্তর দিয়েছে: '$userResponse'। "
            "তার উত্তরের উপর ভিত্তি করে একটি ছোট মন্তব্য (এক লাইন) দিয়ে স্বাভাবিকভাবে কথা চালিয়ে পরবর্তী ফলো-আপ প্রশ্নটি বাংলায় জিজ্ঞেস করো। "
            "মোট আউটপুট ২-৩ লাইনের বেশি না হয়।";
    return await _callAI(prompt);
  }

  // ---------------------------------------------------------------------
  // ৬. পারফরম্যান্স রিপোর্ট (AI Analysis ফিচারের জন্য)
  // ---------------------------------------------------------------------
  static Future<String> getPerformanceReport(String historyJson) async {
    final prompt =
        "তুমি একজন শিক্ষা বিশ্লেষক। নিচে একজন শিক্ষার্থীর পরীক্ষার ইতিহাস (JSON ফরম্যাটে) দেওয়া আছে: "
        "$historyJson । "
        "এই তথ্যের ভিত্তিতে বাংলায় একটি সংক্ষিপ্ত পারফরম্যান্স রিপোর্ট লেখো যেখানে থাকবে: "
        "১) সবচেয়ে ভালো করা বিষয়গুলো, ২) সবচেয়ে দুর্বল বিষয়গুলো, ৩) উন্নতির জন্য সুনির্দিষ্ট পরামর্শ। "
        "মনে রাখবে: শুধু MCQ এবং Adaptive Exam এর স্কোর ভিত্তিক ডেটা ব্যবহার করবে, CQ ও Viva এর ডেটা শুধু সারাংশ আকারে উল্লেখ করবে, বিস্তারিত স্কোরিং করবে না।";
    return await _callAI(prompt);
  }

  // ---------------------------------------------------------------------
  // ৭. ক্যারিয়ার রোডম্যাপ তৈরি
  // ---------------------------------------------------------------------
  static Future<String> getCareerRoadmap(String studyHistoryJson) async {
    final prompt =
        "তুমি একজন ক্যারিয়ার কাউন্সিলর, বাংলাদেশের সরকারি চাকরি প্রস্তুতির ক্ষেত্রে বিশেষজ্ঞ। "
        "শিক্ষার্থীর পড়াশোনা ও পরীক্ষার ডেটা (JSON): $studyHistoryJson । "
        "এই ডেটা বিশ্লেষণ করে বাংলায় একটি ধাপে ধাপে ক্যারিয়ার রোডম্যাপ তৈরি করো — "
        "কোন পরীক্ষার জন্য সে উপযুক্ত, কোন বিষয়ে আরও সময় দেওয়া উচিত, এবং পরবর্তী ৩০ দিনের একটি সংক্ষিপ্ত স্টাডি প্ল্যান।";
    return await _callAI(prompt);
  }

  // ---------------------------------------------------------------------
  // ৮. AI Voice Tutor — সরাসরি Groq এর সাথে ফ্রি-ফর্ম কথোপকথন
  // ---------------------------------------------------------------------
  static Future<String> chatWithVoiceTutor(
    String conversationHistory,
    String userMessage,
  ) async {
    final prompt =
        "তুমি 'পরীক্ষক' অ্যাপের একজন AI Voice Tutor। তুমি বাংলাদেশের সরকারি চাকরি পরীক্ষার বিষয়ে শিক্ষার্থীদের সাহায্য করো। "
        "এখন পর্যন্ত কথোপকথন: $conversationHistory । "
        "শিক্ষার্থী এখন বলেছে: '$userMessage' । "
        "স্বাভাবিক কথ্য বাংলায় সংক্ষিপ্ত, স্পষ্ট ও সহায়ক উত্তর দাও, যেন মুখে বলা যায়। ২-৩ লাইনের বেশি না।";
    return await _callAI(prompt);
  }

  // ---------------------------------------------------------------------
  // ৯. Cheat-Sheet / বুক পেজ — সাবজেক্ট অনুযায়ী সংক্ষিপ্ত বই তৈরি
  // ---------------------------------------------------------------------
  static Future<String> generateCheatSheet(
    String subjectName,
    String sourceText,
  ) async {
    final prompt =
        "তুমি একজন বিশেষজ্ঞ নোট-প্রস্তুতকারক। বিষয়: '$subjectName'। "
        "উৎস কনটেন্ট: '$sourceText' । "
        "এই কনটেন্ট থেকে একটি সংক্ষিপ্ত, সুসংগঠিত 'চিট-শিট' বাংলায় তৈরি করো — হেডিং, বুলেট পয়েন্ট, এবং গুরুত্বপূর্ণ তথ্য সহজে মনে রাখার মতো ফরম্যাটে সাজাবে। "
        "Markdown হেডিং (##) এবং বুলেট (-) ব্যবহার করবে।";
    return await _callAI(prompt);
  }
}