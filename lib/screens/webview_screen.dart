import 'dart:async';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class WebViewScreen extends StatefulWidget {
  final String url;
  final String title;

  const WebViewScreen({
    super.key,
    required this.url,
    this.title = 'Loading...',
  });

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  WebViewController? _controller;
  bool _isLoading = true;
  late String _pageTitle;
  String? _errorMessage;
  Timer? _timeoutTimer;
  int _retryCount = 0;
  String? _currentUrl;
  static const int _maxRetries = 3;
  static const Duration _timeoutDuration = Duration(seconds: 30);
  
  @override
  void initState() {
    super.initState();
    _pageTitle = widget.title;
    _initializeWebView();
  }
  
  String _sanitizeUrl(String url) {
    if (url.isEmpty) return url;
    
    // Trim whitespace
    url = url.trim();
    
    // Remove any leading/trailing quotes
    if (url.startsWith('"') || url.startsWith("'")) {
      url = url.substring(1);
    }
    if (url.endsWith('"') || url.endsWith("'")) {
      url = url.substring(0, url.length - 1);
    }
    
    // If URL doesn't start with http:// or https://, add https://
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      // Check if it looks like a domain
      if (url.contains('.') && !url.contains(' ')) {
        url = 'https://$url';
      } else {
        // If it doesn't look like a valid URL, return as is for error handling
        return url;
      }
    }
    
    return url;
  }
  
  
  void _initializeWebView({bool isRetry = false}) {
    try {
      final sanitizedUrl = _sanitizeUrl(widget.url);
      _currentUrl = sanitizedUrl; // Store for use in error handlers
      
      // Validate URL
      final uri = Uri.tryParse(sanitizedUrl);
      if (uri == null || (!uri.hasScheme || (!uri.scheme.startsWith('http')))) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _errorMessage = 'Invalid URL format. Please check the link.';
          });
        }
        return;
      }
      
      // Set a proper user agent for release builds
      final userAgent = 'Mozilla/5.0 (Linux; Android 10; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.120 Mobile Safari/537.36';
      
      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..enableZoom(true)
        ..setBackgroundColor(Colors.white)
        ..setUserAgent(userAgent)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageStarted: (String url) {
              _timeoutTimer?.cancel();
              // Set timeout for page loading
              _timeoutTimer = Timer(_timeoutDuration, () {
                if (mounted && _isLoading) {
                  setState(() {
                    _isLoading = false;
                    _errorMessage = 'Connection timeout. The page is taking too long to load. Please check your internet connection and try again.';
                  });
                }
              });
              
              if (mounted) {
                setState(() {
                  _isLoading = true;
                  _errorMessage = null;
                });
              }
            },
            onPageFinished: (String url) async {
              _timeoutTimer?.cancel();
              if (mounted) {
                setState(() {
                  _isLoading = false;
                  _retryCount = 0; // Reset retry count on success
                });
                // Get page title
                try {
                  final title = await _controller?.getTitle();
                  if (title != null && title.isNotEmpty && mounted) {
                    setState(() {
                      _pageTitle = title;
                    });
                  }
                } catch (e) {
                  debugPrint('Error getting page title: $e');
                }
              }
            },
            onWebResourceError: (WebResourceError error) {
              _timeoutTimer?.cancel();
              debugPrint('WebView error: ${error.description} (Code: ${error.errorCode})');
              
              String errorMsg = error.description;
              bool shouldOpenExternally = false;
              
              // Handle specific error codes
              if (error.errorCode == -2 || error.description.contains('ERR_CONNECTION_REFUSED')) {
                errorMsg = 'Connection refused. Trying to open in external browser...';
                shouldOpenExternally = true;
              } else if (error.errorCode == -6 || error.description.contains('ERR_NAME_NOT_RESOLVED')) {
                errorMsg = 'Unable to resolve the website address. Trying to open in external browser...';
                shouldOpenExternally = true;
              } else if (error.errorCode == -8 || error.description.contains('ERR_CONNECTION_TIMED_OUT')) {
                errorMsg = 'Connection timed out. Trying to open in external browser...';
                shouldOpenExternally = true;
              } else if (error.errorCode == -21 || error.description.contains('ERR_NETWORK_CHANGED')) {
                errorMsg = 'Network connection changed. Trying to open in external browser...';
                shouldOpenExternally = true;
              }
              
              if (mounted) {
                if (shouldOpenExternally && _currentUrl != null) {
                  // Try to open in external browser as fallback
                  _openInExternalBrowser(_currentUrl!);
                } else {
                  setState(() {
                    _isLoading = false;
                    _errorMessage = 'Failed to load page: $errorMsg';
                  });
                }
              }
            },
            onNavigationRequest: (NavigationRequest request) {
              // Allow all navigation within the WebView - keep everything in-app
              return NavigationDecision.navigate;
            },
          ),
        )
        ..loadRequest(uri);
    } catch (e) {
      _timeoutTimer?.cancel();
      debugPrint('Error initializing WebView: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to initialize browser. Please try again.';
        });
      }
    }
  }
  
  Future<void> _reloadPage() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
        _retryCount = 0;
      });
      
      if (_controller != null) {
        await _controller!.reload();
      } else {
        _initializeWebView();
      }
    } catch (e) {
      debugPrint('Error reloading page: $e');
      _initializeWebView();
    }
  }
  
  Future<void> _retryWithDelay() async {
    if (_retryCount < _maxRetries) {
      _retryCount++;
      setState(() {
        _errorMessage = null;
        _isLoading = true;
      });
      // Wait a bit longer between retries
      await Future.delayed(Duration(milliseconds: 1000 * _retryCount));
      _initializeWebView(isRetry: true);
    } else {
      // After max retries, try opening in external browser
      final sanitizedUrl = _sanitizeUrl(widget.url);
      _openInExternalBrowser(sanitizedUrl);
    }
  }
  
  Future<void> _openInExternalBrowser(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        // Close this screen since we opened in external browser
        if (mounted) {
          Navigator.pop(context);
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _errorMessage = 'Unable to open the link. Please check your internet connection and try again.';
          });
        }
      }
    } catch (e) {
      debugPrint('Error opening URL in external browser: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Unable to open the link. Please check your internet connection and try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E232C)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _pageTitle,
          style: const TextStyle(
            color: Color(0xFF1E232C),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (_controller != null)
            IconButton(
              icon: const Icon(Icons.refresh, color: Color(0xFF0091FF)),
              onPressed: _reloadPage,
              tooltip: 'Refresh',
            ),
        ],
      ),
      body: _errorMessage != null
          ? _buildErrorView()
          : _controller == null
              ? _buildLoadingView()
              : Stack(
                  children: [
                    WebViewWidget(controller: _controller!),
                    if (_isLoading) _buildLoadingView(),
                  ],
                ),
    );
  }
  
  Widget _buildLoadingView() {
    return Container(
      color: Colors.white,
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: Color(0xFF0091FF),
            ),
            SizedBox(height: 16),
            Text(
              'Loading...',
              style: TextStyle(
                color: Color(0xFF8391A1),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildErrorView() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(20),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage ?? 'Failed to load page',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF1E232C),
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _retryCount = 0; // Reset retry count
                    });
                    _retryWithDelay();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0091FF),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    final sanitizedUrl = _sanitizeUrl(widget.url);
                    _openInExternalBrowser(sanitizedUrl);
                  },
                  icon: const Icon(Icons.open_in_browser),
                  label: const Text('Open in Browser'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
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
  
  @override
  void dispose() {
    _timeoutTimer?.cancel();
    _controller = null;
    super.dispose();
  }
}
