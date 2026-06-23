import 'package:flutter/material.dart';
import '../../models/resume_model.dart';

class MinimalistCleanTemplate extends StatelessWidget {
  final ResumeData data;
  final Color accentColor;

  const MinimalistCleanTemplate({
    super.key,
    required this.data,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 595,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 60),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Name and Line
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.name.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 4,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(height: 1, width: 120, color: Colors.black),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _contactInfo(data.email),
                  _contactInfo(data.phone),
                  if (data.address.isNotEmpty) _contactInfo(data.address),
                ],
              ),
            ],
          ),
          const SizedBox(height: 60),

          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Column - Profile Snapshot & Info
                SizedBox(
                  width: 170,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (data.profileImage != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 30),
                          height: 130,
                          width: 130,
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            image: DecorationImage(
                              image: FileImage(data.profileImage!),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      _sectionTitle('SKILLS'),
                      ...data.skills.map((s) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(s, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w300)),
                      )),
                      const SizedBox(height: 40),
                      _sectionTitle('EDUCATION'),
                      ...data.education.map((edu) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(edu.degree, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                            Text(edu.institution, style: const TextStyle(fontSize: 9, color: Colors.grey)),
                            Text(edu.startDate, style: const TextStyle(fontSize: 9, color: Colors.grey)),
                          ],
                        ),
                      )),
                    ],
                  ),
                ),
                const SizedBox(width: 40),

                // Vertical Line Separator
                Container(width: 0.5, color: Colors.grey[300]),
                const SizedBox(width: 40),

                // Right Column - Main Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle('PROFILE'),
                      Text(
                        data.summary,
                        style: const TextStyle(fontSize: 11, height: 1.6, fontWeight: FontWeight.w300),
                      ),
                      const SizedBox(height: 40),
                      _sectionTitle('EXPERIENCE'),
                      ...data.experience.map((exp) => _experienceBlock(exp)),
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

  Widget _contactInfo(String text) {
    return Text(text, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w300));
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 1.5, color: Colors.black87),
      ),
    );
  }

  Widget _experienceBlock(Experience exp) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(exp.jobTitle.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              Text(exp.startDate, style: const TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 5),
          Text(exp.company, style: TextStyle(color: accentColor, fontWeight: FontWeight.w500, fontSize: 11)),
          const SizedBox(height: 10),
          Text(
            exp.description,
            style: const TextStyle(fontSize: 10.5, height: 1.5, fontWeight: FontWeight.w300),
          ),
        ],
      ),
    );
  }
}
