import 'package:flutter/material.dart';

import 'legal_content.dart';
import 'legal_document_page.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalDocumentPage(
      title: 'Terms & Conditions',
      sections: LegalContent.terms,
      lastUpdated: '8 December 2026',
    );
  }
}
