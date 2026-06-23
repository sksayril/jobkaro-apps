import 'package:flutter/material.dart';
import '../../models/resume_model.dart';

class CorporateBlueTemplate extends StatelessWidget {
  final ResumeData data;
  final Color accentColor;

  const CorporateBlueTemplate({
    super.key,
    required this.data,
    this.accentColor = const Color(0xFF1E3A8A), // Deep Corporate Blue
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
            // Left Sidebar (Dark Blue)
            Container(
              width: 220,
              color: const Color(0xFF12284C), // Very dark corporate blue
              padding: const EdgeInsets.only(top: 40, left: 25, right: 25, bottom: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Profile Image
                  if (data.profileImage != null) ...[
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        image: DecorationImage(
                          image: FileImage(data.profileImage!),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                  
                  // Name and Title (Sidebar)
                  Text(
                    data.name.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.5,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    (data.experience.isNotEmpty ? data.experience.first.jobTitle : 'Senior Project Manager'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Contact Info
                  _sidebarSectionHeader('CONTACT'),
                  _sidebarContact(Icons.phone, data.phone),
                  _sidebarContact(Icons.email, data.email),
                  _sidebarContact(Icons.language, 'linkedin.com/in/${data.name.toLowerCase().replaceAll(' ', '')}'),
                  _sidebarContact(Icons.location_on, '${data.city}, ${data.state}'),
                  
                  const SizedBox(height: 30),

                  // Skills
                  _sidebarSectionHeader('KEY SKILLS'),
                  ...data.skills.map((s) => _sidebarSkill(s)),
                  
                  const SizedBox(height: 30),

                  // Education
                  _sidebarSectionHeader('EDUCATION'),
                  ...data.education.map((edu) => _sidebarEducation(edu)),
                ],
              ),
            ),

            // Right Main Content (White)
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Main Header Area
                    Text(
                      data.name.toUpperCase(),
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF12284C),
                        letterSpacing: 2.0,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 15,
                      runSpacing: 8,
                      children: [
                        _mainContact(Icons.phone, data.phone),
                        _mainContact(Icons.email, data.email),
                        _mainContact(Icons.language, 'website.com'),
                      ],
                    ),
                    const SizedBox(height: 25),

                    // Summary
                    _mainSectionHeader('PROFESSIONAL SUMMARY'),
                    Text(
                      data.summary.isNotEmpty ? data.summary : 'Accomplished and strategic Senior Project Manager with 10+ years of experience leading cross-functional teams, executing complex corporate initiatives, and driving organizational growth. Proven expertise in project delivery, operational efficiency, and stakeholder management.',
                      style: const TextStyle(fontSize: 11, height: 1.5, color: Colors.black87),
                    ),
                    const SizedBox(height: 30),

                    // Experience
                    _mainSectionHeader('PROFESSIONAL EXPERIENCE'),
                    ...data.experience.map((exp) => _mainExperienceBlock(exp)),

                    const SizedBox(height: 20),
                    
                    // Certifications
                    _mainSectionHeader('CERTIFICATIONS'),
                    _certificationItem('PMP'),
                    _certificationItem('Agile Certified'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sidebarSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: Text(
            title,
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(height: 1, width: double.infinity, color: Colors.white30),
        const SizedBox(height: 15),
      ],
    );
  }

  Widget _sidebarContact(IconData icon, String text) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 12, color: Colors.white70),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w400),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sidebarSkill(String skill) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(width: 4, height: 4, decoration: const BoxDecoration(color: Colors.white70, shape: BoxShape.circle)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              skill,
              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sidebarEducation(Education edu) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              edu.institution.isNotEmpty ? edu.institution : 'University Name',
              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              edu.degree,
              style: const TextStyle(color: Colors.white70, fontSize: 9.5),
            ),
            const SizedBox(height: 2),
            Text(
              '${edu.startDate} - ${edu.endDate}',
              style: const TextStyle(color: Colors.white60, fontSize: 9),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mainContact(IconData icon, String text) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 10, color: const Color(0xFF12284C)),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(color: Colors.black87, fontSize: 9, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _mainSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Color(0xFF12284C),
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 5),
        Container(height: 1.5, width: double.infinity, color: Colors.grey[400]),
        const SizedBox(height: 15),
      ],
    );
  }

  Widget _mainExperienceBlock(Experience exp) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                exp.company.isNotEmpty ? exp.company : 'Company Name',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5, color: Colors.black),
              ),
              Text(
                '${exp.startDate} - ${exp.endDate}',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.grey[800]),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                exp.jobTitle,
                style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey[700]),
              ),
              Text(
                exp.location.isNotEmpty ? exp.location : 'Location',
                style: TextStyle(fontSize: 10, color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...exp.description.split('\n').map((point) {
            if (point.trim().isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 5, right: 8),
                    child: Container(width: 3, height: 3, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle)),
                  ),
                  Expanded(
                    child: Text(
                      point.replaceAll('•', '').trim(),
                      style: const TextStyle(fontSize: 10.5, height: 1.5, color: Colors.black87),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _certificationItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(width: 4, height: 4, decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle)),
          const SizedBox(width: 10),
          Text(text, style: const TextStyle(fontSize: 10.5, color: Colors.black87)),
        ],
      ),
    );
  }
}
