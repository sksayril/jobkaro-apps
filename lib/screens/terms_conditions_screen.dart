import 'package:flutter/material.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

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
          'Terms & Conditions',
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
              'Job Karo Terms & Conditions',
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
              '1. Acceptance of Terms',
              'By accessing and using the Job Karo mobile application, you accept and agree to be bound by these Terms and Conditions. If you do not agree to these terms, please do not use our services.',
            ),
            _buildSection(
              '2. Description of Service',
              'Job Karo is a job search and recruitment platform that connects job seekers with employers. We provide:\n\n'
              '• Job listings and search functionality\n'
              '• Job matching and recommendation services\n'
              '• Application management tools\n'
              '• Profile creation and management\n'
              '• Communication tools between job seekers and employers',
            ),
            _buildSection(
              '3. No User Accounts Required',
              'Job Karo operates without requiring user registration or account creation. You can use the app freely without providing any personal information. You agree to:\n\n'
              '• Use the app responsibly and in accordance with these terms\n'
              '• Provide accurate information when applying for jobs directly to employers\n'
              '• Not misuse the platform or engage in fraudulent activities\n'
              '• Understand that we do not store your personal data or application history',
            ),
            _buildSection(
              '4. User Responsibilities',
              'As a user of Job Karo, you agree to:\n\n'
              '• Use the platform only for lawful purposes\n'
              '• Provide truthful and accurate information when applying for jobs directly to employers\n'
              '• Respect the rights of other users and employers\n'
              '• Not post false, misleading, or fraudulent information\n'
              '• Not use the platform to spam, harass, or harm others\n'
              '• Not attempt to gain unauthorized access to the platform\n'
              '• Not interfere with the platform\'s operation or security\n'
              '• Understand that we do not collect or store your personal data',
            ),
            _buildSection(
              '5. Job Applications and Data Privacy',
              'When applying for jobs through Job Karo:\n\n'
              '• You understand that applications are sent directly to employers\n'
              '• Job Karo does NOT collect, store, or process your application data\n'
              '• Your application information is not saved on our servers\n'
              '• Job Karo does not guarantee job placement or interview opportunities\n'
              '• Employers are solely responsible for their hiring decisions and data handling\n'
              '• You are responsible for the accuracy of your application materials\n'
              '• We are not liable for any outcomes of your job applications\n'
              '• You should review employer privacy policies before submitting applications',
            ),
            _buildSection(
              '6. Employer Responsibilities',
              'Employers using Job Karo agree to:\n\n'
              '• Post accurate and legitimate job listings\n'
              '• Comply with all applicable employment laws\n'
              '• Respect candidate privacy and data\n'
              '• Respond to applications in a timely manner\n'
              '• Not discriminate against candidates based on protected characteristics',
            ),
            _buildSection(
              '7. Intellectual Property',
              'All content on Job Karo, including logos, text, graphics, and software, is the property of Job Karo or its licensors and is protected by copyright and trademark laws. You may not reproduce, distribute, or create derivative works without our written permission.',
            ),
            _buildSection(
              '8. User Content and Data',
              'Since Job Karo does not collect or store user data:\n\n'
              '• We do not store any content you provide while using the app\n'
              '• Job applications and information are sent directly to employers\n'
              '• We do not maintain databases of user-generated content\n'
              '• You retain full ownership and control of all information you share\n'
              '• Any information you provide goes directly to employers, not to us',
            ),
            _buildSection(
              '9. Prohibited Activities',
              'You are prohibited from:\n\n'
              '• Posting false, misleading, or fraudulent information\n'
              '• Impersonating others or misrepresenting your identity\n'
              '• Scraping or harvesting data from the platform\n'
              '• Using automated systems to access the platform\n'
              '• Engaging in any activity that disrupts or damages the platform\n'
              '• Violating any applicable laws or regulations',
            ),
            _buildSection(
              '10. Payment Terms',
              'If you purchase premium features or services:\n\n'
              '• All fees are non-refundable unless otherwise stated\n'
              '• Prices are subject to change with notice\n'
              '• You authorize us to charge your payment method\n'
              '• You are responsible for any applicable taxes',
            ),
            _buildSection(
              '11. Termination',
              'Since Job Karo does not require accounts or collect user data:\n\n'
              '• You can stop using the app at any time without any action required\n'
              '• There is no account to delete or data to remove\n'
              '• We reserve the right to restrict access to the platform for:\n'
              '  - Violation of these Terms and Conditions\n'
              '  - Fraudulent or illegal activity\n'
              '  - Misuse of the platform\n'
              '  - Any other reason we deem necessary',
            ),
            _buildSection(
              '12. Disclaimers',
              'Job Karo is provided "as is" without warranties of any kind. We do not guarantee:\n\n'
              '• The accuracy or completeness of job listings\n'
              '• That you will find employment through our platform\n'
              '• Uninterrupted or error-free service\n'
              '• The quality or suitability of job opportunities',
            ),
            _buildSection(
              '13. Limitation of Liability',
              'To the maximum extent permitted by law, Job Karo shall not be liable for any indirect, incidental, special, or consequential damages arising from your use of the platform, including but not limited to loss of data, loss of profits, or inability to find employment.',
            ),
            _buildSection(
              '14. Indemnification',
              'You agree to indemnify and hold Job Karo harmless from any claims, damages, losses, or expenses arising from your use of the platform, violation of these terms, or infringement of any rights of another party.',
            ),
            _buildSection(
              '15. Changes to Terms',
              'We reserve the right to modify these Terms and Conditions at any time. We will notify users of significant changes through the app or via email. Continued use of the platform after changes constitutes acceptance of the new terms.',
            ),
            _buildSection(
              '16. Governing Law',
              'These Terms and Conditions shall be governed by and construed in accordance with the laws of the jurisdiction in which Job Karo operates, without regard to its conflict of law provisions.',
            ),
            _buildSection(
              '17. Dispute Resolution',
              'Any disputes arising from these terms or your use of Job Karo shall be resolved through binding arbitration or in the courts of competent jurisdiction, as applicable.',
            ),
            _buildSection(
              '18. Contact Information',
              'If you have any questions about these Terms and Conditions, please contact us at:\n\n'
              'Email: support@jobkaro.com\n'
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
