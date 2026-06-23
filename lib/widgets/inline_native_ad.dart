import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
// import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Small template native ad; unit id from AdMob dashboard.
/// Do not use `const InlineNativeAd()` if more than one appears on screen—each
/// placement needs a non-const instance so [NativeAd] is not shared.
class InlineNativeAd extends StatefulWidget {
  const InlineNativeAd({super.key});

  @override
  State<InlineNativeAd> createState() => _InlineNativeAdState();
}

class _InlineNativeAdState extends State<InlineNativeAd> {
  // static const String _nativeAdUnitId = 'ca-app-pub-3422720384917984/4442468268';
  /// Small template is shorter than 160px; a tall slot leaves empty gray under the creative.
  static const double _slotHeight = 120.0;

  // NativeAd? _nativeAd;
  // bool _nativeAdIsLoaded = false;
  // bool _adLoadFailed = false;

  @override
  void initState() {
    super.initState();
    // _loadAd();
  }

  // void _loadAd() {
  //   if (kIsWeb) return;
  //
  //   _nativeAd = NativeAd(
  //     adUnitId: _nativeAdUnitId,
  //     listener: NativeAdListener(
  //       onAdLoaded: (ad) {
  //         if (!mounted) return;
  //         setState(() {
  //           _nativeAdIsLoaded = true;
  //         });
  //       },
  //       onAdFailedToLoad: (ad, error) {
  //         ad.dispose();
  //         if (!mounted) return;
  //         setState(() {
  //           _adLoadFailed = true;
  //           _nativeAdIsLoaded = false;
  //         });
  //       },
  //     ),
  //     request: const AdRequest(),
  //     nativeTemplateStyle: NativeTemplateStyle(
  //       templateType: TemplateType.small,
  //       mainBackgroundColor: Colors.white,
  //       cornerRadius: 20.0,
  //     ),
  //   )..load();
  // }

  @override
  void dispose() {
    // _nativeAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // if (kIsWeb || _adLoadFailed) {
    //   return const SizedBox.shrink();
    // }
    return const SizedBox.shrink();

    // return LayoutBuilder(
    //   builder: (context, constraints) {
    //     final double w = constraints.maxWidth;
    //
    //     if (!_nativeAdIsLoaded || _nativeAd == null) {
    //       return ClipRRect(
    //         borderRadius: BorderRadius.circular(20),
    //         child: SizedBox(
    //           width: w,
    //           height: _slotHeight,
    //           child: Container(
    //             color: Colors.white,
    //             alignment: Alignment.center,
    //             child: const SizedBox(
    //               width: 24,
    //               height: 24,
    //               child: CircularProgressIndicator(strokeWidth: 2),
    //             ),
    //           ),
    //         ),
    //       );
    //     }
    //
    //     return ClipRRect(
    //       borderRadius: BorderRadius.circular(20),
    //       child: SizedBox(
    //         width: w,
    //         height: _slotHeight,
    //         child: AdWidget(ad: _nativeAd!),
    //       ),
    //     );
    //   },
    // );
  }
}

/// Medium-rectangle style native ad (IAB ~300×250) using [TemplateType.medium].
/// Avoid `const` when multiple instances can exist on the same route.
/// [maxWidth] caps width so the slot does not stretch edge-to-edge on phones.
class InlineNativeAdMedium extends StatefulWidget {
  const InlineNativeAdMedium({
    super.key,
    this.maxWidth = 260,
    this.height = 250,
  });

  /// Upper bound for slot width (IAB medium rectangle is 300×250; narrower looks better inline).
  final double maxWidth;

  /// Slot height; use a lower value (e.g. 200) to reduce vertical space in dense layouts like quizzes.
  final double height;

  @override
  State<InlineNativeAdMedium> createState() => _InlineNativeAdMediumState();
}

class _InlineNativeAdMediumState extends State<InlineNativeAdMedium> {
  // static const String _nativeAdUnitId = 'ca-app-pub-3422720384917984/4442468268';

  // NativeAd? _nativeAd;
  // bool _nativeAdIsLoaded = false;
  // bool _adLoadFailed = false;

  @override
  void initState() {
    super.initState();
    // _loadAd();
  }

  // void _loadAd() {
  //   if (kIsWeb) return;
  //
  //   _nativeAd = NativeAd(
  //     adUnitId: _nativeAdUnitId,
  //     listener: NativeAdListener(
  //       onAdLoaded: (ad) {
  //         if (!mounted) return;
  //         setState(() {
  //           _nativeAdIsLoaded = true;
  //         });
  //       },
  //       onAdFailedToLoad: (ad, error) {
  //         ad.dispose();
  //         if (!mounted) return;
  //         setState(() {
  //           _adLoadFailed = true;
  //           _nativeAdIsLoaded = false;
  //         });
  //       },
  //     ),
  //     request: const AdRequest(),
  //     nativeTemplateStyle: NativeTemplateStyle(
  //       templateType: TemplateType.medium,
  //       mainBackgroundColor: Colors.white,
  //       cornerRadius: 20.0,
  //     ),
  //   )..load();
  // }

  @override
  void dispose() {
    // _nativeAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // if (kIsWeb || _adLoadFailed) {
    //   return const SizedBox.shrink();
    // }
    return const SizedBox.shrink();

    // return LayoutBuilder(
    //   builder: (context, constraints) {
    //     final double inner = math.max(constraints.maxWidth - 16, 0);
    //     final double w = math.min(inner, widget.maxWidth);
    //
    //     Widget slot(Widget child) {
    //       return Center(
    //         child: ClipRRect(
    //           borderRadius: BorderRadius.circular(20),
    //           clipBehavior: Clip.hardEdge,
    //           child: SizedBox(
    //             width: w,
    //             height: widget.height,
    //             child: child,
    //           ),
    //         ),
    //       );
    //     }
    //
    //     if (!_nativeAdIsLoaded || _nativeAd == null) {
    //       return slot(
    //         Container(
    //           color: Colors.white,
    //           alignment: Alignment.center,
    //           child: const SizedBox(
    //             width: 24,
    //             height: 24,
    //             child: CircularProgressIndicator(strokeWidth: 2),
    //           ),
    //         ),
    //       );
    //     }
    //
    //     return slot(AdWidget(ad: _nativeAd!));
    //   },
    // );
  }
}
