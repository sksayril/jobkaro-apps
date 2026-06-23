import 'package:shared_preferences/shared_preferences.dart';

/// Tracks failed interviews per job in local storage (SharedPreferences).
/// After a failure, the user may start that job's interview again only from the
/// next calendar day (device local timezone), per client requirement.
class InterviewCooldownService {
  static String _prefsKey(String jobId) => 'interview_last_fail_local_date_$jobId';

  static String _localDateKey(DateTime dt) {
    final l = dt.toLocal();
    final y = l.year.toString().padLeft(4, '0');
    final m = l.month.toString().padLeft(2, '0');
    final d = l.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Call when the user finishes the interview with a failing score.
  static Future<void> recordFailure(String jobId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey(jobId), _localDateKey(DateTime.now()));
  }

  /// Call when the user passes — removes failure cooldown for this job.
  static Future<void> clearFailure(String jobId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey(jobId));
  }

  /// `true` if there is no same-day failure block (user may start interview).
  static Future<bool> mayStartInterview(String jobId) async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_prefsKey(jobId));
    if (stored == null) return true;
    final today = _localDateKey(DateTime.now());
    return stored != today;
  }

  /// Local calendar date string of last recorded failure, or `null` if none.
  static Future<String?> lastFailureLocalDate(String jobId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_prefsKey(jobId));
  }
}
