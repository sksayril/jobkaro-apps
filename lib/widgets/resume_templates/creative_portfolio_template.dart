import 'package:flutter/material.dart';
import '../../models/resume_model.dart';

class CreativePortfolioTemplate extends StatelessWidget {
  final ResumeData data;
  final Color accentColor;

  const CreativePortfolioTemplate({
    super.key,
    required this.data,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 595,
      color: Colors.white,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left Sidebar
            Container(
              width: 200,
              color: accentColor,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (data.profileImage != null)
                    Center(
                      child: Container(
                        height: 140,
                        width: 140,
                        margin: const EdgeInsets.only(bottom: 30),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(25),
                          image: DecorationImage(
                            image: FileImage(data.profileImage!),
                            fit: BoxFit.cover,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            )
                          ],
                        ),
                      ),
                    ),
                  const Text(
                    'PERSONAL INFO',
                    style: TextStyle(color: Colors.white70, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  _sidebarContact(Icons.email, data.email),
                  _sidebarContact(Icons.phone, data.phone),
                  _sidebarContact(Icons.location_on, '${data.city}, ${data.state}'),
                  const SizedBox(height: 40),

                  const Text(
                    'EXPERTISE',
                    style: TextStyle(color: Colors.white70, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),
                  ...data.skills.map((s) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(s, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w300)),
                  )),
                ],
              ),
            ),

            // Main Content Area
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'HELLO, I AM',
                      style: TextStyle(color: accentColor, fontSize: 12, letterSpacing: 3, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      data.name.toUpperCase(),
                      style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Colors.black87),
                    ),
                    const SizedBox(height: 10),
                    Container(height: 2, width: 40, color: accentColor),
                    const SizedBox(height: 40),

                    _mainSectionHeader('ABOUT ME'),
                    Text(
                      data.summary,
                      style: const TextStyle(fontSize: 12, height: 1.6, color: Colors.black54),
                    ),
                    const SizedBox(height: 40),

                    _mainSectionHeader('EXPERIENCE'),
                    ...data.experience.map((exp) => _experienceBlock(exp)),

                    const SizedBox(height: 40),
                    _mainSectionHeader('EDUCATION'),
                    ...data.education.map((edu) => _educationBlock(edu)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sidebarContact(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 12, color: Colors.white54),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 10, height: 1.4))),
        ],
      ),
    );
  }

  Widget _mainSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 1.5, color: Colors.black87)),
          const SizedBox(width: 15),
          Expanded(child: Container(height: 0.5, color: Colors.grey[300])),
        ],
      ),
    );
  }

  Widget _experienceBlock(Experience exp) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                exp.startDate.split(' ').first,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.black87),
              ),
              Container(height: 1, width: 25, color: Colors.grey[400]),
            ],
          ),
          const SizedBox(width: 25),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exp.jobTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
                Text(exp.company, style: TextStyle(color: accentColor, fontWeight: FontWeight.w600, fontSize: 11)),
                const SizedBox(height: 8),
                Text(exp.description, style: const TextStyle(fontSize: 11, height: 1.5, color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _educationBlock(Education edu) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          const Icon(Icons.school, color: Colors.grey, size: 16),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(edu.degree, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              Text(edu.institution, style: const TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }
}
