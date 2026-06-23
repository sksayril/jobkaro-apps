import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import '../models/resume_model.dart';
import 'resume_builder_screen.dart';
import '../widgets/resume_templates/modern_executive_template.dart';
import '../widgets/resume_templates/classic_professional_template.dart';
import '../widgets/resume_templates/minimalist_clean_template.dart';
import '../widgets/resume_templates/creative_portfolio_template.dart';
import '../widgets/resume_templates/software_engineer_template.dart';
import '../widgets/resume_templates/bold_statement_template.dart';
import '../widgets/resume_templates/elegant_serif_template.dart';
import '../widgets/resume_templates/corporate_blue_template.dart';
import '../widgets/resume_templates/compact_grid_template.dart';
import '../widgets/resume_templates/designer_special_template.dart';
import '../services/rewarded_category_ad.dart';

class ResumePreviewScreen extends StatefulWidget {
  final ResumeData resumeData;
  final TemplateInfo template;

  const ResumePreviewScreen({
    super.key,
    required this.resumeData,
    required this.template,
  });

  @override
  State<ResumePreviewScreen> createState() => _ResumePreviewScreenState();
}

class _ResumePreviewScreenState extends State<ResumePreviewScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();

  @override
  void initState() {
    super.initState();
    preloadCategoryRewardedAd();
  }

  /// Rewarded ad (shared preloaded pool), then runs [task]. Web runs [task] only.
  void _runRewardedThen(Future<void> Function() task) {
    if (kIsWeb) {
      unawaited(task());
      return;
    }
    showRewardedAdThenContinue(() {
      unawaited(task());
    });
  }

  Future<void> _saveAsPdf() async {
    final image = await _screenshotController.capture(pixelRatio: 3.0);
    if (image == null) return;
    
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (pw.Context context) {
          return pw.Center(
            child: pw.Image(
              pw.MemoryImage(image),
              width: PdfPageFormat.a4.width,
              height: PdfPageFormat.a4.height,
              fit: pw.BoxFit.contain,
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  Future<void> _saveAsImage() async {
    final image = await _screenshotController.capture(pixelRatio: 3.0);
    if (image != null) {
      final directory = await getApplicationDocumentsDirectory();
      final imagePath = await File('${directory.path}/resume_${DateTime.now().millisecondsSinceEpoch}.png').create();
      await imagePath.writeAsBytes(image);
      
      // Share or notify user
      await Share.shareXFiles([XFile(imagePath.path)], text: 'My Resume');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Preview Resume',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: widget.template.accentColor,
        elevation: 0,
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: FittedBox(
                          fit: BoxFit.contain,
                          alignment: Alignment.topCenter,
                          child: Screenshot(
                            controller: _screenshotController,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  )
                                ],
                              ),
                              child: SizedBox(
                                width: 595, // Set stable width for all templates
                                child: _buildSelectedTemplate(),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // Bottom Actions Section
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
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildActionButton(
                      icon: Icons.edit,
                      label: 'Edit',
                      color: const Color(0xFF0091FF), // Bright Blue
                      onPressed: () => Navigator.pop(context),
                    ),
                    _buildActionButton(
                      icon: Icons.picture_as_pdf,
                      label: 'Save PDF',
                      color: const Color(0xFFE53935), // Red
                      onPressed: () => _runRewardedThen(_saveAsPdf),
                    ),
                    _buildActionButton(
                      icon: Icons.image,
                      label: 'Save Image',
                      color: const Color(0xFF4CAF50), // Green
                      onPressed: () => _runRewardedThen(_saveAsImage),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback? onPressed,
  }) {
    final bool enabled = onPressed != null;
    final Color effectiveColor = enabled ? color : color.withValues(alpha: 0.4);
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: effectiveColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: effectiveColor.withValues(alpha: 0.5)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: effectiveColor, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: effectiveColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedTemplate() {
    switch (widget.template.id) {
      case 'modern_1':
      case 'modern_executive_2':
        return ModernExecutiveTemplate(
          data: widget.resumeData,
          accentColor: widget.template.accentColor,
        );
      case 'classic_1':
        return ClassicProfessionalTemplate(
          data: widget.resumeData,
          accentColor: widget.template.accentColor,
        );
      case 'minimal_1':
        return MinimalistCleanTemplate(
          data: widget.resumeData,
          accentColor: widget.template.accentColor,
        );
      case 'creative_1':
        return CreativePortfolioTemplate(
          data: widget.resumeData,
          accentColor: widget.template.accentColor,
        );
      case 'tech_1':
        return SoftwareEngineerTemplate(
          data: widget.resumeData,
          accentColor: widget.template.accentColor,
        );
      case 'bold_1':
        return BoldStatementTemplate(
          data: widget.resumeData,
          accentColor: widget.template.accentColor,
        );
      case 'elegant_1':
        return ElegantSerifTemplate(
          data: widget.resumeData,
          accentColor: widget.template.accentColor,
        );
      case 'corporate_1':
        return CorporateBlueTemplate(
          data: widget.resumeData,
          accentColor: widget.template.accentColor,
        );
      case 'compact_1':
        return CompactGridTemplate(
          data: widget.resumeData,
          accentColor: widget.template.accentColor,
        );
      case 'designer_1':
        return DesignerSpecialTemplate(
          data: widget.resumeData,
          accentColor: widget.template.accentColor,
        );
      default:
        return ModernExecutiveTemplate(
          data: widget.resumeData,
          accentColor: widget.template.accentColor,
        );
    }
  }
}
