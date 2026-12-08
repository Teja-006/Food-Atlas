import 'package:flutter/material.dart';

import 'legal_content.dart';
import 'legal_document_page.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalDocumentPage(
      title: 'Privacy Policy',
      sections: LegalContent.privacy,
      lastUpdated: '8 December 2026',
    );
  }
}
