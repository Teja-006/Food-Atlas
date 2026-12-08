class LegalSection {
  const LegalSection(this.heading, this.paragraphs);
  final String heading;
  final List<String> paragraphs;
}

class LegalContent {
  static const termsVersion = '2026-12-08';
  static const contactEmail = 'gaddam.teja.05@gmail.com';

  static const terms = <LegalSection>[
    LegalSection('1. About Food Atlas', [
      'Food Atlas is an independent, student-developed restaurant discovery project maintained by Sai Teja Gaddam in Hyderabad, Telangana, India. It helps users discover restaurants, view restaurant information and locations, save places, submit restaurant information, and share ratings and reviews.',
      'Food Atlas is not a restaurant owner, food delivery service, booking service, payment intermediary, or representative of any restaurant. The Platform does not itself accept restaurant orders, reservations, or payments.',
    ]),
    LegalSection('2. Eligibility', [
      'You must be legally capable of accepting these Terms under the laws that apply to you. If you are under 18, use of the Platform and submission of personal information must take place only with any parental or guardian involvement or consent required by applicable law.',
      'By creating an account, you confirm that the information you provide is accurate and that you are authorised to use the Platform.',
    ]),
    LegalSection('3. Accounts and authentication', [
      'Some features require an account. Food Atlas supports email and password authentication and Google sign-in through Firebase Authentication.',
      'You are responsible for keeping access to your account secure, providing accurate account information, and promptly notifying us if you suspect unauthorised access. Do not impersonate another person or use another person’s account.',
    ]),
    LegalSection('4. User profiles', [
      'Depending on the features available, a profile may contain your name, username, email address, phone number, date of birth, gender, city, neighbourhood, profile photograph, and notification preferences. Only provide information you are comfortable sharing and that is requested for a clear Platform purpose.',
      'Do not upload another person’s personal information or photograph without a lawful basis or their permission where required.',
    ]),
    LegalSection('5. Restaurant discovery and listing information', [
      'Restaurant listings may display names, descriptions, addresses, map coordinates, cuisine categories, photographs, menu images, contact details, opening hours, ratings, reviews, and external links.',
      'Information may be submitted by users, maintained by the project, or received from permitted sources and service providers. Restaurant information can change. Food Atlas does not guarantee that every listing is complete, verified, accurate, or current. Verify important details directly with the restaurant before relying on them.',
    ]),
    LegalSection('6. Restaurant submissions and moderation', [
      'Signed-in users may submit restaurant information and related photographs or menu images for review. Submissions may include restaurant name, description, address, map location, cuisine, contact information, opening hours, and external links.',
      'A submission is not published automatically. It may be pending, approved, rejected, or withdrawn. Food Atlas may review, approve, reject, request corrections to, or remove a submission to maintain listing quality, prevent duplication, address complaints, or comply with law. Submission does not guarantee publication.',
      'You must submit genuine, relevant, and reasonably accurate information. Do not submit spam, misleading content, unlawful material, or information that infringes another person’s rights.',
    ]),
    LegalSection('7. Content you submit', [
      'You retain ownership of content you lawfully own and submit. You grant Food Atlas a non-exclusive, worldwide, royalty-free licence to receive, host, store, reproduce, resize, display, and otherwise process that content only as reasonably necessary to review submissions, operate the Platform, display approved listings, maintain security, and provide the features you request.',
      'You confirm that you own the content or have the permissions and rights needed to submit it and grant this limited licence. Do not upload content that unlawfully discloses another person’s private or confidential information.',
      'You may request removal of content you submitted by contacting us. Removal may be subject to legal, security, backup, or legitimate operational retention requirements.',
    ]),
    LegalSection('8. Ratings and reviews', [
      'Signed-in users may be able to submit a rating and written review for a restaurant. Reviews should reflect a genuine experience or honest opinion and must not be fake, manipulated, purchased, abusive, threatening, defamatory, discriminatory, or unlawful.',
      'Reviews represent the views of their authors, not necessarily Food Atlas. Food Atlas may moderate, restrict, or remove reviews that violate these Terms or applicable law. Where the feature is available, users may edit or delete their own review.',
    ]),
    LegalSection('9. Saved restaurants', [
      'Signed-in users may save restaurants to a personal saved-places list associated with their account. Do not attempt to access, modify, or interfere with another user’s saved places or account.',
      'Saved places may become unavailable because of account changes, restaurant listing changes, technical issues, maintenance, or discontinuation of a feature.',
    ]),
    LegalSection('10. Location and Google Maps', [
      'Food Atlas uses Google Maps Platform for map displays and restaurant location features. The app may request device location permission to support nearby discovery. You can deny or revoke location permission through your device or browser settings; location-dependent features may then be limited.',
      'When you use a location feature, your device may provide location coordinates to the app so it can request relevant restaurant results from the Food Atlas service. Map data, coordinates, distances, and directions may be inaccurate or unavailable. Verify directions and use your own judgement when travelling.',
      'Google Maps services are provided by Google and are subject to Google’s applicable terms and privacy notices.',
    ]),
    LegalSection('11. Third-party services and links', [
      'Food Atlas relies on third-party infrastructure and services, including Firebase Authentication, MongoDB Atlas, Google Maps Platform, and hosting or infrastructure providers. The website and backend may be hosted by separate providers. These providers operate independently and may have their own terms and privacy policies.',
      'Restaurant listings may link to external services such as restaurant websites, Zomato, or Swiggy. If you follow an external link or transact with an external provider, that interaction is between you and the relevant provider and is governed by its terms and policies. Food Atlas does not control external websites or services.',
    ]),
    LegalSection('12. Intellectual property', [
      'The original Food Atlas branding, interface, software, source code, and project materials are protected by applicable intellectual property laws, subject to third-party rights. You may not copy, distribute, sell, modify, or commercially exploit protected materials without permission, except where permitted by law.',
      'Restaurant names, logos, trademarks, photographs, and other third-party materials remain the property of their respective owners. These Terms do not transfer ownership of third-party materials.',
    ]),
    LegalSection('13. Acceptable use', [
      'You must not use the Platform for unlawful purposes; submit fake listings or reviews; impersonate another person; upload malicious files; attempt unauthorised access to accounts, APIs, databases, or administrative functions; interfere with Platform security or availability; scrape or extract data through unauthorised automated methods; or violate another person’s privacy or intellectual property rights.',
      'We may investigate suspected misuse and take proportionate steps, including removing content, restricting features, or suspending access where reasonably necessary and lawful.',
    ]),
    LegalSection('14. Copyright, accuracy, and content complaints', [
      'If you believe content on Food Atlas infringes your rights, contains private information, or is materially inaccurate, contact us at the email listed below. Include the relevant listing or content location, a description of the concern, your contact details, and information reasonably needed to assess the request.',
      'We may request additional information, restrict disputed content while reviewing a complaint, correct information, or remove content where appropriate. Restaurant owners or authorised representatives may request correction of business information.',
    ]),
    LegalSection('15. Account suspension and deletion requests', [
      'You may stop using Food Atlas at any time. You may request account deletion by using an available in-app feature, if provided, or by contacting us. We will review requests under applicable law and the Privacy Policy.',
      'Some information may need to be retained for legal compliance, security, fraud prevention, dispute resolution, or other lawful purposes. Public restaurant information may remain where it is not personal account information and there is a legitimate reason to retain it.',
      'We may restrict or suspend access where reasonably necessary to address serious misuse, security threats, unlawful content, or violations of these Terms, subject to applicable law.',
    ]),
    LegalSection('16. Availability and changes', [
      'Food Atlas is an independently maintained project and may be updated over time. Features may be changed, temporarily suspended, or discontinued. We do not guarantee uninterrupted, error-free, or permanent availability of the Platform or any particular data.',
      'Interruptions may result from maintenance, network or infrastructure failures, hosting or database limitations, third-party outages, security incidents, or circumstances beyond reasonable control.',
    ]),
    LegalSection('17. Disclaimer', [
      'To the extent permitted by law, Food Atlas is provided on an “as is” and “as available” basis. We do not warrant that restaurant information, user content, maps, directions, or third-party services will always be accurate, complete, current, secure, or available.',
      'Food Atlas is a discovery and information platform. It does not inspect, own, manage, or guarantee the quality, safety, hygiene, allergen information, products, or services of listed restaurants. Users should verify relevant details directly with the restaurant.',
    ]),
    LegalSection('18. Limitation of liability', [
      'To the maximum extent permitted by applicable law, Food Atlas and its project maintainer will not be liable for indirect or consequential loss arising from use of, or inability to use, the Platform, including reliance on inaccurate listing information, user-generated content, external services, or temporary technical interruptions.',
      'Nothing in these Terms excludes or limits liability or statutory rights that cannot lawfully be excluded or limited under applicable law.',
    ]),
    LegalSection('19. Your responsibility', [
      'You are responsible for the content and information you submit and for using the Platform lawfully. To the extent permitted by law, you may be responsible for claims arising from your unlawful submissions, infringement of third-party rights, or misuse of the Platform. This clause does not transfer to you any responsibility that legally belongs to the project maintainer.',
    ]),
    LegalSection('20. Privacy', [
      'Your use of Food Atlas is also governed by the Food Atlas Privacy Policy. It explains the categories of information processed, purposes of use, service providers, retention approach, and ways to contact us about privacy requests. Please review it before creating an account or submitting personal information.',
    ]),
    LegalSection('21. Changes to these Terms', [
      'We may update these Terms when the Platform changes or applicable law requires it. The latest version will be published with a revised effective date. For material changes, we may provide additional notice through the Platform or another appropriate channel.',
      'Where required by law, we will seek renewed consent for material changes. Continued use alone will not override any legal requirement to obtain fresh consent.',
    ]),
    LegalSection('22. Governing law and disputes', [
      'These Terms are governed by the laws of India. Subject to mandatory statutory rights and applicable rules on jurisdiction, disputes may be brought before competent courts in Hyderabad, Telangana, India. Nothing in this clause restricts rights or remedies that applicable law makes available to you.',
    ]),
    LegalSection('23. General', [
      'If any provision of these Terms is held unenforceable, the remaining provisions will continue to apply to the extent permitted by law. A failure to enforce a provision is not a waiver of that provision. These Terms and the Privacy Policy govern your use of Food Atlas, together with any additional terms clearly presented for a specific feature.',
    ]),
    LegalSection('24. Contact', [
      'Food Atlas is an independent student-developed project maintained by Sai Teja Gaddam. For questions, complaints, account requests, or concerns about these Terms, contact: ' + contactEmail + '. Location: Hyderabad, Telangana, India.',
    ]),
  ];

