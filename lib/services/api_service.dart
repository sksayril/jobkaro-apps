import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class Category {
  final String id;
  final String name;
  final String emoji;
  final bool isActive;

  Category({
    required this.id,
    required this.name,
    required this.emoji,
    required this.isActive,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['_id'] ?? '',
      name: json['CategoryName'] ?? '',
      emoji: json['CategoryEmoji'] ?? '💼',
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'CategoryName': name,
      'CategoryEmoji': emoji,
      'isActive': isActive,
    };
  }
}

class Salary {
  final String min;
  final String max;

  Salary({required this.min, required this.max});

  factory Salary.fromJson(Map<String, dynamic> json) {
    // Handle different possible formats from API
    String parseValue(dynamic value) {
      if (value == null) return '';
      
      // If it's already a string, return it (might be formatted like "20k")
      if (value is String) {
        return value.trim();
      }
      
      // If it's a number, convert to string
      if (value is num) {
        // Only convert to string if it's not zero, otherwise return empty
        if (value == 0) {
          return '';
        }
        return value.toString();
      }
      
      return '';
    }
    
    final minValue = parseValue(json['min'] ?? json['Min'] ?? json['MIN']);
    final maxValue = parseValue(json['max'] ?? json['Max'] ?? json['MAX']);
    
    return Salary(
      min: minValue.isEmpty ? '' : minValue,
      max: maxValue.isEmpty ? '' : maxValue,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'min': min,
      'max': max,
    };
  }
}

class Experience {
  final int min;
  final int max;

  Experience({required this.min, required this.max});

