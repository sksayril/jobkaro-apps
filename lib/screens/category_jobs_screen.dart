import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../services/api_service.dart';
import '../services/saved_jobs_service.dart';
// import '../widgets/inline_native_ad.dart';
import 'job_detail_screen.dart';

class CategoryJobsScreen extends StatefulWidget {
  final Category category;

  const CategoryJobsScreen({super.key, required this.category});

  @override
  State<CategoryJobsScreen> createState() => _CategoryJobsScreenState();
}

class _CategoryJobsScreenState extends State<CategoryJobsScreen> {
  final ApiService _apiService = ApiService();
  List<Job>? _jobs;
  Set<String> _savedJobIds = {};
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchJobs();
    _loadSavedJobIds();
  }

  Future<void> _loadSavedJobIds() async {
    final jobs = await SavedJobsService.getSavedJobs();
    if (mounted) {
      setState(() {
        _savedJobIds = jobs.map((j) => j.id).toSet();
      });
    }
  }

  Future<void> _toggleSave(Job job) async {
    if (_savedJobIds.contains(job.id)) {
      await SavedJobsService.removeJob(job.id);
      if (mounted) {
        setState(() {
          _savedJobIds.remove(job.id);
        });
      }
    } else {
      await SavedJobsService.saveJob(job);
      if (mounted) {
        setState(() {
          _savedJobIds.add(job.id);
        });
      }
    }
  }

  Future<void> _fetchJobs() async {
    try {
      final jobs = await _apiService.getJobsByCategory(widget.category.id);
      if (mounted) {
        setState(() {
          _jobs = jobs;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        title: Text(
          '${widget.category.emoji} ${widget.category.name} Jobs',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E232C)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E232C)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await _fetchJobs();
          await _loadSavedJobIds();
        },
        color: const Color(0xFF0091FF),
        child: _isLoading
            ? _buildSkeletonLoader()
            : _error != null
                ? _buildErrorPlaceholder()
                : _jobs == null || _jobs!.isEmpty
                    ? _buildNoJobsPlaceholder()
                    : _buildJobsList(),
      ),
    );
  }

  Widget _buildJobsList() {
    final jobs = _jobs!;
    final int n = jobs.length;
    // job, job, native ad, job, job, native ad, … (same as Latest Jobs on home).
    final int itemCount = n + n ~/ 2;

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (index % 3 == 2) {
          // return Padding(
          //   key: ValueKey('category_jobs_ad_${widget.category.id}_$index'),
          //   padding: const EdgeInsets.only(bottom: 20),
          //   child: InlineNativeAd(
          //     key: ValueKey('category_jobs_inline_ad_${widget.category.id}_$index'),
          //   ),
          // );
          return const SizedBox.shrink();
        }
        final jobIndex = (index ~/ 3) * 2 + (index % 3);
        return _buildJobCard(jobs[jobIndex]);
      },
    );
  }

  Widget _buildJobCard(Job job) {
    final isSaved = _savedJobIds.contains(job.id);

    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => JobDetailScreen(job: job)),
        );
        _loadSavedJobIds();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F4FF),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: job.companyLogo != null && job.companyLogo!.isNotEmpty
                      ? Image.network(job.companyLogo!, height: 24, width: 24, fit: BoxFit.contain)
                      : const Icon(Icons.business, color: Color(0xFF0091FF), size: 24),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        job.title,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF1E232C)),
                      ),
                      const SizedBox(height: 2),
                      Text('${job.companyName} • ${job.location}',
                          style: const TextStyle(color: Color(0xFF8391A1), fontSize: 14)),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => _toggleSave(job),
                  child: Icon(
                    isSaved ? Icons.bookmark : Icons.bookmark_outline,
                    color: isSaved ? const Color(0xFF0091FF) : const Color(0xFF8391A1),
                    size: 22,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F8FA),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(job.jobType.toUpperCase(),
                      style: const TextStyle(fontSize: 11, color: Color(0xFF8391A1), fontWeight: FontWeight.bold)),
                ),
                if (job.workMode.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F8FA),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(job.workMode.toUpperCase(),
                        style: const TextStyle(fontSize: 11, color: Color(0xFF8391A1), fontWeight: FontWeight.bold)),
                  ),
                ],
                const Spacer(),
                Text(_formatSalary(job.salary.min, job.salary.max),
                    style: const TextStyle(fontSize: 14, color: Color(0xFF0091FF), fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: () async {
                    // Save the job when applying
                    if (!_savedJobIds.contains(job.id)) {
                      await SavedJobsService.saveJob(job);
                      _loadSavedJobIds();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Job saved successfully!'),
                            backgroundColor: Colors.green,
                            duration: Duration(seconds: 2),
                          ),
                        );
                      }
                    }
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => JobDetailScreen(job: job)),
                    );
                    _loadSavedJobIds();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0091FF),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  child: const Text('Apply Now', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatSalary(String min, String max) {
    try {
      // Check if values are empty, null, "0", "N/A", or invalid
      if (min.isEmpty || min == '0' || min == 'N/A' || min.toLowerCase() == 'null') {
        if (max.isEmpty || max == '0' || max == 'N/A' || max.toLowerCase() == 'null') {
          return 'Salary not specified';
        }
      }
      
      // Check if values are already formatted (like "20k", "40k", "2L")
      final minLower = min.toLowerCase();
      final maxLower = max.toLowerCase();
      if ((minLower.contains('k') || minLower.contains('l') || minLower.contains('cr')) ||
          (maxLower.contains('k') || maxLower.contains('l') || maxLower.contains('cr'))) {
        // Values are already formatted, use them as-is
        return '₹$min - ₹$max';
      }
      
      String formatNumber(String numStr) {
        // Remove any non-numeric characters except decimal point
        final cleaned = numStr.replaceAll(RegExp(r'[^\d.]'), '');
        if (cleaned.isEmpty) return '0';
        
        final num = double.tryParse(cleaned) ?? 0;
        if (num == 0) return '0';
        
        if (num >= 10000000) {
          // Crores
          return '${(num / 10000000).toStringAsFixed(1)}Cr';
        } else if (num >= 100000) {
          // Lakhs
          return '${(num / 100000).toStringAsFixed(1)}L';
        } else if (num >= 1000) {
          // Thousands
          return '${(num / 1000).toStringAsFixed(1)}K';
        }
        return num.toInt().toString();
      }
      
      final formattedMin = formatNumber(min);
      final formattedMax = formatNumber(max);
      
      // If both are 0, show not specified
      if (formattedMin == '0' && formattedMax == '0') {
        return 'Salary not specified';
      }
      
      return '₹$formattedMin - ₹$formattedMax';
    } catch (e) {
      // Fallback: if values are not empty, show them as-is
      if (min.isNotEmpty && max.isNotEmpty && min != '0' && max != '0' && min != 'N/A' && max != 'N/A') {
        return '₹$min - ₹$max';
      }
      return 'Salary not specified';
    }
  }

  Widget _buildSkeletonLoader() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: 4,
        itemBuilder: (context, index) {
          return Container(
            height: 180,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
          );
        },
      ),
    );
  }

  Widget _buildErrorPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 60),
          const SizedBox(height: 16),
          Text('Error: $_error', textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              _fetchJobs();
              _loadSavedJobIds();
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildNoJobsPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off, color: Colors.grey, size: 60),
          const SizedBox(height: 16),
          Text('No jobs found in ${widget.category.name} category'),
        ],
      ),
    );
  }
}
