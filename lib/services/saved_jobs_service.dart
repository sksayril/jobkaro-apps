import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

class SavedJobsService {
  static const String _storageKey = 'saved_jobs';

  static Future<List<Job>> getSavedJobs() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedJobsJson = prefs.getStringList(_storageKey) ?? [];
    return savedJobsJson.map((json) => Job.fromJson(jsonDecode(json))).toList();
  }

  static Future<void> saveJob(Job job) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedJobsJson = prefs.getStringList(_storageKey) ?? [];
    
    // Check if job is already saved
    final bool isAlreadySaved = savedJobsJson.any((json) {
      final Map<String, dynamic> data = jsonDecode(json);
      return data['_id'] == job.id;
    });

    if (!isAlreadySaved) {
      savedJobsJson.add(jsonEncode(job.toJson()));
      await prefs.setStringList(_storageKey, savedJobsJson);
    }
  }

  static Future<void> removeJob(String jobId) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedJobsJson = prefs.getStringList(_storageKey) ?? [];
    
    savedJobsJson.removeWhere((json) {
      final Map<String, dynamic> data = jsonDecode(json);
      return data['_id'] == jobId;
    });

    await prefs.setStringList(_storageKey, savedJobsJson);
  }

  static Future<bool> isJobSaved(String jobId) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedJobsJson = prefs.getStringList(_storageKey) ?? [];
    return savedJobsJson.any((json) {
      final Map<String, dynamic> data = jsonDecode(json);
      return data['_id'] == jobId;
    });
  }
}
