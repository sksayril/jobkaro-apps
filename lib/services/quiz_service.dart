import 'dart:convert';
import 'package:http/http.dart' as http;

class QuizService {
  static const String _apiUrl = 'https://api.a0.dev/ai/llm';

  /// Get quiz questions based on job skills and language
  static Future<List<QuizQuestion>> getQuizQuestions(
    List<String> jobSkills,
    String language,
  ) async {
    try {
      final skillsText = jobSkills.join(', ');
      final isHindi = language.toLowerCase() == 'hindi';
      
      // Different character limits for Hindi vs English
      final questionMaxChars = isHindi ? 80 : 100;
      final optionMaxChars = isHindi ? 50 : 60;
      
      final languageInstruction = isHindi
          ? 'Generate all questions, options, and text in HINDI language (Devanagari script). '
              'IMPORTANT: Keep Hindi text EXTRA SHORT and concise. Use simple Hindi words. '
          : 'Generate all questions, options, and text in ENGLISH language. ';
      
      final prompt = 'Generate exactly 10 hard and tough level interview questions based on these job skills: $skillsText. '
          '$languageInstruction'
          'IMPORTANT REQUIREMENTS: '
          '1. Each question must be VERY SHORT and concise (maximum ${questionMaxChars} characters). '
          '2. Each option must be VERY SHORT and concise (maximum ${optionMaxChars} characters per option). '
          '3. Questions should test deep understanding and practical knowledge. '
          '4. Keep all text brief and to the point - NO unnecessary words. '
          '5. All content must be in ${isHindi ? "Hindi (Devanagari script)" : "English"}. '
          '${isHindi ? "6. Use simple Hindi words - avoid complex or lengthy Hindi phrases." : ""} '
          'Return the questions in JSON format with this structure: '
          '{"questions": [{"question": "Short question text", "options": ["Short Option A", "Short Option B", "Short Option C", "Short Option D"], "correctAnswer": 0}]} '
          'Make sure correctAnswer is the index (0-3) of the correct option. Return only valid JSON. '
          'DO NOT create long questions or long options - keep everything VERY SHORT and concise.';

      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'messages': [
            {
              'role': 'system',
              'content': 'You are a helpful assistant for Adhyan Guru, a knowledge-based AI product. Your goal is to provide educational content and answer queries related to course materials. You must NOT provide any sexual or inappropriate content. Always respond in proper Markdown format for better readability and structure. When asked to generate quiz questions, return ONLY valid JSON without any markdown formatting or code blocks.'
            },
            {
              'role': 'user',
              'content': prompt
            }
          ]
        }),
      );

      print('Quiz API Response Status: ${response.statusCode}');
      print('Quiz API Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('Parsed Response Data: $data');
        
        final completion = data['completion'] as String? ?? '';
        print('Completion String: $completion');
        
        // Parse the JSON from the completion string
        String jsonString = completion.trim();
        print('Initial JSON String: $jsonString');
        
        // Remove markdown code blocks if present
        if (jsonString.startsWith('```json')) {
          jsonString = jsonString.substring(7);
          print('Removed ```json prefix');
        }
        if (jsonString.startsWith('```')) {
          jsonString = jsonString.substring(3);
          print('Removed ``` prefix');
        }
        if (jsonString.endsWith('```')) {
          jsonString = jsonString.substring(0, jsonString.length - 3);
          print('Removed ``` suffix');
        }
        jsonString = jsonString.trim();
        print('Final JSON String: $jsonString');

        try {
          final quizData = jsonDecode(jsonString);
          print('Parsed Quiz Data: $quizData');
          
          final questionsList = quizData['questions'] as List? ?? [];
          print('Questions List Length: ${questionsList.length}');
          
          if (questionsList.isEmpty) {
            print('Warning: Questions list is empty!');
          }
          
          return questionsList.map((q) => QuizQuestion.fromJson(q)).toList();
        } catch (jsonError) {
          print('Error parsing JSON: $jsonError');
          print('JSON String that failed: $jsonString');
          throw Exception('Failed to parse quiz JSON: $jsonError');
        }
      } else {
        print('API Error: Status ${response.statusCode}, Body: ${response.body}');
        throw Exception('Failed to load quiz questions: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      print('Quiz Service Error: $e');
      print('Stack Trace: $stackTrace');
      throw Exception('Error getting quiz questions: $e');
    }
  }
}

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctAnswer;

  QuizQuestion({
    required this.question,
    required this.options,
    required this.correctAnswer,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    // Ensure questions and options are short
    // Use shorter limits for Hindi (detected by checking for Devanagari characters)
    String question = json['question'] ?? '';
    bool isHindi = question.isNotEmpty && 
        RegExp(r'[\u0900-\u097F]').hasMatch(question);
    
    int questionMaxLength = isHindi ? 80 : 100;
    int optionMaxLength = isHindi ? 50 : 60;
    
    if (question.length > questionMaxLength) {
      question = question.substring(0, questionMaxLength - 3) + '...';
    }
    
    List<String> options = List<String>.from(json['options'] ?? []);
    options = options.map((option) {
      if (option.length > optionMaxLength) {
        return option.substring(0, optionMaxLength - 3) + '...';
      }
      return option;
    }).toList();
    
    return QuizQuestion(
      question: question,
      options: options,
      correctAnswer: json['correctAnswer'] ?? 0,
    );
  }
}
