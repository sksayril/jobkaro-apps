import 'package:flutter/material.dart';
import '../../models/resume_model.dart';

class ElegantSerifTemplate extends StatelessWidget {
  final ResumeData data;
  final Color accentColor;

  const ElegantSerifTemplate({
    super.key,
    required this.data,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 595,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 70),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Elegant Header
          if (data.profileImage != null) ...[
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: FileImage(data.profileImage!),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
          Text(
            data.name,
            style: const TextStyle(
              fontSize: 38,
              fontWeight: FontWeight.w400,
              fontFamily: 'Serif', // Use Serif as seen in image
              color: Colors.black,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _elegantContact(data.email),
              _elegantSeparator(),
              _elegantContact(data.phone),
              if (data.address.isNotEmpty) ...[
                _elegantSeparator(),
                _elegantContact(data.address),
              ],
            ],
          ),
          const SizedBox(height: 40),
          Container(height: 0.8, color: Colors.grey[300]),
          const SizedBox(height: 50),

          // Main Body with Sidebar
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Column (Main)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _elegantSectionHeader('PROFILE'),
                      Text(
                        data.summary,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.8,
                          fontFamily: 'Serif',
                          color: Colors.black87,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 40),

                      _elegantSectionHeader('EXPERIENCE'),
                      ...data.experience.map((exp) => _elegantExperienceBlock(exp)),

                      const SizedBox(height: 40),
                      _elegantSectionHeader('EDUCATION'),
                      ...data.education.map((edu) => _elegantEducationBlock(edu)),
                    ],
                  ),
                ),

                const SizedBox(width: 50),

                // Right Column (Sidebar)
                SizedBox(
                  width: 150,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _elegantSidebarHeader('SKILLS'),
                      ...data.skills.map((s) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          s,
                          style: const TextStyle(fontSize: 11, fontFamily: 'Serif', letterSpacing: 1),
                        ),
                      )),
                      const SizedBox(height: 40),

                      _elegantSidebarHeader('CONTACT INFO'),
                      _sidebarContactInfo(Icons.mail_outline, data.email),
                      _sidebarContactInfo(Icons.phone_iphone, data.phone),
                      _sidebarContactInfo(Icons.pin_drop_outlined, '${data.city}, ${data.state}'),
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

  Widget _elegantContact(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 10, fontFamily: 'Serif', color: Colors.grey),
    );
  }

  Widget _elegantSeparator() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 10),
      child: Text('•', style: TextStyle(color: Colors.grey, fontSize: 10)),
    );
  }

  Widget _elegantSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Serif', letterSpacing: 2),
        ),
        const SizedBox(height: 5),
        Container(height: 1, width: 30, color: Colors.black87),
        const SizedBox(height: 25),
      ],
    );
  }

  Widget _elegantSidebarHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Text(
        title,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, fontFamily: 'Serif', letterSpacing: 1.5, color: Colors.black87),
      ),
    );
  }

  Widget _elegantExperienceBlock(Experience exp) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                exp.jobTitle,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, fontFamily: 'Serif'),
              ),
              Text(
                exp.startDate,
                style: const TextStyle(fontSize: 10, fontFamily: 'Serif', color: Colors.grey, fontStyle: FontStyle.italic),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            exp.company,
            style: TextStyle(color: accentColor, fontWeight: FontWeight.w600, fontSize: 11, fontFamily: 'Serif'),
          ),
          const SizedBox(height: 10),
          Text(
            exp.description,
            style: const TextStyle(fontSize: 11, height: 1.6, fontFamily: 'Serif', color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _elegantEducationBlock(Education edu) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(edu.degree, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, fontFamily: 'Serif')),
              Text(edu.institution, style: const TextStyle(fontSize: 11, fontFamily: 'Serif', color: Colors.grey)),
            ],
          ),
          Text(edu.startDate, style: const TextStyle(fontSize: 10, fontFamily: 'Serif', color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _sidebarContactInfo(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 12, color: Colors.grey),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 9, fontFamily: 'Serif', color: Colors.black87))),
        ],
      ),
    );
  }
}