  factory Experience.fromJson(Map<String, dynamic> json) {
    return Experience(
      min: (json['min'] as num?)?.toInt() ?? 0,
      max: (json['max'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'min': min,
      'max': max,
    };
  }
}

class InterviewStep {
  final String step;
  final String title;
  final String sub;

  InterviewStep({required this.step, required this.title, required this.sub});

  factory InterviewStep.fromJson(Map<String, dynamic> json) {
    return InterviewStep(
      step: json['step']?.toString() ?? '',
      title: json['description']?.toString() ?? '',
      sub: json['duration']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'step': step,
      'description': title,
      'duration': sub,
    };
  }
}

/// Helper function to extract apply URL from JSON with multiple possible field names
String _extractApplyUrl(Map<String, dynamic> json) {
  // Try different possible field names
  final possibleFields = [
    'ApplyURL',
    'applyUrl',
    'apply_url',
    'ApplyUrl',
    'applicationUrl',
    'ApplicationURL',
    'application_url',
    'url',
    'URL',
  ];
  
  for (final field in possibleFields) {
    final value = json[field];
    if (value != null && value.toString().trim().isNotEmpty) {
      final url = value.toString().trim();
      // Validate it looks like a URL
      if (url.startsWith('http://') || 
          url.startsWith('https://') || 
          url.contains('.') && !url.contains(' ')) {
        print('✅ Found apply URL in field "$field": $url');
        return url;
      }
    }
  }
  
  print('⚠️ No valid apply URL found in API response');
  return '';
}

class Job {
  final String id;
  final String title;
  final String companyName;
  final String? companyLogo;
  final String? jobImage;
  final Category? category;
  final Salary salary;
  final Experience experience;
  final String location;
  final String jobType;
  final String workMode;
  final String hiringStatus;
  final bool companyVerified;
  final int matchPercentage;
  final String aboutCompany;
  final List<String> jobDescription;
  final List<String> requiredSkills;
  final List<InterviewStep> interviewProcess;
  final String createdAt;
  final String applyUrl;

  Job({
    required this.id,
    required this.title,
    required this.companyName,
    this.companyLogo,
    this.jobImage,
    this.category,
    required this.salary,
    required this.experience,
    required this.location,
    required this.jobType,
    required this.workMode,
    required this.hiringStatus,
    required this.companyVerified,
    required this.matchPercentage,
    required this.aboutCompany,
    required this.jobDescription,
    required this.requiredSkills,
    required this.interviewProcess,
    required this.createdAt,
    required this.applyUrl,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['_id'] ?? '',
      title: json['JobTitle'] ?? '',
      companyName: json['CompanyName'] ?? '',
      companyLogo: json['CompanyLogo'],
      jobImage: json['JobImage'],
      category: json['Category'] != null ? Category.fromJson(json['Category']) : null,
      salary: Salary.fromJson(json['Salary'] ?? {}),
      experience: Experience.fromJson(json['Experience'] ?? {}),
      location: json['Location'] ?? '',
      jobType: json['JobType'] ?? '',
      workMode: json['WorkMode'] ?? '',
      hiringStatus: json['HiringStatus'] ?? '',
      companyVerified: json['CompanyVerified'] ?? false,
      matchPercentage: (json['MatchPercentage'] as num?)?.toInt() ?? 0,
      aboutCompany: json['AboutCompany'] ?? '',
      jobDescription: List<String>.from(json['JobDescription'] ?? []),
      requiredSkills: List<String>.from(json['RequiredSkills'] ?? []),
      interviewProcess: (json['InterviewProcess'] as List?)
              ?.map((i) => InterviewStep.fromJson(i))
              .toList() ??
          [],
      createdAt: json['createdAt'] ?? '',
      applyUrl: _extractApplyUrl(json),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'JobTitle': title,
      'CompanyName': companyName,
      'CompanyLogo': companyLogo,
      'JobImage': jobImage,
      'Category': category?.toJson(),
      'Salary': salary.toJson(),
      'Experience': experience.toJson(),
      'Location': location,
      'JobType': jobType,
      'WorkMode': workMode,
      'HiringStatus': hiringStatus,
      'CompanyVerified': companyVerified,
      'MatchPercentage': matchPercentage,
      'AboutCompany': aboutCompany,
      'JobDescription': jobDescription,
      'RequiredSkills': requiredSkills,
      'InterviewProcess': interviewProcess.map((i) => i.toJson()).toList(),
      'createdAt': createdAt,
      'ApplyURL': applyUrl,
    };
  }

  factory Job.mock({
    required String title,
    required String company,
    required String location,
    required String salary,
    String jobType = 'Full Time',
  }) {
    return Job(
      id: 'mock_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      companyName: company,
      location: location,
      salary: Salary(min: salary.split('-').first.trim(), max: salary.contains('-') ? salary.split('-').last.trim() : salary),
      experience: Experience(min: 2, max: 5),
      jobType: jobType,
      workMode: 'Remote',
      hiringStatus: 'Actively Hiring',
      companyVerified: true,
      matchPercentage: 92,
      aboutCompany: '$company is a leading company in the industry.',
      jobDescription: ['Work with cutting edge tech', 'Collaborate with global teams'],
      requiredSkills: ['Flutter', 'Dart'],
      interviewProcess: [
        InterviewStep(step: '1', title: 'Screening', sub: 'Initial call'),
        InterviewStep(step: '2', title: 'Technical', sub: 'Coding round'),
      ],
      createdAt: DateTime.now().toIso8601String(),
      applyUrl: '',
    );
  }
}

class ApiService {
  static const String baseUrl = 'https://apijob.seotube.in';
  static const Duration _timeout = Duration(seconds: 10);

  /// Helper method to make GET requests with timeout and error handling
  Future<http.Response> _getWithTimeout(String url) async {
    print('📡 API Request: GET $url');
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(_timeout);
      print('✅ API Response: Status ${response.statusCode}');
      print('📦 Response Body: ${response.body.length > 200 ? '${response.body.substring(0, 200)}...' : response.body}');
      return response;
    } on TimeoutException {
      print('⏰ API Timeout: Request to $url timed out after ${_timeout.inSeconds}s');
      throw Exception('Connection timed out. Please check if the server is running.');
    } on SocketException catch (e) {
      print('🔌 Network Error: No internet connection or server unreachable - $e');
      throw Exception('Network error: Unable to connect to the server. Check your internet connection.');
    } on HandshakeException catch (e) {
      print('🔒 SSL Error: $e');
      throw Exception('SSL/TLS error: Unable to establish a secure connection.');
    }
  }

  Future<List<Category>> getCategories() async {
    try {
      final response = await _getWithTimeout('$baseUrl/api/categories');

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        final List<dynamic> data = body['data'] ?? [];
        print('📂 Categories loaded: ${data.length} items');
        return data.map((json) => Category.fromJson(json)).toList();
      } else {
        print('❌ Categories API returned status code: ${response.statusCode}');
        throw Exception('Failed to load categories: Status ${response.statusCode}');
      }
    } on FormatException catch (e) {
      print('❌ JSON Parse Error for categories: $e');
      throw Exception('Error parsing categories response: $e');
    } catch (e) {
      print('❌ Error fetching categories: $e');
      rethrow;
    }
  }

