import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
// import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../services/api_service.dart';
import '../services/rewarded_category_ad.dart';
import '../services/saved_jobs_service.dart';
import '../services/quiz_completion_service.dart';
import '../services/interview_cooldown_service.dart';
import 'webview_screen.dart';
import 'quiz_screen.dart';

class JobDetailScreen extends StatefulWidget {
  final Job job;

  const JobDetailScreen({super.key, required this.job});

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  // static const String _rewardedAdUnitId = 'ca-app-pub-3422720384917984/9270588267';

  bool _isSaved = false;
  bool _isQuizCompleted = false;
  bool _isCheckingQuiz = true;
  /// Same calendar day as last failed attempt — user must wait until tomorrow.
  bool _interviewCooldownActive = false;
  // bool _isRewardedAdLoading = false;
  // bool _isApplyRewardedAdLoading = false;

  @override
  void initState() {
    super.initState();
    _checkIfSaved();
    _checkQuizStatus();
  }

  Future<void> _checkIfSaved() async {
    final isSaved = await SavedJobsService.isJobSaved(widget.job.id);
    if (mounted) {
      setState(() {
        _isSaved = isSaved;
      });
    }
  }

  Future<void> _toggleSave() async {
    if (_isSaved) {
      await SavedJobsService.removeJob(widget.job.id);
    } else {
      await SavedJobsService.saveJob(widget.job);
    }
    await _checkIfSaved();
  }

  Future<void> _checkQuizStatus() async {
    final isCompleted = await QuizCompletionService.isQuizCompleted(widget.job.id);
    final mayStart = await InterviewCooldownService.mayStartInterview(widget.job.id);
    if (mounted) {
      setState(() {
        _isQuizCompleted = isCompleted;
        _interviewCooldownActive = !isCompleted && !mayStart;
        _isCheckingQuiz = false;
      });
    }
  }

