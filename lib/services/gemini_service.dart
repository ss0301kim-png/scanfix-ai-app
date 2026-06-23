import 'dart:convert';
import 'dart:io';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/repair_result.dart';
import 'package:uuid/uuid.dart';

class GeminiService {
  final String apiKey;

  GeminiService(this.apiKey);

  Future<RepairResult> analyzeImage(String imagePath) async {
    if (apiKey == 'YOUR_GEMINI_API_KEY' || apiKey.isEmpty) {
      throw Exception('Please set your Gemini API Key in Settings.');
    }

    final model = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: apiKey,
    );

    final imageBytes = await File(imagePath).readAsBytes();
    final prompt = TextPart('''
You are an expert repair technician and handyman. Analyze this image of a broken household item.
Return the analysis STRICTLY as a JSON object with the following keys exactly:
"diagnosis": (String) A brief, professional explanation of what is broken.
"difficulty": (String) Exactly one of "Easy", "Medium", or "Hard".
"estimatedCost": (String) Estimated cost of repair materials in USD, e.g. "\$10 - \$25".
"steps": (List of Strings) Step-by-step repair instructions.
"materials": (List of Strings) Required tools and materials.
Do not include markdown blocks, just the JSON.
''');
    final imagePart = DataPart('image/jpeg', imageBytes);

    final response = await model.generateContent([
      Content.multi([prompt, imagePart])
    ]);

    final responseText = response.text;
    if (responseText == null) {
      throw Exception('Failed to get response from Gemini.');
    }

    try {
      // Basic cleanup in case Gemini includes markdown tags
      String cleanedJson = responseText.replaceAll('```json', '').replaceAll('```', '').trim();
      final Map<String, dynamic> data = json.decode(cleanedJson);

      return RepairResult(
        id: Uuid().v4(),
        timestamp: DateTime.now(),
        imagePath: imagePath,
        diagnosis: data['diagnosis'] ?? 'Unknown issue',
        difficulty: data['difficulty'] ?? 'Unknown',
        estimatedCost: data['estimatedCost'] ?? 'Unknown',
        steps: List<String>.from(data['steps'] ?? []),
        materials: List<String>.from(data['materials'] ?? []),
      );
    } catch (e) {
      throw Exception('Failed to parse AI response: \$e');
    }
  }
}