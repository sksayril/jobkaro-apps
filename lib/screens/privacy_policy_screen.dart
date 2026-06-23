import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E232C)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Privacy Policy',
          style: TextStyle(
            color: Color(0xFF1E232C),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Job Karo Privacy Policy',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E232C),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Last Updated: ${DateTime.now().toString().split(' ')[0]}',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF8391A1),
              ),
            ),
            const SizedBox(height: 30),
            _buildSection(
              '1. Introduction',
              'Welcome to Job Karo. We are committed to protecting your privacy. This Privacy Policy explains our data practices when you use our mobile application and services. We want to be transparent about how we handle your information.',
            ),
            _buildSection(
              '2. Our Data Collection Policy',
              'Job Karo does NOT collect, store, or process any personal data from users. We are committed to maintaining your privacy and have designed our application to operate without collecting personal information.\n\n'
              'What we do NOT collect:\n'
              '• Personal Information: We do not collect names, email addresses, phone numbers, or any contact details\n'
              '• Professional Information: We do not store work experience, education, skills, resumes, or job preferences\n'
              '• Profile Information: We do not collect or store profile photos, location data, or job category interests\n'
              '• Application Data: We do not store job applications, saved jobs, or search history\n'
              '• Device Information: We do not collect device identifiers, operating system details, or network information\n'
              '• Usage Data: We do not track how you interact with our app or monitor your activity\n\n'
              'All information you provide while using the app (such as job applications) is sent directly to employers and is not stored on our servers.',
            ),
            _buildSection(
              '3. How We Operate Without Data Collection',
              'Job Karo functions as a platform that connects job seekers with employers without storing your personal information:\n\n'
              '• Job Listings: We display job listings from employers without tracking which jobs you view\n'
              '• Job Applications: When you apply for a job, your application is sent directly to the employer and is not stored by us\n'
              '• No User Accounts: Our app operates without requiring user registration or account creation\n'
              '• No Data Storage: We do not maintain databases of user information or activity\n'
              '• Direct Communication: Any communication between you and employers happens directly, without our involvement',
            ),
            _buildSection(
              '4. Information Sharing and Disclosure',
              'Since we do not collect or store your personal data, there is no information to share or disclose. However, please note:\n\n'
              '• Direct to Employers: When you apply for jobs, your application information goes directly to the employer\n'
              '• No Third-Party Sharing: We do not share any data with third parties because we do not collect any data\n'
              '• No Data Transfers: There are no databases or user information to transfer in case of business changes\n'
              '• Legal Compliance: If legally required, we can only provide information that we actually possess, which is none',
            ),
            _buildSection(
              '5. Data Security',
              'Since we do not collect or store any personal data, there is no data to secure on our end. However, we recommend that you:\n\n'
              '• Use secure internet connections when using the app\n'
              '• Be cautious when sharing personal information directly with employers\n'
              '• Review employer privacy policies before submitting applications\n'
              '• Keep your device secure with appropriate security measures',
            ),
            _buildSection(
              '6. Your Privacy Rights',
              'Since we do not collect your personal data, there is no data to access, modify, or delete. However, you have the right to:\n\n'
              '• Use the app without providing any personal information\n'
              '• Apply for jobs without creating an account\n'
              '• Control what information you share directly with employers\n'
              '• Stop using the app at any time without any data retention concerns\n\n'
              'If you have any questions about your privacy rights, please contact us.',
            ),
            _buildSection(
              '7. Cookies and Tracking Technologies',
              'Job Karo does NOT use cookies or tracking technologies to monitor your activity. We do not track your browsing behavior, app usage patterns, or any other activity. Your use of the app remains private and untracked.',
            ),
            _buildSection(
              '8. Third-Party Links',
              'Our app may contain links to third-party websites or services. We are not responsible for the privacy practices of these external sites. We encourage you to review their privacy policies.',
            ),
            _buildSection(
              '9. Children\'s Privacy',
              'Job Karo is not intended for users under the age of 18. Since we do not collect any personal information, we cannot and do not collect information from children or any other users. All users can use the app without providing any personal data.',
            ),
            _buildSection(
              '10. Changes to This Privacy Policy',
              'We may update our Privacy Policy from time to time. We will notify you of any changes by posting the new Privacy Policy on this page and updating the "Last Updated" date. You are advised to review this Privacy Policy periodically for any changes.',
            ),
            _buildSection(
              '11. Contact Us',
              'If you have any questions about this Privacy Policy or our data practices, please contact us at:\n\n'
              'Email: privacy@jobkaro.com\n'
              'Address: Job Karo Support Team\n'
              'We will respond to your inquiries within a reasonable timeframe.',
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0091FF),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF1E232C),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
