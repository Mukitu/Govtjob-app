import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";
import { GoogleGenAI, Type } from "@google/genai";

admin.initializeApp();

// এনভায়রনমেন্ট ভেরিয়েবল থেকে Gemini API Key লোড করা
const ai = new GoogleGenAI({ apiKey: process.env.GEMINI_API_KEY });
// আপনার পছন্দ অনুযায়ী Lite বাদে মূল Flash মডেলটি সেট করা হলো
const MODEL_NAME = "gemini-2.5-flash";

/**
 * Firestore থেকে সাবজেক্টের এক্সট্র্যাক্ট করা টেক্সট রিড করার হেল্পার ফাংশন
 */
async function getSubjectText(subjectId: string): Promise<string> {
  if (!subjectId) {
    throw new HttpsError("invalid-argument", "Subject ID প্রদান করা হয়নি।");
  }
  const doc = await admin.firestore().collection("subjects").doc(subjectId).get();
  if (!doc.exists) {
    throw new HttpsError("not-found", "নির্দিষ্ট বিষয়টি ডাটাবেজে পাওয়া যায়নি।");
  }
  return doc.data()?.extractedText || "";
}

/**
 * ১. MCQ Exam Generator Function
 */
export const generateMcqExam = onCall(async (request) => {
  const subjectId = request.data.subjectId;
  const contextText = await getSubjectText(subjectId);

  if (!contextText.trim()) {
    throw new HttpsError("failed-precondition", "বিষয়টিতে কোনো পর্যাপ্ত টেক্সট বা রেফারেন্স কনটেন্ট নেই।");
  }

  const prompt = `তুমি একজন বাংলাদেশের সরকারি চাকরি পরীক্ষার (BCS, Bank, Primary) প্রফেশনাল প্রশ্নকর্তা। নিচে দেওয়া মূল টেক্সটের (Context) ওপর ভিত্তি করে ১০টি কঠিন ও মানসম্মত MCQ প্রশ্ন বাংলা ভাষায় তৈরি করো। প্রতিটি প্রশ্নের ৪টি অপশন থাকবে, একটি সঠিক উত্তর ইনডেক্স (0-3) এবং একটি বিস্তারিত ব্যাখ্যা (explanation) অবশ্যই যুক্ত করবে। বাইরে থেকে কোনো তথ্য নেবে না।
  
  Context:
  ${contextText}`;

  try {
    const response = await ai.models.generateContent({
      model: MODEL_NAME,
      contents: prompt,
      config: {
        responseMimeType: "application/json",
        responseSchema: {
          type: Type.OBJECT,
          properties: {
            questions: {
              type: Type.ARRAY,
              items: {
                type: Type.OBJECT,
                properties: {
                  question: { type: Type.STRING },
                  options: { type: Type.ARRAY, items: { type: Type.STRING } },
                  correctIndex: { type: Type.INTEGER },
                  explanation: { type: Type.STRING }
                },
                required: ["question", "options", "correctIndex", "explanation"]
              }
            }
          },
          required: ["questions"]
        }
      }
    });

    if (!response.text) {
      throw new Error("Gemini-র কাছ থেকে কোনো রেসপন্স পাওয়া যায়নি।");
    }

    return JSON.parse(response.text);
  } catch (error: any) {
    throw new HttpsError("internal", error.message || "MCQ জেনারেট করতে সমস্যা হয়েছে।");
  }
});

/**
 * ২. CQ (Written) Question Generator Function
 */