  static const privacy = <LegalSection>[
    LegalSection('1. Introduction', [
      'This Privacy Policy explains how Food Atlas handles information when you use its website and mobile application. Food Atlas is an independent, student-developed restaurant discovery project maintained by Sai Teja Gaddam in Hyderabad, Telangana, India.',
      'This Policy should be read with the Food Atlas Terms & Conditions. It describes the app features and data flows visible in the current Flutter application. Actual processing by the backend and service providers may also depend on their configurations and policies.',
    ]),
    LegalSection('2. Information you provide', [
      'Depending on the features you use, you may provide your name, email address, password credentials through Firebase Authentication, username, phone number, date of birth, gender, city, neighbourhood, profile photograph, restaurant submissions, restaurant photographs, menu images, ratings, written reviews, and support or complaint messages.',
      'Do not include sensitive personal information in restaurant descriptions, photographs, reviews, or other public submissions unless it is strictly necessary and lawful.',
    ]),
    LegalSection('3. Authentication information', [
      'Email/password and Google sign-in are handled through Firebase Authentication. Food Atlas may receive account identifiers and basic account details, such as your Firebase user identifier, email address, display name, and profile photo URL, as made available by the authentication provider.',
      'Food Atlas does not need or receive your Google account password. Authentication providers process information under their own privacy terms.',
    ]),
    LegalSection('4. Profile and account information', [
      'If you edit your profile, the app may process your name, username, phone number, date of birth, gender, city, neighbourhood, profile photo URL, photo storage reference, and notification preferences. Some profile information may be cached on your device and synchronised with the Food Atlas backend where supported.',
      'Information you choose to add to your profile may be visible within the app according to the feature design and backend access rules. Avoid adding information that is not needed for your use of Food Atlas.',
    ]),
    LegalSection('5. Location information', [
      'With your device permission, Food Atlas may access approximate or precise device location to show nearby restaurants or support map-based discovery. Location permission is controlled by your operating system or browser and can be revoked in device settings.',
      'When you use nearby search, location coordinates may be sent to the Food Atlas backend to retrieve relevant restaurant results. If you do not grant location permission, location-dependent features may be unavailable or use another location you select.',
    ]),
    LegalSection('6. Restaurant submissions, photos, ratings and reviews', [
      'When you submit a restaurant, the app sends the restaurant details and selected images to the Food Atlas backend for processing and moderation. Approved restaurant details may be displayed to other users.',
      'Ratings and written reviews may be associated with your account and displayed with a profile or display name. Your saved restaurants are associated with your account and are intended to be private to that account, subject to the backend implementation.',
      'Do not submit personal information about other people or images you do not have permission to use.',
    ]),
    LegalSection('7. Photos and file storage', [
      'The Flutter app sends selected restaurant and profile images to upload endpoints on the Food Atlas backend. The backend returns image URLs and, for profile images, a storage reference. The current Flutter source does not by itself establish the complete storage provider, its region, retention configuration, or deletion lifecycle. Those details must be confirmed against the deployed backend and hosting configuration before publication of this Policy.',
      'Images may be displayed in restaurant listings, profiles, and other relevant app screens. Avoid uploading images containing payment details, identity documents, private messages, or other confidential information.',
    ]),
    LegalSection('8. Saved places and submissions', [
      'If you are signed in, Food Atlas may store your saved restaurant selections and your restaurant submissions in association with your account. The app can retrieve your own submissions and their statuses, such as pending, approved, rejected, or withdrawn, where the backend supports those states.',
      'These features require processing account identifiers and relevant restaurant identifiers so that the correct data can be returned to you.',
    ]),
    LegalSection('9. How information is used', [
      'Information may be used to create and authenticate accounts; display and maintain profiles; provide restaurant search, maps and nearby discovery; receive and moderate restaurant submissions; display ratings and reviews; manage saved places; upload and display images; respond to support requests; maintain security; diagnose technical issues; and comply with legal obligations.',
      'Food Atlas does not state that it sells personal information. Personal information is not used for unrelated purposes merely because it is available to the Platform.',
    ]),
    LegalSection('10. Service providers and sharing', [
      'Food Atlas relies on service providers to operate the Platform. The current app integrates Firebase Authentication, Google Maps Platform, MongoDB Atlas through the backend, and separate website/backend hosting infrastructure. These providers may process information as necessary to provide their services.',
      'Information may also be disclosed where required by law, to respond to valid legal requests, to protect users or the Platform, or in connection with investigating security incidents or misuse. Restaurant information and reviews that are designed to be public may be visible to other users.',
      'Food Atlas does not control the independent privacy practices of third-party providers. Review their privacy policies for further information.',
    ]),
    LegalSection('11. Retention and deletion', [
      'Information is retained for as long as reasonably necessary to provide the relevant feature, maintain account and Platform operations, address disputes, protect security, and meet legal obligations. The exact retention period may vary by information type and service provider.',
      'You may request account or information deletion by contacting the project email. Requests will be assessed under applicable law. Some records may need to be retained for legal, security, fraud-prevention, backup, or dispute-resolution purposes. Deletion from the app does not necessarily mean immediate deletion from every backup or third-party system.',
    ]),
    LegalSection('12. Security and your choices', [
      'Food Atlas uses third-party infrastructure and app-level access controls to support the Platform. No internet transmission or storage system can be guaranteed completely secure. Keep your account credentials private, use a secure device, and report suspected unauthorised access promptly.',
      'You can manage device location permissions through your operating system or browser. You may choose what profile details and user-generated content to submit. You may contact us to request access, correction, or deletion where such rights are available under applicable law.',
    ]),
    LegalSection('13. Children, policy changes and contact', [
      'Food Atlas is not designed to knowingly collect personal information from children in circumstances where parental or guardian consent is required and has not been obtained. If you believe a child has provided personal information inappropriately, contact us so the matter can be reviewed.',
      'This Policy may be updated as the Platform or its data practices change. The updated version will be published with a revised date. Where required, additional notice or consent will be provided.',
      'Privacy contact: ' + contactEmail + '. Project maintainer: Sai Teja Gaddam. Location: Hyderabad, Telangana, India.',
    ]),
  ];
}
