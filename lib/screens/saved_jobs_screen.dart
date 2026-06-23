import 'package:flutter/material.dart';
import 'job_detail_screen.dart';
import '../services/api_service.dart';
import '../services/saved_jobs_service.dart';
// import '../widgets/inline_native_ad.dart';

class SavedJobsScreen extends StatefulWidget {
  const SavedJobsScreen({super.key});

  @override
  State<SavedJobsScreen> createState() => _SavedJobsScreenState();
}

class _SavedJobsScreenState extends State<SavedJobsScreen> {
  List<Job>? _savedJobs;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSavedJobs();
  }

  Future<void> _loadSavedJobs() async {
    setState(() {
      _isLoading = true;
    });
    final jobs = await SavedJobsService.getSavedJobs();
    if (mounted) {
      setState(() {
        _savedJobs = jobs;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'My Saved Jobs',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _loadSavedJobs,
        color: const Color(0xFF0091FF),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _savedJobs == null || _savedJobs!.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: _savedJobs!.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 1) {
                        // return Padding(
                        //   padding: const EdgeInsets.only(bottom: 20),
                        //   child: InlineNativeAdMedium(
                        //     key: ValueKey('saved_jobs_native_ad_$index'),
                        //     maxWidth: double.infinity,
                        //     height: 200,
                        //   ),
                        // );
                        return const SizedBox.shrink();
                      }
                      final jobIndex = index > 1 ? index - 1 : index;
                      final job = _savedJobs![jobIndex];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: _buildSavedJobCard(context, job),
                      );
                    },
                  ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.bookmark_outline, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text(
            'No saved jobs yet',
            style: TextStyle(fontSize: 18, color: Colors.grey, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Jobs you save will appear here.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildSavedJobCard(BuildContext context, Job job) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => JobDetailScreen(job: job),
          ),
        );
        _loadSavedJobs(); // Reload if return
      },
      child: Container(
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
                  height: 60,
                  width: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: job.companyLogo != null && job.companyLogo!.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(job.companyLogo!, fit: BoxFit.cover),
                        )
                      : const Icon(Icons.business, color: Color(0xFF0091FF), size: 30),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        job.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0D1B2A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        job.companyName,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () async {
                    await SavedJobsService.removeJob(job.id);
                    _loadSavedJobs();
                  },
                  child: const Icon(
                    Icons.bookmark,
                    color: Color(0xFF0091FF),
                    size: 28,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _buildTag(Icons.location_on_outlined, job.location),
                _buildTag(Icons.payments_outlined, _formatSalary(job.salary.min, job.salary.max)),
                _buildTag(Icons.access_time, job.jobType),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(height: 1, color: Color(0xFFF1F4F8)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => JobDetailScreen(job: job)),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0091FF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  child: const Text(
                    'Apply Now',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _formatSalary(String min, String max) {
    try {
      // Check if values are empty, null, "0", "N/A", or invalid
      if (min.isEmpty || min == '0' || min == 'N/A' || min.toLowerCase() == 'null') {
        if (max.isEmpty || max == '0' || max == 'N/A' || max.toLowerCase() == 'null') {
          return 'Not specified';
        }
      }
      
      // Check if values are already formatted (like "20k", "40k", "2L")
      final minLower = min.toLowerCase();
      final maxLower = max.toLowerCase();
      if ((minLower.contains('k') || minLower.contains('l') || minLower.contains('cr')) ||
          (maxLower.contains('k') || maxLower.contains('l') || maxLower.contains('cr'))) {
        // Values are already formatted, use them as-is
        return '$min - $max';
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
        return 'Not specified';
      }
      
      return '₹$formattedMin - ₹$formattedMax';
    } catch (e) {
      // Fallback: if values are not empty, show them as-is
      if (min.isNotEmpty && max.isNotEmpty && min != '0' && max != '0' && min != 'N/A' && max != 'N/A') {
        return '$min - $max';
      }
      return 'Not specified';
    }
  }

}
