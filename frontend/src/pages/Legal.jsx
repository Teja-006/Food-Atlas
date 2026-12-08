import { Link, useLocation } from "react-router-dom";

const TERMS = [
  ["1. About Food Atlas", "Food Atlas is a restaurant-discovery project that helps people explore places to eat, view restaurant information, save places to their account, and submit places for review. Features may change as the project develops."],
  ["2. Eligibility and accounts", "You must provide accurate information when creating an account and keep your sign-in credentials secure. You are responsible for activity carried out through your account. If you believe your account has been accessed without permission, take steps to secure it and contact the project maintainers."],
  ["3. Sign-in services", "Account sign-in is provided through Firebase Authentication, including the sign-in methods made available in the application. Authentication and account availability may depend on that provider."],
  ["4. Restaurant information", "Restaurant names, descriptions, categories, ratings, locations, photographs and other listing details may be submitted by users or obtained from other sources. Information can be incomplete, outdated or inaccurate. Check important details directly with a restaurant before relying on them."],
  ["5. User submissions and moderation", "Places submitted through Food Atlas may be reviewed before publication. Submitting a place does not guarantee that it will be approved or displayed. The project may edit, reject, remove or request changes to submissions to maintain quality and comply with applicable requirements."],
  ["6. Content you submit", "You retain any rights you hold in content you submit. You give the Food Atlas project permission to host, store, display, format and use that content as needed to operate, maintain and improve the service. You confirm that you have the rights and permissions needed to submit it."],
  ["7. Reviews and ratings", "If review or rating features are available, contributions should reflect genuine experiences and must not be misleading, abusive, discriminatory, unlawful or submitted to manipulate a listing. Food Atlas may moderate or remove content that breaches these terms."],
  ["8. Saved places and profile", "The application may let signed-in users maintain profile information and save restaurant places. These features depend on account and backend availability. Do not include sensitive personal information in public-facing profile fields or submissions."],
  ["9. Location and maps", "If you use location-based discovery or map features, the application may request device or browser location permission and may send coordinates to the service to find nearby places. You can deny or revoke location permission; some location-based features may then be unavailable. Map display and directions may rely on Google Maps services."],
  ["10. Third-party services", "Food Atlas relies on third-party services for some functionality, including Firebase Authentication, Google Maps and the project's hosting or API infrastructure. Those services are subject to their own terms and privacy policies. Their availability and operation are outside the project's direct control."],
  ["11. Acceptable use", "You must not use Food Atlas to break the law, infringe another person's rights, upload malicious code, interfere with the service, scrape or overload the service, impersonate another person, submit deceptive listings, or harass other users."],
  ["12. Intellectual property", "The Food Atlas name, application design, software and original project materials are owned by or licensed to the project, except for third-party materials and user-submitted content. These terms do not transfer ownership of those materials to you."],
  ["13. Availability and changes", "The service is provided on an evolving basis. Features may be changed, suspended or discontinued, and access may be interrupted for maintenance, security or operational reasons. We do not guarantee uninterrupted availability or error-free operation."],
  ["14. Disclaimers", "Food Atlas is a discovery tool, not a restaurant operator, booking service, food-safety certifier or guarantor of a business. Listing information, ratings, photographs, routes and directions are provided for general information. Verify opening hours, prices, availability, accessibility, ingredients and safety information with the relevant business."],
  ["15. Limitation of liability", "To the extent permitted by applicable law, the project is not liable for indirect, incidental, special or consequential loss, or for loss arising from reliance on inaccurate listings, third-party services, interruptions or user-submitted content. Nothing in these terms excludes liability that cannot legally be excluded."],
  ["16. Suspension and account closure", "The project may restrict access to the service or remove content where reasonably necessary to protect users, the service or comply with law. You may stop using the service at any time. Account and data deletion requests may require processing through the relevant account or service systems; deletion timing and backup handling depend on those systems and applicable law."],
  ["17. Privacy", "Use of Food Atlas is also subject to the Privacy Policy, which explains the categories of information the application may process and the purposes for doing so."],
  ["18. Changes to these terms", "These terms may be updated as the service changes. The updated version will be posted on this page with a revised effective date. Continued use after an update means you acknowledge the updated terms, to the extent permitted by law."],
  ["19. Governing law", "These terms are intended to be interpreted under the laws applicable in India, subject to any mandatory consumer or other legal protections that apply to you."],
];

