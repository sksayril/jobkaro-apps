import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../services/api_service.dart';
import '../services/saved_jobs_service.dart';
import 'job_detail_screen.dart';
import 'job_filter_dialog.dart';

class SearchResultsScreen extends StatefulWidget {
  final String query;
  final JobFilter? filter;

  const SearchResultsScreen({
    super.key,
    required this.query,
    this.filter,
  });

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();
  List<Job>? _jobs;
  Set<String> _savedJobIds = {};
  bool _isLoading = true;
  String? _error;

  JobFilter? _currentFilter;

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.query;
    _currentFilter = widget.filter;
    _performSearch();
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

  Future<void> _performSearch() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final jobs = await _apiService.searchJobs(
        q: _currentFilter?.q ?? (_searchController.text.trim().isEmpty ? null : _searchController.text.trim()),
        title: _currentFilter?.title,
        company: _currentFilter?.company,
        location: _currentFilter?.location,
        skill: _currentFilter?.skill,
      );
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
        title: const Text(
          'Search Results',
          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E232C)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E232C)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await _performSearch();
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
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              height: 54,
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FD),
                borderRadius: BorderRadius.circular(27),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Color(0xFF8391A1), size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onSubmitted: (_) => _performSearch(),
                      decoration: InputDecoration(
                        hintText: 'Search jobs, companies...',
                        hintStyle: const TextStyle(color: Color(0xFF8391A1), fontSize: 15),
                        border: InputBorder.none,
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, color: Color(0xFF8391A1), size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                              )
                            : null,
                      ),
                      onChanged: (value) => setState(() {}),
                      style: const TextStyle(fontSize: 15, color: Color(0xFF1E232C)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 15),
          GestureDetector(
            onTap: () async {
              final filter = await showDialog<JobFilter>(
                context: context,
                builder: (context) => JobFilterDialog(
                  initialFilter: _currentFilter,
                  initialQuery: _searchController.text.trim(),
                ),
              );
              if (filter != null && mounted) {
                setState(() {
                  _currentFilter = filter;
                  if (filter.q != null && filter.q!.isNotEmpty) {
                    _searchController.text = filter.q!;
                  }
                });
                _performSearch();
              }
            },
            child: Container(
              height: 54,
              width: 54,
              decoration: BoxDecoration(
                color: const Color(0xFF0091FF),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0091FF).withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  const Center(
                    child: Icon(Icons.tune, color: Colors.white),
                  ),
                  if (_currentFilter?.hasFilters ?? false)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.orange,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobsList() {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      itemCount: _jobs!.length,
      itemBuilder: (context, index) {
        final job = _jobs![index];
        return _buildJobCard(job);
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
              _performSearch();
              _loadSavedJobIds();
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildNoJobsPlaceholder() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.search_off, color: Colors.grey, size: 60),
              const SizedBox(height: 16),
              Text(
                'No jobs found for "${_searchController.text}"',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