export const generateCqQuestion = onCall(async (request) => {
  const subjectId = request.data.subjectId;
  const contextText = await getSubjectText(subjectId);

  if (!contextText.trim()) {
    throw new HttpsError("failed-precondition", "বিষয়টিতে কোনো পর্যাপ্ত টেক্সট বা রেফারেন্স কনটেন্ট নেই।");
  }

  const prompt = `তুমি একজন বাংলাদেশের সরকারি লিখিত পরীক্ষার প্রশ্নকর্তা। নিচে দেওয়া টেক্সটের ওপর ভিত্তি করে একটি স্ট্যান্ডার্ড সৃজনশীল/লিখিত প্রশ্ন তৈরি করো। এর মধ্যে একটি 'stem' (উদ্দীপক বা অনুচ্ছেদ) থাকবে এবং একটি 'question' (মূল প্রশ্ন) থাকবে যা ওই উদ্দীপকের সাথে সম্পর্কিত। মোট নম্বর (maxMarks) ১০ ধরবে। সম্পূর্ণ টেক্সট বাংলা ভাষায় হবে।

  Context:
  ${contextText}`;

  try {
    const response = await ai.models.generateContent({
      model: MODEL_NAME,
      contents: prompt,
      config: {
        responseMimeType: "application/json",
        responseSchema: {
          type: Type.OBJECT,
          properties: {
            stem: { type: Type.STRING },
            question: { type: Type.STRING },
            maxMarks: { type: Type.INTEGER }
          },
          required: ["stem", "question", "maxMarks"]
        }
      }
    });

    if (!response.text) {
      throw new Error("Gemini-র কাছ থেকে কোনো রেসপন্স পাওয়া যায়নি।");
    }

    return JSON.parse(response.text);
  } catch (error: any) {
    throw new HttpsError("internal", error.message || "CQ প্রশ্ন জেনারেট করতে সমস্যা হয়েছে।");
  }
});

/**
 * ৩. CQ Answer Evaluator Function
 */
export const evaluateCqAnswer = onCall(async (request) => {
  const { subjectId, question, userAnswer } = request.data;
  const contextText = await getSubjectText(subjectId);

  if (!question || !userAnswer) {
    throw new HttpsError("invalid-argument", "প্রশ্ন অথবা উত্তর ফিল্ড খালি রাখা যাবে না।");
  }

  const prompt = `তুমি একজন কঠোর ও নিরপেক্ষ বিসিএস/সরকারি লিখিত পরীক্ষার খাতা পরীক্ষক। নিচে দেওয়া মূল রেফারেন্স টেক্সট (Context) এবং প্রশ্নের আলোকে ছাত্রের উত্তরটি (User Answer) মূল্যায়ন করো। 
  মূল্যায়ন করার সময় একটি স্ট্যান্ডার্ড সরকারি পরীক্ষার রুব্রিক্স (Rubric) মেনে চলবে এবং খাতাটি কঠোরভাবে মূল্যায়ন করে নিচের ফরম্যাটে ফিডব্যাক দাও। সম্পূর্ণ ফিডব্যাক বাংলা ভাষায় হতে হবে।

  রেফারেন্স টেক্সট (Context):
  ${contextText}

  প্রশ্ন (Question):
  ${question}

  ছাত্রের উত্তর (User Answer):
  ${userAnswer}
  
  নির্দেশনা:
  - score: ১০ নম্বরের মধ্যে ছাত্র কত পাওয়ার যোগ্য।
  - maxScore: ১০।
  - strengths: উত্তরের কোন দিকগুলো ভালো হয়েছে।
  - missingPoints: মূল রেফারেন্স টেক্সট অনুযায়ী উত্তরে কোন কোন গুরুত্বপূর্ণ পয়েন্ট বাদ পড়েছে।
  - sampleAnswer: এই প্রশ্নের একটি আদেশ এবং পূর্ণাঙ্গ উত্তর কেমন হওয়া উচিত তা লিখে দাও।`;

  try {
    const response = await ai.models.generateContent({
      model: MODEL_NAME,
      contents: prompt,
      config: {
        responseMimeType: "application/json",
        responseSchema: {
          type: Type.OBJECT,
          properties: {
            score: { type: Type.INTEGER },
            maxScore: { type: Type.INTEGER },
            strengths: { type: Type.STRING },
            missingPoints: { type: Type.STRING },
            sampleAnswer: { type: Type.STRING }
          },
          required: ["score", "maxScore", "strengths", "missingPoints", "sampleAnswer"]
        }
      }
    });

    if (!response.text) {
      throw new Error("Gemini-র কাছ থেকে কোনো ইভ্যালুয়েশন রেসপন্স পাওয়া যায়নি।");
    }

    return JSON.parse(response.text);
  } catch (error: any) {
    throw new HttpsError("internal", error.message || "উত্তর মূল্যায়ন করতে সমস্যা হয়েছে।");
  }
});