  Future<List<Job>> getTrendingJobs() async {
    try {
      final response = await _getWithTimeout('$baseUrl/api/jobs/trending');

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        final List<dynamic>? data = body['data'];
        
        if (data == null || data.isEmpty) {
          print('⚠️ No trending jobs data in response');
          return [];
        }
        
        print('📋 Parsing ${data.length} trending jobs...');
        final List<Job> jobs = [];
        for (var i = 0; i < data.length; i++) {
          try {
            final job = Job.fromJson(data[i]);
            jobs.add(job);
          } catch (e) {
            print('⚠️ Error parsing job at index $i: $e');
            print('⚠️ Job data: ${data[i]}');
          }
        }
        
        print('✅ Successfully parsed ${jobs.length} trending jobs');
        return jobs;
      } else {
        print('❌ Trending Jobs API returned status code: ${response.statusCode}');
        throw Exception('Failed to load trending jobs: Status ${response.statusCode}');
      }
    } on FormatException catch (e) {
      print('❌ JSON Parse Error for trending jobs: $e');
      throw Exception('Error parsing trending jobs response: $e');
    } catch (e) {
      print('❌ Error fetching trending jobs: $e');
      rethrow;
    }
  }

  Future<List<Job>> getLatestJobs() async {
    try {
      final response = await _getWithTimeout('$baseUrl/api/jobs/latest');

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        final List<dynamic>? data = body['data'];
        
        if (data == null || data.isEmpty) {
          print('⚠️ No latest jobs data in response');
          return [];
        }
        
        print('📋 Parsing ${data.length} latest jobs...');
        final List<Job> jobs = [];
        for (var i = 0; i < data.length; i++) {
          try {
            final job = Job.fromJson(data[i]);
            jobs.add(job);
          } catch (e) {
            print('⚠️ Error parsing latest job at index $i: $e');
            print('⚠️ Job data: ${data[i]}');
          }
        }
        
        print('✅ Successfully parsed ${jobs.length} latest jobs');
        return jobs;
      } else {
        print('❌ Latest Jobs API returned status code: ${response.statusCode}');
        throw Exception('Failed to load latest jobs: Status ${response.statusCode}');
      }
    } on FormatException catch (e) {
      print('❌ JSON Parse Error for latest jobs: $e');
      throw Exception('Error parsing latest jobs response: $e');
    } catch (e) {
      print('❌ Error fetching latest jobs: $e');
      rethrow;
    }
  }

  Future<List<Job>> getJobsByCategory(String categoryId, {int page = 1, int limit = 10}) async {
    try {
      final response = await _getWithTimeout('$baseUrl/api/jobs/category/$categoryId?page=$page&limit=$limit');

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        final List<dynamic>? data = body['data'];

        if (data == null || data.isEmpty) {
          print('⚠️ No jobs found for category $categoryId');
          return [];
        }

        print('📋 Parsing ${data.length} category jobs...');
        final List<Job> jobs = data.map((json) => Job.fromJson(json)).toList();
        print('✅ Successfully parsed ${jobs.length} category jobs');
        return jobs;
      } else {
        print('❌ Category Jobs API returned status code: ${response.statusCode}');
        throw Exception('Failed to load category jobs: Status ${response.statusCode}');
      }
    } on FormatException catch (e) {
      print('❌ JSON Parse Error for category jobs: $e');
      throw Exception('Error parsing category jobs response: $e');
    } catch (e) {
      print('❌ Error fetching category jobs: $e');
      rethrow;
    }
  }

  Future<List<Job>> searchJobs({
    String? q,
    String? title,
    String? company,
    String? location,
    String? skill,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (q != null && q.isNotEmpty) queryParams['q'] = q;
      if (title != null && title.isNotEmpty) queryParams['title'] = title;
      if (company != null && company.isNotEmpty) queryParams['company'] = company;
      if (location != null && location.isNotEmpty) queryParams['location'] = location;
      if (skill != null && skill.isNotEmpty) queryParams['skill'] = skill;
      queryParams['page'] = page.toString();
      queryParams['limit'] = limit.toString();

      final queryString = Uri(queryParameters: queryParams).query;
      final response = await _getWithTimeout('$baseUrl/api/jobs/search?$queryString');

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        final List<dynamic>? data = body['data'];

        if (data == null || data.isEmpty) {
          print('⚠️ No jobs found matching search criteria');
          return [];
        }

        print('📋 Parsing ${data.length} search results...');
        final List<Job> jobs = data.map((json) => Job.fromJson(json)).toList();
        print('✅ Successfully parsed ${jobs.length} search results');
        return jobs;
      } else {
        print('❌ Search Jobs API returned status code: ${response.statusCode}');
        throw Exception('Failed to search jobs: Status ${response.statusCode}');
      }
    } on FormatException catch (e) {
      print('❌ JSON Parse Error for search jobs: $e');
      throw Exception('Error parsing search response: $e');
    } catch (e) {
      print('❌ Error searching jobs: $e');
      rethrow;
    }
  }
}
