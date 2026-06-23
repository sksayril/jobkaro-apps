import 'package:flutter/material.dart';
import '../../models/resume_model.dart';

class BoldStatementTemplate extends StatelessWidget {
  final ResumeData data;
  final Color accentColor;

  const BoldStatementTemplate({
    super.key,
    required this.data,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 595,
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bold Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 60),
            color: const Color(0xFF1A1A1A),
            width: double.infinity,
            child: Column(
              children: [
                if (data.profileImage != null)
                  Container(
                    width: 100,
                    height: 100,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      image: DecorationImage(
                        image: FileImage(data.profileImage!),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                Text(
                  data.name.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 6,
                  ),
                ),
                const SizedBox(height: 15),
                Container(height: 4, width: 80, color: accentColor),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _boldContact(Icons.email, data.email),
                    _boldContact(Icons.phone, data.phone),
                    _boldContact(Icons.location_on, '${data.city}, ${data.state}'),
                  ],
                ),
              ],
            ),
          ),

          // Main Content
          Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _boldSectionHeader('PROFILE'),
                Text(
                  data.summary,
                  style: const TextStyle(fontSize: 12, height: 1.6, color: Colors.black87),
                ),
                const SizedBox(height: 45),

                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Right Main Content
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _boldSectionHeader('EXPERIENCE'),
                            ...data.experience.map((exp) => _boldExperienceBlock(exp)),
                          ],
                        ),
                      ),

                      const SizedBox(width: 40),

                      // Left Sidebar
                      SizedBox(
                        width: 180,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _boldSidebarHeader('SKILLS'),
                            ...data.skills.map((s) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                children: [
                                  Container(width: 8, height: 8, color: accentColor),
                                  const SizedBox(width: 10),
                                  Expanded(child: Text(s, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                                ],
                              ),
                            )),
                            const SizedBox(height: 40),

                            _boldSidebarHeader('EDUCATION'),
                            ...data.education.map((edu) => Padding(
                              padding: const EdgeInsets.only(bottom: 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(edu.degree, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                  Text(edu.institution, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                                  Text(edu.startDate, style: TextStyle(fontSize: 9, color: accentColor, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            )),
                          ],
                        ),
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

  Widget _boldContact(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white70),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w300)),
        ],
      ),
    );
  }

  Widget _boldSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 2, color: Colors.black87)),
        const SizedBox(height: 10),
        Container(height: 4, width: 40, color: Colors.black87),
        const SizedBox(height: 25),
      ],
    );
  }

  Widget _boldSidebarHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1.5, color: Colors.black)),
          const SizedBox(height: 5),
          Container(height: 2, width: 30, color: Colors.black12),
        ],
      ),
    );
  }

  Widget _boldExperienceBlock(Experience exp) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(exp.jobTitle.toUpperCase(), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.black)),
              Text(
                exp.startDate,
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey[400]),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(exp.company.toUpperCase(), style: TextStyle(color: accentColor, fontWeight: FontWeight.w900, fontSize: 11)),
          const SizedBox(height: 12),
          Text(
            exp.description,
            style: const TextStyle(fontSize: 11, height: 1.6, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
