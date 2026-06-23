import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'dart:io';
import 'dart:async';
import '../services/quiz_service.dart';
import 'webview_screen.dart';

class QuizScreen extends StatefulWidget {
  final List<String> jobSkills;
  final String jobId;
  final String language; // 'english' or 'hindi'
  final String applyUrl;
  final String jobTitle;
  final Function(bool passed) onQuizCompleted;

  const QuizScreen({
    super.key,
    required this.jobSkills,
    required this.jobId,
    required this.language,
    required this.applyUrl,
    required this.jobTitle,
    required this.onQuizCompleted,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with WidgetsBindingObserver {
  static const int _secondsPerQuestion = 10;

  List<QuizQuestion>? _questions;
  int _currentQuestionIndex = 0;
  Map<int, int> _userAnswers = {};
  bool _isLoading = true;
  String? _errorMessage;
  bool _quizCompleted = false;
  double? _score;
  int _loadingTextIndex = 0;
  Timer? _loadingTextTimer;
  Timer? _questionTimer;
  int _secondsRemaining = _secondsPerQuestion;
  // bool _isRetakeRewardedAdLoading = false;
  // bool _isApplyRewardedAdLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadQuestions();
    _preventScreenshots();
    _startLoadingTextAnimation();
  }

  void _startLoadingTextAnimation() {
    _loadingTextTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted && _isLoading) {
        setState(() {
          _loadingTextIndex = (_loadingTextIndex + 1) % _loadingMessages.length;
        });
      } else {
        timer.cancel();
      }
    });
  }

  final List<String> _loadingMessages = [
    'Preparing your personalized interview questions...',
    'Analyzing job requirements and skills...',
    'Setting up the interview environment...',
    'Get ready! Prepare yourself for the interview...',
    'Almost ready! Review your skills and experience...',
    'Finalizing interview questions based on job role...',
  ];

  @override
  void dispose() {
    _loadingTextTimer?.cancel();
    _questionTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _allowScreenshots();
    super.dispose();
  }

  void _cancelQuestionTimer() {
    _questionTimer?.cancel();
    _questionTimer = null;
  }

  void _restartQuestionTimer() {
    _cancelQuestionTimer();
    if (_quizCompleted || _isLoading || _questions == null || _questions!.isEmpty) {
      return;
    }
    _secondsRemaining = _secondsPerQuestion;
    _questionTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _quizCompleted || _questions == null) {
        t.cancel();
        return;
      }
      setState(() {
        _secondsRemaining--;
      });
      if (_secondsRemaining <= 0) {
        t.cancel();
        _questionTimer = null;
        _onQuestionTimeUp();
      }
    });
  }

  void _onQuestionTimeUp() {
    if (!mounted || _quizCompleted || _questions == null) return;
    _nextQuestion();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      // Prevent screenshots when app goes to background
      _preventScreenshots();
    }
  }

  void _preventScreenshots() {
    if (Platform.isAndroid) {
      // For Android, we'll use system navigation to prevent screenshots
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }
    // Note: Full screenshot blocking requires native code or plugins
  }

  void _allowScreenshots() {
    if (Platform.isAndroid) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
  }

  Future<void> _loadQuestions() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final questions = await QuizService.getQuizQuestions(
        widget.jobSkills,
        widget.language,
      );
      
      if (mounted) {
        setState(() {
          _questions = questions;
          _isLoading = false;
          _secondsRemaining = _secondsPerQuestion;
        });
        _restartQuestionTimer();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load interview questions. Please try again.';
        });
      }
    }
  }

  void _selectAnswer(int optionIndex) {
    setState(() {
      _userAnswers[_currentQuestionIndex] = optionIndex;
    });
  }

  void _nextQuestion() {
    _cancelQuestionTimer();
    if (_currentQuestionIndex < (_questions?.length ?? 0) - 1) {
      setState(() {
        _currentQuestionIndex++;
        _secondsRemaining = _secondsPerQuestion;
      });
      _restartQuestionTimer();
    } else {
      _submitQuiz();
    }
  }

  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      _cancelQuestionTimer();
      setState(() {
        _currentQuestionIndex--;
        _secondsRemaining = _secondsPerQuestion;
      });
      _restartQuestionTimer();
    }
  }

  void _openApplyFlow() {
    if (!mounted) return;
    if (widget.applyUrl.isNotEmpty) {
      debugPrint('🌐 Opening apply URL: ${widget.applyUrl}');
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => WebViewScreen(
            url: widget.applyUrl,
            title: 'Apply for ${widget.jobTitle}',
          ),
        ),
      ).then((_) {
        if (mounted) Navigator.pop(context);
      });
    } else {
      debugPrint('⚠️ No apply URL available for job: ${widget.jobTitle}');
      Navigator.pop(context);
    }
  }

  Future<void> _onApplyNowPressed() async {
    if (kIsWeb) {
      _openApplyFlow();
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
    //             _openApplyFlow();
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
    //           _openApplyFlow();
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
    //       _openApplyFlow();
    //     },
    //   ),
    // );
    _openApplyFlow();
  }

  void _submitQuiz() {
    if (_questions == null) return;
    _cancelQuestionTimer();

    int correctAnswers = 0;
    for (int i = 0; i < _questions!.length; i++) {
      if (_userAnswers[i] == _questions![i].correctAnswer) {
        correctAnswers++;
      }
    }

    final score = (correctAnswers / _questions!.length) * 100;
    final passed = score >= 60;

    setState(() {
      _score = score;
      _quizCompleted = true;
    });

    widget.onQuizCompleted(passed);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _quizCompleted,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !_quizCompleted) {
          _showExitDialog();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FD),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0.5,
          leading: _quizCompleted
              ? IconButton(
                  icon: const Icon(Icons.arrow_back, color: Color(0xFF1E232C)),
                  onPressed: () => Navigator.pop(context),
                )
              : null,
          title: Text(
            _quizCompleted ? 'Interview Results' : 'Attend Interview',
            style: const TextStyle(
              color: Color(0xFF1E232C),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
        ),
        body: _isLoading
            ? _buildLoadingView()
            : _errorMessage != null
                ? _buildErrorView()
                : _quizCompleted
                    ? _buildResultsView()
                    : _buildQuizView(),
      ),
    );
  }

  Widget _buildLoadingView() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFF8F9FD),
            Colors.white,
            const Color(0xFFF0F4FF),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated interview icon with pulsing effect
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(seconds: 2),
              curve: Curves.easeInOut,
              onEnd: () {
                if (mounted) {
                  setState(() {});
                }
              },
              builder: (context, value, child) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer pulsing ring
                    Transform.scale(
                      scale: 1.0 + (value * 0.3),
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF0091FF).withOpacity(0.1 * (1 - value)),
                        ),
                      ),
                    ),
                    // Main icon container
                    Transform.scale(
                      scale: 0.85 + (value * 0.15),
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              const Color(0xFF0091FF),
                              const Color(0xFF0066CC),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0091FF).withOpacity(0.4),
                              blurRadius: 25,
                              spreadRadius: 8,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.video_call,
                          color: Colors.white,
                          size: 50,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 40),
            // Animated progress bar loader
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                children: [
                  // Progress bar container
                  Container(
                    height: 12,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: const Color(0xFFE8ECF4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: const Duration(seconds: 60),
                      curve: Curves.easeInOut,
                      onEnd: () {
                        if (mounted && _isLoading) {
                          setState(() {});
                        }
                      },
                      builder: (context, value, child) {
                        return Stack(
                          children: [
                            // Background
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: const Color(0xFFE8ECF4),
                              ),
                            ),
                            // Animated progress fill
                            FractionallySizedBox(
                              widthFactor: value,
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF0091FF),
                                      Color(0xFF0066CC),
                                      Color(0xFF0091FF),
                                    ],
                                    stops: [0.0, 0.5, 1.0],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF0091FF).withOpacity(0.5),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    gradient: LinearGradient(
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                      colors: [
                                        Colors.white.withOpacity(0.3),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Progress percentage
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(seconds: 60),
                    curve: Curves.easeInOut,
                    builder: (context, value, child) {
                      return Text(
                        '${(value * 100).toInt()}%',
                        style: TextStyle(
                          color: Color.lerp(
                            const Color(0xFF8391A1),
                            const Color(0xFF0091FF),
                            value,
                          ),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            // Main title with fade animation
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: Text(
                'Preparing Your Interview',
                key: ValueKey(_loadingTextIndex),
                style: const TextStyle(
                  color: Color(0xFF1E232C),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Dynamic rotating subtitle
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 0.3),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Text(
                _loadingMessages[_loadingTextIndex],
                key: ValueKey(_loadingTextIndex),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF0091FF),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 40),
            // Animated progress dots with wave effect
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: Duration(milliseconds: 800 + (index * 150)),
                  curve: Curves.easeInOut,
                  builder: (context, value, child) {
                    final delay = (index * 0.2) % 1.0;
                    final animatedValue = ((value + delay) % 1.0);
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      width: 10 + (animatedValue * 4),
                      height: 10 + (animatedValue * 4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF0091FF),
                            const Color(0xFF0066CC),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF0091FF).withOpacity(0.5),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    );
                  },
                );
              }),
            ),
            const SizedBox(height: 50),
            // Preparation tips card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 30),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0091FF).withOpacity(0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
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
                          Icons.lightbulb_outline,
                          color: Color(0xFF0091FF),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'While we prepare, review your skills and experience!',
                          style: TextStyle(
                            color: Color(0xFF1E232C),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 64),
            const SizedBox(height: 16),
            Text(
              _errorMessage ?? 'An error occurred',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF1E232C), fontSize: 16),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadQuestions,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0091FF),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuizView() {
    if (_questions == null || _questions!.isEmpty) {
      return _buildErrorView();
    }

    final question = _questions![_currentQuestionIndex];
    final selectedAnswer = _userAnswers[_currentQuestionIndex];
    final progress = (_currentQuestionIndex + 1) / _questions!.length;

    return Column(
      children: [
        // Progress bar
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0091FF).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Question ${_currentQuestionIndex + 1}',
                          style: const TextStyle(
                            color: Color(0xFF0091FF),
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'of ${_questions!.length}',
                        style: const TextStyle(
                          color: Color(0xFF8391A1),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0091FF), Color(0xFF0066CC)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0091FF).withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      '${((_currentQuestionIndex + 1) / _questions!.length * 100).toInt()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(
                    Icons.timer_outlined,
                    size: 18,
                    color: _secondsRemaining <= 3
                        ? const Color(0xFFE53935)
                        : const Color(0xFF8391A1),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$_secondsRemaining s',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: _secondsRemaining <= 3
                          ? const Color(0xFFE53935)
                          : const Color(0xFF1E232C),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: _secondsRemaining / _secondsPerQuestion,
                        backgroundColor: const Color(0xFFE8ECF4),
                        color: _secondsRemaining <= 3
                            ? const Color(0xFFE53935)
                            : const Color(0xFF0091FF),
                        minHeight: 6,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Animated progress bar
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: progress),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                builder: (context, animatedProgress, child) {
                  return Container(
                    height: 10,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: const Color(0xFFE8ECF4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        // Background
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: const Color(0xFFE8ECF4),
                          ),
                        ),
                        // Progress fill with gradient
                        FractionallySizedBox(
                          widthFactor: animatedProgress,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF0091FF),
                                  Color(0xFF0066CC),
                                ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF0091FF).withOpacity(0.4),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // Question card
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        question.question,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E232C),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ...question.options.asMap().entries.map((entry) {
                        final index = entry.key;
                        final option = entry.value;
                        final isSelected = selectedAnswer == index;

                        return GestureDetector(
                          onTap: () => _selectAnswer(index),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF0091FF).withOpacity(0.1)
                                  : const Color(0xFFF7F8FA),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF0091FF)
                                    : const Color(0xFFE8ECF4),
                                width: isSelected ? 2 : 1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isSelected
                                        ? const Color(0xFF0091FF)
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: isSelected
                                          ? const Color(0xFF0091FF)
                                          : const Color(0xFF8391A1),
                                      width: 2,
                                    ),
                                  ),
                                  child: isSelected
                                      ? const Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 16,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    option,
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: isSelected
                                          ? const Color(0xFF1E232C)
                                          : const Color(0xFF8391A1),
                                      fontWeight: isSelected
                                          ? FontWeight.w500
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // Navigation buttons
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Row(
            children: [
              if (_currentQuestionIndex > 0)
                Expanded(
                  child: OutlinedButton(
                    onPressed: _previousQuestion,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Color(0xFF0091FF)),
                    ),
                    child: const Text(
                      'Previous',
                      style: TextStyle(color: Color(0xFF0091FF)),
                    ),
                  ),
                ),
              if (_currentQuestionIndex > 0) const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: selectedAnswer != null ? _nextQuestion : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0091FF),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    disabledBackgroundColor: const Color(0xFFE8ECF4),
                  ),
                  child: Text(
                    _currentQuestionIndex == (_questions!.length - 1)
                        ? 'Submit Interview'
                        : 'Next',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResultsView() {
    final passed = _score != null && _score! >= 60;
    final correctAnswers = _userAnswers.entries
        .where((e) => _questions != null &&
            e.value == _questions![e.key].correctAnswer)
        .length;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (passed ? Colors.green : Colors.red).withOpacity(0.2),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Icon(
                passed ? Icons.check_circle : Icons.cancel,
                color: passed ? Colors.green : Colors.red,
                size: 80,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              passed ? 'Interview Passed!' : 'Interview Failed',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: passed ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Score: ${_score?.toStringAsFixed(1)}%',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E232C),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Correct Answers: $correctAnswers / ${_questions?.length ?? 0}',
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF8391A1),
              ),
            ),
            const SizedBox(height: 32),
            if (passed)
              Column(
                children: [
                  const Text(
                    'You can now apply for this job!',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF0091FF),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    // onPressed: _isApplyRewardedAdLoading ? null : _onApplyNowPressed,
                    onPressed: _onApplyNowPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0091FF),
                      disabledBackgroundColor: const Color(0xFF0091FF),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    // child: _isApplyRewardedAdLoading
                    //     ? const SizedBox(
                    //         height: 22,
                    //         width: 22,
                    //         child: CircularProgressIndicator(
                    //           strokeWidth: 2,
                    //           color: Colors.white,
                    //         ),
                    //       )
                    //     :
                    child: const Text(
                            'Apply Now',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ],
              )
            else
              Column(
                children: [
                  const Text(
                    'You need to score at least 60% to apply.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF8391A1),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'You can take this job\'s interview again from tomorrow.\n'
                    'कल इस जॉब का इंटरव्यू फिर से दे सकते हैं।',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.45,
                      color: Color(0xFF1E232C),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0091FF),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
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

  void _showExitDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exit Interview?'),
        content: const Text(
          'Are you sure you want to exit? Your progress will be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text(
              'Exit',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
