import 'package:flutter/material.dart';
import '../../models/resume_model.dart';

class SoftwareEngineerTemplate extends StatelessWidget {
  final ResumeData data;
  final Color accentColor;

  const SoftwareEngineerTemplate({
    super.key,
    required this.data,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 595,
      color: const Color(0xFFF8FAFC), // Slight bluish-white background
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (data.profileImage != null)
                  Container(
                    width: 80,
                    height: 80,
                    margin: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: accentColor, width: 2),
                      image: DecorationImage(
                        image: FileImage(data.profileImage!),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.name.toUpperCase(),
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF1E293B), // slate[800]
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        (data.experience.isNotEmpty ? data.experience.first.jobTitle : 'SOFTWARE ENGINEER').toUpperCase(),
                        style: TextStyle(
                          fontSize: 14,
                          color: accentColor,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _contactItem(Icons.email, data.email),
                    _contactItem(Icons.phone, data.phone),
                    _contactItem(Icons.location_on, '${data.city}, ${data.state}'),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFF64748B)), // slate

          // Main Body
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Right Main Area
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionHeading('SUMMARY'),
                        Text(
                          data.summary,
                          style: TextStyle(fontSize: 11, color: const Color(0xFF334155), height: 1.6), // slate[700]
                        ),
                        const SizedBox(height: 35),

                        _sectionHeading('EXPERIENCE'),
                        ...data.experience.map((exp) => _experienceBlock(exp)),

                        const SizedBox(height: 35),
                        _sectionHeading('EDUCATION'),
                        ...data.education.map((edu) => _educationBlock(edu)),
                      ],
                    ),
                  ),
                ),

                // Left Sidebar Area (Tech Focus)
                Container(
                  width: 220,
                  color: const Color(0xFFF1F5F9), // slate[100]
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sidebarHeading('TECHNICAL SKILLS'),
                      const SizedBox(height: 15),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: data.skills.map((skill) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: const Color(0xFFCBD5E1)), // slate[300]
                          ),
                          child: Text(
                            skill,
                            style: TextStyle(fontSize: 10, color: const Color(0xFF334155), fontWeight: FontWeight.w600), // slate[700]
                          ),
                        )).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: const Color(0xFF64748B)), // slate[500]
          const SizedBox(width: 8),
          Text(text, style: TextStyle(fontSize: 10, color: const Color(0xFF334155))), // slate[700]
        ],
      ),
    );
  }

  Widget _sectionHeading(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B), letterSpacing: 1.2), // slate[800]
          ),
          const SizedBox(height: 5),
          Container(height: 2, width: 30, color: accentColor),
        ],
      ),
    );
  }

  Widget _sidebarHeading(String title) {
    return Text(
      title,
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: const Color(0xFF1E293B), letterSpacing: 1.5), // slate[800]
    );
  }

  Widget _experienceBlock(Experience exp) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(exp.jobTitle, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: const Color(0xFF1E293B))), // slate[800]
              Text(
                '${exp.startDate} - ${exp.endDate}',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: const Color(0xFF64748B)), // slate[500]
              ),
            ],
          ),
          Text(exp.company, style: TextStyle(color: accentColor, fontWeight: FontWeight.w700, fontSize: 11)),
          const SizedBox(height: 10),
          Text(
            exp.description,
            style: TextStyle(fontSize: 10.5, height: 1.5, color: const Color(0xFF334155)), // slate[700]
          ),
        ],
      ),
    );
  }

  Widget _educationBlock(Education edu) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(edu.degree, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: const Color(0xFF1E293B))), // slate[800]
              Text(edu.institution, style: TextStyle(fontSize: 11, color: const Color(0xFF475569))), // slate[600]
            ],
          ),
          Text(
            edu.startDate,
            style: TextStyle(fontSize: 10, color: const Color(0xFF64748B)), // slate[500]
          ),
        ],
      ),
    );
  }
}