  void _showInterviewCooldownDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Try again tomorrow',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E232C),
          ),
        ),
        content: const Text(
          'You have already used today\'s attempt for this job\'s interview. '
          'You can attend again from the next day.\n\n'
          'आज का प्रयास पूरा हो चुका है। कल इस जॉब का इंटरव्यू फिर से दे सकते हैं।',
          style: TextStyle(
            fontSize: 15,
            height: 1.45,
            color: Color(0xFF8391A1),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK', style: TextStyle(color: Color(0xFF0091FF))),
          ),
        ],
      ),
    );
  }

  Future<void> _onAttendInterviewPressed() async {
    final mayStart = await InterviewCooldownService.mayStartInterview(widget.job.id);
    if (!mayStart) {
      if (!mounted) return;
      _showInterviewCooldownDialog();
      return;
    }

    if (kIsWeb) {
      await _startQuiz();
      return;
    }
    showRewardedAdThenContinue(() {
      if (!mounted) return;
      _startQuiz();
    });
  }

  Future<void> _startQuiz() async {
    final mayStart = await InterviewCooldownService.mayStartInterview(widget.job.id);
    if (!mayStart) {
      if (!mounted) return;
      _showInterviewCooldownDialog();
      return;
    }

    // Show language selection dialog
    final selectedLanguage = await _showLanguageSelectionDialog();
    if (selectedLanguage == null) return; // User cancelled
    
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuizScreen(
          jobSkills: widget.job.requiredSkills,
          jobId: widget.job.id,
          language: selectedLanguage,
          applyUrl: widget.job.applyUrl,
          jobTitle: widget.job.title,
          onQuizCompleted: (passed) async {
            if (passed) {
              await InterviewCooldownService.clearFailure(widget.job.id);
              await QuizCompletionService.markQuizCompleted(widget.job.id);
              if (mounted) {
                setState(() {
                  _isQuizCompleted = true;
                  _interviewCooldownActive = false;
                });
              }
            } else {
              await InterviewCooldownService.recordFailure(widget.job.id);
              if (mounted) {
                setState(() {
                  _interviewCooldownActive = true;
                });
              }
            }
          },
        ),
      ),
    );
    
    // Refresh quiz status when returning from quiz
    await _checkQuizStatus();
  }

  Future<String?> _showLanguageSelectionDialog() async {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Select Language',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E232C),
            ),
          ),
          content: const Text(
            'Choose your preferred language for the interview questions',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF8391A1),
            ),
          ),
          actions: [
            // Hindi option
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context, 'hindi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0091FF),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '🇮🇳',
                      style: TextStyle(fontSize: 20),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'हिंदी (Hindi)',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // English option
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context, 'english'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0091FF),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '🇬🇧',
                      style: TextStyle(fontSize: 20),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'English',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Cancel button
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: Color(0xFF8391A1),
                  fontSize: 14,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FD),
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, color: Color(0xFF1E232C)),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: GestureDetector(
              onTap: _toggleSave,
              child: Icon(
                _isSaved ? Icons.bookmark : Icons.bookmark_outline,
                color: _isSaved ? const Color(0xFF0091FF) : const Color(0xFF1E232C),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroImage(),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 25),
                  _buildStatsRow(),
                  const SizedBox(height: 20),
                  _buildMainTags(),
                  const SizedBox(height: 25),
                  // _buildSafetyTip(), // Removed - Safety Tip section
                  // const SizedBox(height: 30),
                  // _buildAboutSection(), // Commented out - About Company section
                  // const SizedBox(height: 30),
                  _buildJobDescription(),
                  const SizedBox(height: 24),
                  // InlineNativeAd(),
                  const SizedBox.shrink(),
                  const SizedBox(height: 24),
                  _buildRequiredSkills(),
                  const SizedBox(height: 30),
                  _buildInterviewProcess(),
                  const SizedBox(height: 100), // Space for button
                ],
              ),
            ),
          ],
        ),
      ),
      bottomSheet: _buildApplyButton(context),
    );
  }

  Future<void> _onApplyNowPressed() async {
    if (kIsWeb) {
      await _applyForJob(context);
      return;
    }
    // if (_isApplyRewardedAdLoading) return;
    // setState(() => _isApplyRewardedAdLoading = true);
    //
    // await RewardedAd.load(
    //   adUnitId: _rewardedAdUnitId,
    //   request: const AdRequest(),
    //   rewardedAdLoadCallback: RewardedAdLoadCallback(
    //     onAdLoaded: (RewardedAd ad) {
    //       if (!mounted) {
    //         ad.dispose();
    //         return;
    //       }
    //       setState(() => _isApplyRewardedAdLoading = false);
    //       var rewardEarned = false;
    //       ad.fullScreenContentCallback = FullScreenContentCallback(
    //         onAdDismissedFullScreenContent: (ad) {
    //           ad.dispose();
    //           if (!mounted) return;
    //           if (rewardEarned) {
    //             _applyForJob(context);
    //           } else {
    //             ScaffoldMessenger.of(context).showSnackBar(
    //               const SnackBar(
    //                 content: Text('Watch the full video to continue to apply.'),
    //               ),
    //             );
    //           }
    //         },
    //         onAdFailedToShowFullScreenContent: (ad, error) {
    //           ad.dispose();
    //           if (!mounted) return;
    //           ScaffoldMessenger.of(context).showSnackBar(
    //             SnackBar(content: Text('Could not show ad: ${error.message}')),
    //           );
    //           _applyForJob(context);
    //         },
    //       );
    //       ad.show(
    //         onUserEarnedReward: (ad, reward) {
    //           rewardEarned = true;
    //         },
    //       );
    //     },
    //     onAdFailedToLoad: (error) {
    //       if (!mounted) return;
    //       setState(() => _isApplyRewardedAdLoading = false);
    //       ScaffoldMessenger.of(context).showSnackBar(
    //         SnackBar(content: Text('Ad unavailable (${error.code}). Opening apply…')),
    //       );
    //       _applyForJob(context);
    //     },
    //   ),
    // );
    await _applyForJob(context);
  }

  Future<void> _applyForJob(BuildContext context) async {
    // Save the job when applying
    if (!_isSaved) {
      await SavedJobsService.saveJob(widget.job);
      await _checkIfSaved();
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

    if (widget.job.applyUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No apply URL provided for this job.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      if (context.mounted) {
        debugPrint('🌐 Opening apply URL from job detail: ${widget.job.applyUrl}');
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WebViewScreen(
              url: widget.job.applyUrl,
              title: 'Apply for ${widget.job.title}',
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening application: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildHeroImage() {
    final bool hasJobImage = widget.job.jobImage != null && widget.job.jobImage!.isNotEmpty;
    final bool hasCompanyLogo = widget.job.companyLogo != null && widget.job.companyLogo!.isNotEmpty;

    // If both images are missing, don't show the hero section at all to save space
    if (!hasJobImage && !hasCompanyLogo) {
      return const SizedBox.shrink();
    }

    return Stack(
      children: [
        if (hasJobImage)
          Container(
            height: 220,
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              image: DecorationImage(
                image: NetworkImage(widget.job.jobImage!),
                fit: BoxFit.cover,
              ),
            ),
          )
        else
          // Placeholder space if no job image but there IS a company logo
          Container(
            height: 100,
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: const Color(0xFF0091FF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        
        if (hasCompanyLogo)
          Positioned(
            bottom: hasJobImage ? 20 : 0, // Adjust position based on whether there's a background image
            left: 40,
            child: Container(
              height: 60,
              width: 60,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: Image.network(widget.job.companyLogo!, fit: BoxFit.cover),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.job.title,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E232C),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      widget.job.companyName,
                      style: TextStyle(color: const Color(0xFF0091FF), fontSize: 15),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (widget.job.companyVerified) ...[
                    const SizedBox(width: 5),
                    const Icon(Icons.verified, color: Color(0xFF0091FF), size: 16),
                  ],
                ],
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF0091FF).withOpacity(0.1), width: 3),
          ),
          child: Column(
            children: [
              Text(
                '${widget.job.matchPercentage}%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: const Color(0xFF0091FF),
                ),
              ),
              const Text(
                'Match',
                style: TextStyle(fontSize: 9, color: const Color(0xFF0091FF)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        _buildStatCard('SALARY', '${widget.job.salary.min} - ${widget.job.salary.max}'),
        const SizedBox(width: 12),
        _buildStatCard('EXP', '${widget.job.experience.min}-${widget.job.experience.max} Yrs'),
        const SizedBox(width: 12),
        _buildStatCard('LOC', widget.job.location),
      ],
    );
  }

  Widget _buildStatCard(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF1E232C),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainTags() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _buildTag(widget.job.jobType, Colors.grey[100]!, Colors.grey[800]!),
        _buildTag(widget.job.workMode, Colors.grey[100]!, Colors.grey[800]!),
        _buildTag(widget.job.hiringStatus, const Color(0xFFE8F8F0), const Color(0xFF2D9E64), icon: Icons.bolt),
      ],
    );
  }

  Widget _buildTag(String text, Color bg, Color textCol, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: textCol),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(color: textCol, fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // Widget _buildSafetyTip() {
  //   return Container(
  //     padding: const EdgeInsets.all(20),
  //     decoration: BoxDecoration(
  //       color: const Color(0xFFFFF7EA),
  //       borderRadius: BorderRadius.circular(20),
  //       border: Border.all(color: Colors.orange.withOpacity(0.1)),
  //     ),
  //     child: Row(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         const Icon(Icons.shield_outlined, color: Colors.orange, size: 24),
  //         const SizedBox(width: 15),
  //         Expanded(
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: const [
  //               Text(
  //                 'Safety Tip',
  //                 style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E232C)),
  //               ),
  //               SizedBox(height: 8),
  //               Text(
  //                 'Job Karo never asks for money. Do not pay for interviews or job offers. Report suspicious activity immediately.',
  //                 style: TextStyle(color: Color(0xFF8391A1), fontSize: 13, height: 1.5),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Widget _buildAboutSection() {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Text(
  //         'About ${widget.job.companyName}',
  //         style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E232C)),
  //       ),
  //       const SizedBox(height: 15),
  //       Container(
  //         padding: const EdgeInsets.all(24),
  //         decoration: BoxDecoration(
  //           color: Colors.white,
  //           borderRadius: BorderRadius.circular(24),
  //           boxShadow: [
  //             BoxShadow(
  //               color: Colors.black.withOpacity(0.03),
  //               blurRadius: 15,
  //               offset: const Offset(0, 8),
  //             ),
  //           ],
  //         ),
  //         child: Column(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             Text(
  //               widget.job.aboutCompany,
  //               style: const TextStyle(color: Color(0xFF8391A1), fontSize: 14, height: 1.6),
  //             ),
  //             const SizedBox(height: 15),
  //             Row(
  //               children: const [
  //                  Text(
  //                   'Read more',
  //                   style: TextStyle(color: Color(0xFF0091FF), fontWeight: FontWeight.bold),
  //                 ),
  //                 Icon(Icons.keyboard_arrow_down, color: Color(0xFF0091FF), size: 20),
  //               ],
  //             ),
  //           ],
  //         ),
  //       ),
  //     ],
  //   );
  // }

  Widget _buildJobDescription() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Job Description',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E232C)),
        ),
        const SizedBox(height: 15),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: widget.job.jobDescription.map((desc) => Padding(
              padding: EdgeInsets.only(
                bottom: desc == widget.job.jobDescription.last ? 0 : 12,
              ),
              child: _buildBulletPoint(desc),
            )).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildBulletPoint(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: const Icon(
            Icons.check,
            color: Color(0xFF2D9E64),
            size: 18,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            textAlign: TextAlign.left,
            style: const TextStyle(
              color: Color(0xFF1E232C),
              fontSize: 15,
              fontWeight: FontWeight.w500,
              height: 1.5,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRequiredSkills() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF0091FF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.code,
                color: Color(0xFF0091FF),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Required Skills',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E232C),
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                const Color(0xFFF0F4FF).withOpacity(0.3),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: const Color(0xFF0091FF).withOpacity(0.1),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0091FF).withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: widget.job.requiredSkills.map((skill) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0091FF),
                    Color(0xFF0066CC),
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0091FF).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      skill,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        letterSpacing: 0.2,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
            )).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildInterviewProcess() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Attend the interview Online',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E232C)),
        ),
        const SizedBox(height: 15),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: _isCheckingQuiz
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF0091FF),
                      ),
                    ),
                  ),
                )
              : _isQuizCompleted
                  ? Column(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Color(0xFF0091FF),
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Interview Completed',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E232C),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'You can now apply for this job',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF8391A1),
                      ),
                    ),
                  ],
                )
              : Column(
                  children: [
                    const Icon(
                      Icons.video_call,
                      color: Color(0xFF0091FF),
                      size: 48,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Attend the online interview to unlock job application',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF1E232C),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Score 60-70% to apply for this job',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF8391A1),
                      ),
                    ),
                    if (_interviewCooldownActive) ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF3E0),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFFB74D)),
                        ),
                        child: const Text(
                          'Today\'s interview attempt for this job is used. Try again tomorrow.\n'
                          'आज के लिए प्रयास समाप्त — कल फिर से आएं।',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: Color(0xFF5D4037),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _interviewCooldownActive ? null : _onAttendInterviewPressed,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0091FF),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                          disabledBackgroundColor: const Color(0xFFE8ECF4),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.video_call,
                              color: _interviewCooldownActive
                                  ? const Color(0xFF8391A1)
                                  : Colors.white,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _interviewCooldownActive ? 'Available tomorrow' : 'Attend Interview',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: _interviewCooldownActive
                                    ? const Color(0xFF8391A1)
                                    : Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildStep(int stepNumber, String title, String sub, bool hasMore) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              height: 35,
              width: 35,
              decoration: BoxDecoration(
                color: stepNumber == 1 ? const Color(0xFF0091FF) : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: stepNumber == 1 ? const Color(0xFF0091FF) : const Color(0xFFE8ECF4), width: 2),
              ),
              child: Center(
                child: Text(
                  '$stepNumber',
                  style: TextStyle(
                    color: stepNumber == 1 ? Colors.white : const Color(0xFF8391A1),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            if (hasMore)
              Container(
                width: 2,
                height: 40,
                color: const Color(0xFFE8ECF4),
              ),
          ],
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E232C)),
              ),
              const SizedBox(height: 4),
              Text(
                sub,
                style: const TextStyle(color: Color(0xFF8391A1), fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildApplyButton(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: _isQuizCompleted ? () => _onApplyNowPressed() : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: _isQuizCompleted
                ? const Color(0xFF0091FF)
                : const Color(0xFFE8ECF4),
            disabledBackgroundColor: _isQuizCompleted
                ? const Color(0xFF0091FF)
                : const Color(0xFFE8ECF4),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 0,
          ),
          // child: _isQuizCompleted && _isApplyRewardedAdLoading
          //     ? const SizedBox(
          //         height: 24,
          //         width: 24,
          //         child: CircularProgressIndicator(
          //           strokeWidth: 2,
          //           color: Colors.white,
          //         ),
          //       )
          //     :
          child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!_isQuizCompleted) ...[
                      const Icon(Icons.lock, color: Color(0xFF8391A1), size: 20),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      _isQuizCompleted ? 'Apply Now' : 'Complete Interview to Apply',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _isQuizCompleted ? Colors.white : const Color(0xFF8391A1),
                      ),
                    ),
                    if (_isQuizCompleted) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, color: Colors.white, size: 20),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
