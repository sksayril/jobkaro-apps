import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../services/rewarded_category_ad.dart';
import 'resume_editor_screen.dart';
import 'main_navigation_screen.dart';

class ResumeBuilderScreen extends StatefulWidget {
  const ResumeBuilderScreen({super.key});

  @override
  State<ResumeBuilderScreen> createState() => _ResumeBuilderScreenState();
}

class _ResumeBuilderScreenState extends State<ResumeBuilderScreen> {
  final List<TemplateInfo> templates = [
    TemplateInfo(
      id: 'modern_1',
      name: 'Modern Executive',
      image: 'assets/resumetemplates/modern_exec_simple_1772959402797.png',
      accentColor: const Color(0xFF1B3B5A),
      isPremium: false,
      category: 'Modern',
    ),
    TemplateInfo(
      id: 'modern_executive_2',
      name: 'Executive Elite',
      image: 'assets/resumetemplates/modern_exec_template_1772958653690.png',
      accentColor: const Color(0xFF1B3B5A),
      isPremium: true,
      category: 'Modern',
    ),
    TemplateInfo(
      id: 'classic_1',
      name: 'Classic Professional',
      image: 'assets/resumetemplates/classic_prof_template_1772958673316.png',
      accentColor: Colors.black,
      isPremium: false,
      category: 'Professional',
    ),
    TemplateInfo(
      id: 'minimal_1',
      name: 'Minimalist Clean',
      image: 'assets/resumetemplates/minimal_preview_final_1772958805134.png',
      accentColor: Colors.grey[800]!,
      isPremium: false,
      category: 'Professional',
    ),
    TemplateInfo(
      id: 'creative_1',
      name: 'Creative Portfolio',
      image: 'assets/resumetemplates/creative_portfolio_template_1772958695970.png',
      accentColor: Colors.purple,
      isPremium: false,
      category: 'Creative',
    ),
    TemplateInfo(
      id: 'tech_1',
      name: 'Software Engineer',
      image: 'assets/resumetemplates/tech_dev_template_1772958713134.png',
      accentColor: Colors.teal,
      isPremium: false,
      category: 'Tech',
    ),
    TemplateInfo(
      id: 'bold_1',
      name: 'Bold Statement',
      image: 'assets/resumetemplates/bold_statement_template_1772958728838.png',
      accentColor: Colors.red[900]!,
      isPremium: false,
      category: 'Modern',
    ),
    TemplateInfo(
      id: 'elegant_1',
      name: 'Elegant Serif',
      image: 'assets/resumetemplates/elegant_serif_template_1772958743970.png',
      accentColor: const Color(0xFFB8860B),
      isPremium: false,
      category: 'Professional',
    ),
    TemplateInfo(
      id: 'corporate_1',
      name: 'Corporate Blue',
      image: 'assets/resumetemplates/corporate_blue_template_1772958759555.png',
      accentColor: const Color(0xFF1A237E),
      isPremium: false,
      category: 'Professional',
    ),
    TemplateInfo(
      id: 'compact_1',
      name: 'Compact Grid',
      image: 'assets/resumetemplates/compact_grid_template_1772958776785.png',
      accentColor: Colors.blueGrey,
      isPremium: false,
      category: 'Modern',
    ),
    TemplateInfo(
      id: 'designer_1',
      name: 'Designer Special',
      image: 'assets/resumetemplates/designer_resume_mockup_new_1772958831144.png',
      accentColor: Colors.deepOrange,
      isPremium: false,
      category: 'Creative',
    ),
  ];

  String selectedCategory = 'All';

  List<TemplateInfo> get filteredTemplates {
    if (selectedCategory == 'All') return templates;
    return templates.where((t) => t.category == selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 22),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              // If it's a root tab, redirect to the Home section (MainNavigationScreen index 0)
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => MainNavigationScreen()),
                (route) => false,
              );
            }
          },
        ),
        title: const Text(
          'Resume Templates',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: const Color(0xFF0091FF),
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.stars, color: Colors.amber),
            onPressed: () {},
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF8FAFF),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF0091FF),
                    const Color(0xFF0091FF).withOpacity(0.8),
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0091FF).withOpacity(0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pick a Professional Template',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildCategoryTab('All'),
                        _buildCategoryTab('Professional'),
                        _buildCategoryTab('Creative'),
                        _buildCategoryTab('Modern'),
                        _buildCategoryTab('Tech'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: Stack(
              children: [
                GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 20,
                    childAspectRatio: 0.65,
                  ),
                  itemCount: filteredTemplates.length,
                  itemBuilder: (context, index) {
                    return _buildTemplateCard(filteredTemplates[index]);
                  },
                ),
              ],
            ),
          ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTab(String title) {
    bool isSelected = selectedCategory == title;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCategory = title;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white24,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? const Color(0xFF0091FF) : Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildTemplateCard(TemplateInfo template) {
    return GestureDetector(
      onTap: () => _onTemplateTap(template),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                      ),
                      child: Image.asset(
                        template.image,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                           return Center(
                             child: Icon(Icons.description, size: 60, color: Colors.grey[300]),
                           );
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withOpacity(0.6),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    template.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF1E232C),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 3,
                    width: 30,
                    decoration: BoxDecoration(
                      color: template.accentColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


  void _openEditor(TemplateInfo template) {
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ResumeEditorScreen(template: template),
      ),
    );
  }

  Future<void> _onTemplateTap(TemplateInfo template) async {
    if (kIsWeb) {
      _openEditor(template);
      return;
    }
    showRewardedAdThenContinue(() {
      if (!mounted) return;
      _openEditor(template);
    });
  }
}

class TemplateInfo {
  final String id;
  final String name;
  final String image;
  final Color accentColor;
  final bool isPremium;
  final String category;

  TemplateInfo({
    required this.id,
    required this.name,
    required this.image,
    required this.accentColor,
    required this.category,
    this.isPremium = false,
  });
}

