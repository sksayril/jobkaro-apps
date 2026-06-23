import 'package:shared_preferences/shared_preferences.dart';

class QuizCompletionService {
  static const String _storageKey = 'quiz_completed_jobs';

  /// Check if quiz is completed for a job
  static Future<bool> isQuizCompleted(String jobId) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> completedJobs = prefs.getStringList(_storageKey) ?? [];
    return completedJobs.contains(jobId);
  }

  /// Mark quiz as completed for a job
  static Future<void> markQuizCompleted(String jobId) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> completedJobs = prefs.getStringList(_storageKey) ?? [];
    
    if (!completedJobs.contains(jobId)) {
      completedJobs.add(jobId);
      await prefs.setStringList(_storageKey, completedJobs);
    }
  }

  /// Clear quiz completion for a job (for testing)
  static Future<void> clearQuizCompletion(String jobId) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> completedJobs = prefs.getStringList(_storageKey) ?? [];
    completedJobs.remove(jobId);
    await prefs.setStringList(_storageKey, completedJobs);
  }
}
