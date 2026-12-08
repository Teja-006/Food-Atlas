import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'legal_content.dart';

class LegalDocumentPage extends StatelessWidget {
  const LegalDocumentPage({
    super.key,
    required this.title,
    required this.sections,
    required this.lastUpdated,
  });

  final String title;
  final List<LegalSection> sections;
  final String lastUpdated;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bodyColor = dark ? FoodColors.darkText : FoodColors.espresso;
    final mutedColor = dark ? FoodColors.darkMuted : FoodColors.mute;
    final accent = dark ? FoodColors.darkAccent : FoodColors.brown;

    return Scaffold(
      backgroundColor: context.foodBackground,
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        centerTitle: false,
      ),
      body: SelectionArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 40),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: dark ? FoodColors.darkCard : FoodColors.cream,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: dark ? FoodColors.darkLine : FoodColors.line,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FOOD ATLAS',
                    style: TextStyle(
                      color: accent,
                      fontSize: 11,
                      letterSpacing: 2.2,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    style: displayFont(
                      size: 27,
                      weight: FontWeight.w800,
                      color: bodyColor,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Last updated: $lastUpdated',
                    style: TextStyle(fontSize: 12, color: mutedColor),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Please read this document carefully. It explains the terms that apply when you use Food Atlas.',
                    style: TextStyle(
                      color: bodyColor,
                      height: 1.65,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            for (final section in sections) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 9, top: 12),
                child: Text(
                  section.heading,
                  style: TextStyle(
                    color: accent,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
              ),
              for (final paragraph in section.paragraphs)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    paragraph,
                    style: TextStyle(
                      color: bodyColor,
                      fontSize: 14,
                      height: 1.75,
                    ),
                  ),
                ),
              Divider(
                height: 18,
                color: dark ? FoodColors.darkLine : FoodColors.line,
              ),
            ],
            const SizedBox(height: 10),
            Text(
              'Food Atlas · Hyderabad, India',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: mutedColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
