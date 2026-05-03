import 'package:flutter/material.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _LegalPage(
      title: 'Privacy Policy',
      body: '''
CampusConnect Privacy Policy

1. Data We Collect
- Account details: name, email, university, department.
- Profile details: bio, interests, profile image.
- Usage data: messages, groups joined, activity logs.

2. How We Use Data
- To connect students in the same department across universities.
- To provide one-on-one and group messaging.
- To improve app safety, stability, and matching quality.

3. Sharing
- Your profile is visible to authenticated students.
- We do not sell your personal data.

4. Security
- Access is protected using authentication and Firestore security rules.
- You should keep your login credentials private.

5. Your Choices
- You can edit your profile details anytime.
- You can request account deletion by contacting support.

6. Contact
- For privacy concerns, contact CampusConnect support.
''',
    );
  }
}

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _LegalPage(
      title: 'Terms of Service',
      body: '''
CampusConnect Terms of Service

1. Eligibility
- You must be a student using valid account details.

2. Acceptable Use
- Be respectful in chats and groups.
- No harassment, spam, hate speech, or impersonation.
- Do not share illegal or harmful content.

3. Academic Integrity
- Use the platform for collaboration, not cheating.
- Follow your university academic policies.

4. Content Responsibility
- You are responsible for what you post and message.
- Violations may lead to account suspension.

5. Service Availability
- We may update features or temporarily pause services for maintenance.

6. Termination
- We can restrict accounts that violate terms or safety rules.

7. Contact
- For questions about these terms, contact CampusConnect support.
''',
    );
  }
}

class _LegalPage extends StatelessWidget {
  const _LegalPage({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Text(
          body,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6),
        ),
      ),
    );
  }
}
