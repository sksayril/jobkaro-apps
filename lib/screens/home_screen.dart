import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'job_detail_screen.dart';
import 'category_jobs_screen.dart';
import 'search_results_screen.dart';
import 'job_filter_dialog.dart';
import '../services/api_service.dart';
import '../services/rewarded_category_ad.dart';
import '../services/saved_jobs_service.dart';
// import '../widgets/inline_native_ad.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onSeeAllPressed;
  const HomeScreen({super.key, this.onSeeAllPressed});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  List<Category>? _categories;
  List<Job>? _trendingJobs;
  List<Job>? _latestJobs;
  Set<String> _savedJobIds = {};
  final TextEditingController _searchController = TextEditingController();
  bool _isLoadingCategories = true;
  bool _isLoadingTrending = true;
  bool _isLoadingLatest = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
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

  void _onSearchSubmitted(String value) {
    if (value.trim().isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SearchResultsScreen(query: value.trim()),
        ),
      ).then((_) => _loadSavedJobIds());
      _searchController.clear();
    }
  }

  Future<void> _fetchData() async {
    await Future.wait([
      _fetchCategories(),
      _fetchTrendingJobs(),
      _fetchLatestJobs(),
    ]);
  }

  Future<void> _fetchCategories() async {
    try {
      final categories = await _apiService.getCategories();
      if (mounted) {
        setState(() {
          _categories = categories;
          _isLoadingCategories = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingCategories = false;
        });
        debugPrint('Error loading categories: $e');
      }
    }
  }

  Future<void> _fetchTrendingJobs() async {
    try {
      final jobs = await _apiService.getTrendingJobs();
      if (mounted) {
        setState(() {
          _trendingJobs = jobs;
          _isLoadingTrending = false;
        });
        debugPrint('Successfully loaded ${jobs.length} trending jobs');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _trendingJobs = [];
          _isLoadingTrending = false;
        });
        debugPrint('Error loading trending jobs: $e');
      }
    }
  }

  Future<void> _fetchLatestJobs() async {
    try {
      final jobs = await _apiService.getLatestJobs();
      if (mounted) {
        setState(() {
          _latestJobs = jobs;
          _isLoadingLatest = false;
        });
        debugPrint('Successfully loaded ${jobs.length} latest jobs');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _latestJobs = [];
          _isLoadingLatest = false;
        });
        debugPrint('Error loading latest jobs: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await _fetchData();
            await _loadSavedJobIds();
          },
          color: const Color(0xFF0091FF),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 25),
                  _buildTitle(),
                  const SizedBox(height: 25),
                  _buildSearchBar(),
                  const SizedBox(height: 35),
                  _buildSectionTitle('Trending Jobs', 'See All'),
                  const SizedBox(height: 15),
                  _buildTrendingJobs(),
                  const SizedBox(height: 12),
                  // InlineNativeAd(),
                  const SizedBox.shrink(),
                  _buildSectionTitle('Browse Categories', ''),
                  const SizedBox(height: 15),
                  _buildCategoriesGrid(),
                  const SizedBox(height: 35),
                  _buildSectionTitle('Latest Jobs', ''),
                  const SizedBox(height: 15),
                  _buildLatestJobs(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            // JobKaro Logo
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/logo.jpeg',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF0091FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.work,
                        color: Colors.white,
                        size: 28,
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Job Karo',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Color(0xFF0091FF),
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(Icons.notifications_none, color: Color(0xFF1E232C)),
        ),
      ],
    );
  }

  Widget _buildTitle() {
    return RichText(
      text: const TextSpan(
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
        ),
        children: [
          TextSpan(
            text: 'Find Your ',
            style: TextStyle(color: Color(0xFF1E232C)),
          ),
          TextSpan(
            text: 'Dream Job',
            style: TextStyle(color: Color(0xFF0091FF)),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(27),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: Color(0xFF8391A1), size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onSubmitted: _onSearchSubmitted,
                    decoration: const InputDecoration(
                      hintText: 'Search jobs, companies...',
                      hintStyle: TextStyle(color: Color(0xFF8391A1), fontSize: 15),
                      border: InputBorder.none,
                    ),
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
                initialQuery: _searchController.text.trim(),
              ),
            );
            if (filter != null && mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SearchResultsScreen(
                    query: filter.q ?? _searchController.text.trim(),
                    filter: filter,
                  ),
                ),
              ).then((_) => _loadSavedJobIds());
              _searchController.clear();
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
            child: const Icon(Icons.tune, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, String action) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E232C)),
        ),
        if (action.isNotEmpty)
          GestureDetector(
            onTap: widget.onSeeAllPressed,
            child: Text(
              action,
              style: const TextStyle(color: Color(0xFF0091FF), fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ),
      ],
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

  Widget _buildTrendingJobs() {
    if (_isLoadingTrending) {
      return _buildSkeletonTrending();
    }

    if (_trendingJobs == null || _trendingJobs!.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('No trending jobs found.')),
      );
    }

    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _trendingJobs!.length,
        itemBuilder: (context, index) {
          final job = _trendingJobs![index];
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
              width: 300,
              margin: const EdgeInsets.only(right: 20, bottom: 10, top: 5),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0F4FF),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: job.companyLogo != null && job.companyLogo!.isNotEmpty
                            ? Image.network(job.companyLogo!, height: 24, width: 24, fit: BoxFit.contain)
                            : const Icon(Icons.business, color: Color(0xFF0091FF), size: 24),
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
                  const SizedBox(height: 18),
                  Text(
                    job.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19, color: Color(0xFF1E232C)),
                  ),
                  Text(
                    '${job.companyName} • ${job.location}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xFF8391A1), fontSize: 14),
                  ),
                  const Spacer(),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _formatSalary(job.salary.min, job.salary.max),
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0091FF), fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSkeletonTrending() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: SizedBox(
        height: 200,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 2,
          itemBuilder: (context, index) {
            return Container(
              width: 300,
              margin: const EdgeInsets.only(right: 20, bottom: 10, top: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCategoriesGrid() {
    if (_isLoadingCategories) {
      return _buildSkeletonCategories();
    }

    if (_categories == null || _categories!.isEmpty) {
      return const Center(
        child: Text('No categories found.'),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 20,
        crossAxisSpacing: 20,
        childAspectRatio: 0.85,
      ),
      itemCount: _categories!.length > 6 ? 6 : _categories!.length,
      itemBuilder: (context, index) {
        final category = _categories![index];
        return GestureDetector(
          onTap: () {
            showRewardedAdThenContinue(() {
              if (!context.mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CategoryJobsScreen(category: category),
                ),
              ).then((_) => _loadSavedJobIds());
            });
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F4FF),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    category.emoji,
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Text(
                    category.name,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1E232C)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSkeletonCategories() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 20,
          crossAxisSpacing: 20,
          childAspectRatio: 0.85,
        ),
        itemCount: 6,
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLatestJobs() {
    if (_isLoadingLatest) {
      return _buildSkeletonLatest();
    }

    if (_latestJobs == null || _latestJobs!.isEmpty) {
      return const SizedBox(
        height: 100,
        child: Center(child: Text('No latest jobs found.')),
      );
    }

    final jobs = _latestJobs!;
    final int n = jobs.length;
    // After every 2 jobs: native ad (pattern job, job, ad, job, job, ad, …).
    final int itemCount = n + n ~/ 2;

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (index % 3 == 2) {
          // return Padding(
          //   key: ValueKey('latest_jobs_ad_$index'),
          //   padding: const EdgeInsets.only(bottom: 20),
          //   child: InlineNativeAd(key: ValueKey('latest_jobs_inline_ad_$index')),
          // );
          return const SizedBox.shrink();
        }
        final jobIndex = (index ~/ 3) * 2 + (index % 3);
        final job = jobs[jobIndex];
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
                          Text('${job.companyName} • ${job.location}', style: const TextStyle(color: Color(0xFF8391A1), fontSize: 14)),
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
                      child: Text(job.jobType.toUpperCase(), style: const TextStyle(fontSize: 11, color: Color(0xFF8391A1), fontWeight: FontWeight.bold)),
                    ),
                    if (job.workMode.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F8FA),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(job.workMode.toUpperCase(), style: const TextStyle(fontSize: 11, color: Color(0xFF8391A1), fontWeight: FontWeight.bold)),
                      ),
                    ],
                    const Spacer(),
                    Text(_formatSalary(job.salary.min, job.salary.max), style: const TextStyle(fontSize: 14, color: Color(0xFF0091FF), fontWeight: FontWeight.bold)),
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
      },
    );
  }

  Widget _buildSkeletonLatest() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 2,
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
}
