import 'package:flutter/material.dart';
import '../../models/resume_model.dart';

class DesignerSpecialTemplate extends StatelessWidget {
  final ResumeData data;
  final Color accentColor;

  const DesignerSpecialTemplate({
    super.key,
    required this.data,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 595,
      color: const Color(0xFFF1F5F9), // Very light slate gray background
      child: Column(
        children: [
          // Visual Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 60),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.name.toUpperCase(),
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: accentColor,
                        letterSpacing: 4.0,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      (data.experience.isNotEmpty ? data.experience.first.jobTitle : 'VISUAL DESIGNER').toUpperCase(),
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                        fontWeight: FontWeight.w300,
                        letterSpacing: 2.0,
                      ),
                    ),
                  ],
                ),
                if (data.profileImage != null)
                  Container(
                    height: 120,
                    width: 120,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(60),
                      border: Border.all(color: accentColor.withOpacity(0.5), width: 3),
                      image: DecorationImage(
                        image: FileImage(data.profileImage!),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Designer Grid
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left Column (Sidebar)
                Container(
                  width: 220,
                  color: accentColor.withOpacity(0.05),
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _designerSidebarHeader('CONTACT'),
                      _designerContact(data.email),
                      _designerContact(data.phone),
                      _designerContact('${data.city}, ${data.state}'),
                      const SizedBox(height: 50),

                      _designerSidebarHeader('SKILLS'),
                      ...data.skills.map((s) => Padding(
                        padding: const EdgeInsets.only(bottom: 15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1)),
                            const SizedBox(height: 8),
                            Container(
                              height: 4,
                              width: 140,
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(2)),
                              child: FractionallySizedBox(
                                widthFactor: 0.85, // Illustrative skill level for design feel
                                alignment: Alignment.centerLeft,
                                child: Container(decoration: BoxDecoration(color: accentColor, borderRadius: BorderRadius.circular(2))),
                              ),
                            ),
                          ],
                        ),
                      )),
                      const SizedBox(height: 50),

                      _designerSidebarHeader('EDUCATION'),
                      ...data.education.map((edu) => Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(edu.degree, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                            Text(edu.institution, style: const TextStyle(fontSize: 10, color: Colors.black54)),
                          ],
                        ),
                      )),
                    ],
                  ),
                ),

                // Right Column (Main)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _designerSectionHeader('ABOUT ME'),
                        Text(
                          data.summary,
                          style: const TextStyle(fontSize: 12, height: 1.8, color: Colors.black54),
                        ),
                        const SizedBox(height: 50),

                        _designerSectionHeader('WORK HISTORY'),
                        ...data.experience.map((exp) => _designerExperienceItem(exp)),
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

  Widget _designerContact(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(fontSize: 10, color: Colors.black54, fontWeight: FontWeight.normal)),
    );
  }

  Widget _designerSidebarHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: Text(
        title,
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: accentColor, letterSpacing: 2.5),
      ),
    );
  }

  Widget _designerSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 2.0, color: Colors.black87),
          ),
          const SizedBox(width: 20),
          Expanded(child: Container(height: 1, color: Colors.black12)),
        ],
      ),
    );
  }

  Widget _designerExperienceItem(Experience exp) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(exp.jobTitle.toUpperCase(), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.black87, letterSpacing: 1.2)),
              Text(
                '${exp.startDate} - ${exp.endDate}',
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black26),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(exp.company, style: TextStyle(color: accentColor, fontWeight: FontWeight.w700, fontSize: 11)),
          const SizedBox(height: 15),
          Text(
            exp.description,
            style: const TextStyle(fontSize: 11, height: 1.6, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