const PRIVACY = [
  ["1. Overview", "This Privacy Policy describes how the Food Atlas application may process information when you browse restaurant listings, create an account, use maps, save places or submit content. The exact processing may depend on the feature and the connected backend services."],
  ["2. Information you provide", "This may include your name, email address, profile details, profile photograph, restaurant submissions, reviews, ratings and other content you choose to provide."],
  ["3. Authentication information", "Food Atlas uses Firebase Authentication for account sign-in. Authentication credentials are handled by the authentication provider; the application may receive account identifiers and basic account information needed to associate your session with your Food Atlas profile."],
  ["4. Location information", "When you grant location permission and use location-based discovery, the application may access approximate or precise device coordinates and send latitude and longitude to the API to search for nearby restaurants. You can manage location permission through your device or browser settings."],
  ["5. Usage and technical information", "The service and its hosting, API, authentication or map providers may process technical information such as IP address, device or browser information, request logs, error information and timestamps as part of providing, securing and troubleshooting the service. The precise logs and retention periods depend on the deployed infrastructure."],
  ["6. How information is used", "Information may be used to authenticate users, maintain profiles, display restaurant listings, process submissions, manage saved places, support reviews and ratings, provide location-based discovery, protect the service, troubleshoot issues and maintain application functionality."],
  ["7. Sharing and service providers", "Information may be processed by service providers that support the application, including Firebase Authentication, Google Maps and the project's API, database and hosting providers. Information may also be disclosed where required by law or where necessary to protect the service and its users. The precise provider configuration should be confirmed against the deployed backend and hosting setup."],
  ["8. Images and uploaded content", "Images and other content you submit may be sent to the Food Atlas API and stored or served through infrastructure configured by the project. The exact storage provider, storage region, retention period and deletion process depend on the backend configuration and are not specified by the frontend source alone."],
  ["9. Retention", "Information is retained for as long as needed to provide the service, maintain account and listing records, address security or operational needs, and meet applicable legal requirements. Actual retention periods, including backups and provider logs, depend on the deployed backend and service-provider settings."],
  ["10. Security", "The project uses third-party infrastructure and technical measures intended to support the service. No internet transmission or storage system can be guaranteed to be completely secure."],
  ["11. Your choices and requests", "You can manage browser or device location permissions and choose what information to submit. For requests to access, correct or delete account information, use the account controls where available or contact the project maintainers through the channel by which you received the application. Requests may be subject to identity checks, technical limitations and applicable law."],
  ["12. Children", "Food Atlas is not designed to knowingly collect personal information from children without appropriate authorization. If you believe a child has provided personal information inappropriately, contact the project maintainers through the channel by which you received the application."],
  ["13. Changes and contact", "This policy may be updated as the application or its infrastructure changes. The latest version will be posted on this page. The frontend project does not publish a dedicated privacy contact address in the supplied source; an official contact method should be added before public launch."],
];

function DocumentPage({ title, intro, sections, updated }) {
  return (
    <main className="legal-page wrap">
      <div className="legal-topline"><Link to="/">Food Atlas</Link><span>/</span><span>{title}</span></div>
      <header className="legal-header">
        <p className="legal-eyebrow">FOOD ATLAS · LEGAL</p>
        <h1>{title}</h1>
        <p className="legal-updated">Last updated: {updated}</p>
        <p className="legal-intro">{intro}</p>
      </header>
      <div className="legal-layout">
        <aside className="legal-toc" aria-label="On this page">
          <strong>On this page</strong>
          {sections.map(([heading], index) => (
            <a key={heading} href={`#section-${index + 1}`}>{heading}</a>
          ))}
        </aside>
        <article className="legal-content">
          {sections.map(([heading, body], index) => (
            <section id={`section-${index + 1}`} key={heading}>
              <h2>{heading}</h2>
              <p>{body}</p>
            </section>
          ))}
          <p className="legal-related">See also: <Link to="/terms">Terms and Conditions</Link> · <Link to="/privacy">Privacy Policy</Link></p>
        </article>
      </div>
    </main>
  );
}

export function TermsPage() {
  return <DocumentPage title="Terms and Conditions" updated="8 December 2026" intro="Please read these terms before using Food Atlas. They explain the basic rules for accessing and using the application." sections={TERMS} />;
}

export function PrivacyPage() {
  return <DocumentPage title="Privacy Policy" updated="8 December 2026" intro="This policy explains what information Food Atlas may process, why it is used and what choices may be available to you." sections={PRIVACY} />;
}

export default function Legal() {
  const { pathname } = useLocation();
  return pathname === "/privacy" ? <PrivacyPage /> : <TermsPage />;
}
