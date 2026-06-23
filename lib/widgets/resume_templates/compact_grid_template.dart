import 'package:flutter/material.dart';
import '../../models/resume_model.dart';

class CompactGridTemplate extends StatelessWidget {
  final ResumeData data;
  final Color accentColor;

  const CompactGridTemplate({
    super.key,
    required this.data,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 595,
      color: Colors.white,
      padding: const EdgeInsets.all(35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Grid Header
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (data.profileImage != null)
                Container(
                  width: 80,
                  height: 80,
                  margin: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    shape: BoxShape.rectangle,
                    borderRadius: BorderRadius.circular(8),
                    image: DecorationImage(
                      image: FileImage(data.profileImage!),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.name.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Colors.black,
                        letterSpacing: 2.0,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      (data.experience.isNotEmpty ? data.experience.first.jobTitle : 'PROFESSIONAL').toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        color: accentColor,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _contactBox(Icons.email, data.email),
                    _contactBox(Icons.phone, data.phone),
                    _contactBox(Icons.language, 'linkedin.com/in/${data.name.toLowerCase().replaceAll(' ', '')}'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          Container(height: 1, color: Colors.grey[300]),
          const SizedBox(height: 30),

          // Professional Summary
          if (data.summary.isNotEmpty) ...[
            _sectionLabel('SUMMARY'),
            Text(
              data.summary,
              style: const TextStyle(fontSize: 10.5, height: 1.5, color: Colors.black87),
            ),
            const SizedBox(height: 30),
          ],

          // Grid Body
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Right Column (Experience)
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionLabel('EXPERIENCE'),
                      ...data.experience.map((exp) => _gridExperienceBlock(exp)),
                    ],
                  ),
                ),

                const SizedBox(width: 35),
                Container(width: 1, color: Colors.grey[200]),
                const SizedBox(width: 35),

                // Left Column (Sidebar)
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionLabel('SKILLS'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: data.skills.map((s) => _skillChip(s)).toList(),
                      ),
                      const SizedBox(height: 40),

                      _sectionLabel('EDUCATION'),
                      ...data.education.map((edu) => _gridEducationBlock(edu)),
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

  Widget _contactBox(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: Colors.grey[500]),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(fontSize: 9, color: Colors.black54)),
        ],
      ),
    );
  }

  Widget _sectionLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.black, letterSpacing: 1.5),
          ),
          const SizedBox(height: 5),
          Container(height: 2, width: 25, color: accentColor),
        ],
      ),
    );
  }

  Widget _gridExperienceBlock(Experience exp) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(exp.jobTitle.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: Colors.black)),
              Text(
                exp.startDate,
                style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey),
              ),
            ],
          ),
          Text(exp.company, style: TextStyle(color: accentColor, fontWeight: FontWeight.w700, fontSize: 10, letterSpacing: 1)),
          const SizedBox(height: 10),
          Text(
            exp.description,
            style: const TextStyle(fontSize: 10, height: 1.5, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _skillChip(String s) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Text(s, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.black87)),
    );
  }

  Widget _gridEducationBlock(Education edu) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(edu.degree, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: Colors.black)),
          Text(edu.institution, style: const TextStyle(fontSize: 9, color: Colors.grey)),
          Text(edu.startDate, style: TextStyle(fontSize: 9, color: accentColor, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
