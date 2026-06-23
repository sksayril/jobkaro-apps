import 'package:flutter/material.dart';
import '../../models/resume_model.dart';

class ModernExecutiveTemplate extends StatelessWidget {
  final ResumeData data;
  final Color accentColor;

  const ModernExecutiveTemplate({
    super.key,
    required this.data,
    this.accentColor = const Color(0xFF6A99B9), // Light blue from image
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 595, // Standard A4 width in points (72 DPI)
      color: Colors.white,
      constraints: const BoxConstraints(minHeight: 842), // Standard A4 height in points
      child: Column(
        children: [
          // Header Section
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
            color: const Color(0xFFF0F4F8), // Very light blue/grey background
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.name.toUpperCase(),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w400,
                          color: accentColor,
                          letterSpacing: 1.5,
                          fontFamily: 'Montserrat', // Common for executive
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        (data.experience.isNotEmpty ? data.experience.first.jobTitle : 'CHIEF OPERATING OFFICER').toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[700],
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (data.profileImage != null)
                  Container(
                    width: 70,
                    height: 70,
                    margin: const EdgeInsets.only(left: 10, right: 20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: accentColor, width: 2),
                      image: DecorationImage(
                        image: FileImage(data.profileImage!),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _headerContactItem(Icons.email_outlined, data.email),
                    _headerContactItem(Icons.phone_outlined, data.phone),
                    _headerContactItem(Icons.location_on_outlined, '${data.city}, ${data.state}'),
                  ],
                ),
              ],
            ),
          ),

          // Content Area
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left Column (Sidebar)
                Container(
                  width: 190,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F1F5), // Light blue background for sidebar
                  ),
                  padding: const EdgeInsets.only(left: 30, right: 20, top: 30, bottom: 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSidebarSection('KEY SKILLS', data.skills.isNotEmpty ? data.skills : ['Strategic Planning', 'Operations Management', 'Financial Analysis', 'Leadership']),
                      const SizedBox(height: 40),
                      _buildEducationSection(),
                      const SizedBox(height: 40),
                      _buildSidebarSection('CERTIFICATIONS', ['PMP', 'Six Sigma']),
                    ],
                  ),
                ),

                // Right Column (Main Content)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMainSection('EXECUTIVE SUMMARY', [
                          data.summary.isNotEmpty 
                            ? data.summary 
                            : 'Results-driven Executive with over 15 years of experience in operations management, strategic growth, and corporate restructuring. Proven track record of improving profitability through efficiency optimizations.'
                        ]),
                        const SizedBox(height: 35),
                        _buildExperienceSection(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerContactItem(IconData icon, String text) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: Colors.grey[700]),
          const SizedBox(width: 8),
          Text(text, style: TextStyle(fontSize: 9, color: Colors.grey[800])),
        ],
      ),
    );
  }

  Widget _buildSidebarSection(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1B3B5A),
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 5),
        Container(height: 1, width: double.infinity, color: const Color(0xFF1B3B5A).withOpacity(0.3)),
        const SizedBox(height: 15),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                item,
                style: const TextStyle(fontSize: 10, height: 1.4, fontWeight: FontWeight.w500, color: Colors.black87),
              ),
            )),
      ],
    );
  }

  Widget _buildEducationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'EDUCATION',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1B3B5A),
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 5),
        Container(height: 1, width: double.infinity, color: const Color(0xFF1B3B5A).withOpacity(0.3)),
        const SizedBox(height: 15),
        ...data.education.map((edu) => Padding(
              padding: const EdgeInsets.only(bottom: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    edu.degree,
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    edu.institution,
                    style: TextStyle(fontSize: 9, color: Colors.grey[800]),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildMainSection(String title, List<String> paragraphs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F1F5), // Light blue background for heading
            borderRadius: BorderRadius.circular(2),
          ),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1B3B5A), // Dark blue text
              letterSpacing: 1.1,
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...paragraphs.map((p) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                p,
                style: const TextStyle(fontSize: 10.5, height: 1.6, color: Colors.black87),
              ),
            )),
      ],
    );
  }

  Widget _buildExperienceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F1F5), // Light blue background for heading
            borderRadius: BorderRadius.circular(2),
          ),
          child: Text(
            'PROFESSIONAL EXPERIENCE',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1B3B5A), // Dark blue text
              letterSpacing: 1.1,
            ),
          ),
        ),
        const SizedBox(height: 15),
        ...data.experience.map((exp) => Padding(
              padding: const EdgeInsets.only(bottom: 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          exp.jobTitle.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      Text(
                        '${exp.startDate} - ${exp.endDate}',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    exp.company.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 5, right: 8),
                        child: Container(
                          width: 3,
                          height: 3,
                          decoration: BoxDecoration(
                            color: accentColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          exp.description,
                          style: const TextStyle(fontSize: 10.5, height: 1.5, color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )),
      ],
    );
  }
}
