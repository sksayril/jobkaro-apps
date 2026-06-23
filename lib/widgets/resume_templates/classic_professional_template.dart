import 'package:flutter/material.dart';
import '../../models/resume_model.dart';

class ClassicProfessionalTemplate extends StatelessWidget {
  final ResumeData data;
  final Color accentColor;

  const ClassicProfessionalTemplate({
    super.key,
    required this.data,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 595,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 50),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (data.profileImage != null)
                Container(
                  width: 80,
                  height: 80,
                  margin: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: FileImage(data.profileImage!),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: data.profileImage != null ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                  children: [
                    Text(
                      data.name.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        fontFamily: 'Serif',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: data.profileImage != null ? MainAxisAlignment.start : MainAxisAlignment.center,
                      children: [
                        _headerInfo(Icons.email, data.email),
                        _headerSeparator(),
                        _headerInfo(Icons.phone, data.phone),
                        if (data.address.isNotEmpty) ...[
                          _headerSeparator(),
                          _headerInfo(Icons.location_on, data.address),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          const Divider(thickness: 1, color: Colors.black87),
          const SizedBox(height: 30),

          // Professional Summary
          if (data.summary.isNotEmpty) ...[
            _sectionTitle('Professional Summary'),
            Text(
              data.summary,
              style: const TextStyle(fontSize: 11, height: 1.5, color: Colors.black87),
            ),
            const SizedBox(height: 30),
          ],

          // Experience
          if (data.experience.isNotEmpty) ...[
            _sectionTitle('Work Experience'),
            ...data.experience.map((exp) => _experienceItem(exp)),
            const SizedBox(height: 20),
          ],

          // Education
          if (data.education.isNotEmpty) ...[
            _sectionTitle('Education'),
            ...data.education.map((edu) => _educationItem(edu)),
            const SizedBox(height: 20),
          ],

          // Skills
          if (data.skills.isNotEmpty) ...[
            _sectionTitle('Skills'),
            Wrap(
              spacing: 20,
              runSpacing: 8,
              children: data.skills.map((skill) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check, size: 10, color: Colors.black54),
                  const SizedBox(width: 5),
                  Text(skill, style: const TextStyle(fontSize: 10)),
                ],
              )).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _headerInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 10, color: Colors.grey[700]),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 10, color: Colors.black87)),
      ],
    );
  }

  Widget _headerSeparator() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 10),
      child: Text('|', style: TextStyle(color: Colors.grey, fontSize: 10)),
    );
  }

  Widget _sectionTitle(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 5),
        const Divider(thickness: 0.5, color: Colors.black45),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _experienceItem(Experience exp) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                exp.jobTitle,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
              Text(
                '${exp.startDate} - ${exp.endDate}',
                style: TextStyle(fontSize: 10, color: Colors.grey[700], fontStyle: FontStyle.italic),
              ),
            ],
          ),
          Text(
            exp.company,
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11, color: accentColor),
          ),
          const SizedBox(height: 5),
          Text(
            exp.description,
            style: const TextStyle(fontSize: 10, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _educationItem(Education edu) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                edu.degree,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
              ),
              Text(
                edu.institution,
                style: const TextStyle(fontSize: 10),
              ),
            ],
          ),
          Text(
            '${edu.startDate} - ${edu.endDate}',
            style: TextStyle(fontSize: 10, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }
}
