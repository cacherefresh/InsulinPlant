/// Where the contact form sends to. A project alias Rob chose to publish; it
/// forwards to him. This is the one address on the site, by his decision.
const contactAddress = 'insulinplant@cacherefresh.com';

/// The reason for writing, picked first and put in front of the subject.
const contactPurposes = [
  'Funding Support',
  'Science Support',
  'Other Questions',
];

/// The deployed Google Apps Script web app. To replace it, redeploy the script
/// and paste the new /exec URL here. This is a public endpoint, not a credential.
/// A build can point elsewhere with `--dart-define=CONTACT_ENDPOINT=...`.
/// An empty endpoint keeps the form opening the visitor's own mail program.
/// Deployment steps: tools/apps_script/README.md.
const contactEndpoint = String.fromEnvironment(
  'CONTACT_ENDPOINT',
  defaultValue:
      'https://script.google.com/macros/s/AKfycbyBE044Yk-F6Qxa31B7NJaV3qQCZIzfCwi0RZsOgn-JoB3ayZbmw6Lh3odm0a1LUEmUwQ/exec',
);

const buyMeACoffeeUrl = 'https://buymeacoffee.com/cacherefresh';

/// What the contact form carries.
class ContactMessage {
  const ContactMessage({
    required this.purpose,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.subject,
    required this.message,
    this.organization = '',
    this.phone = '',
  });

  final String purpose;
  final String firstName;
  final String lastName;
  final String email;
  final String subject;
  final String message;
  final String organization;
  final String phone;

  /// The purpose goes in front of whatever subject was typed.
  String get fullSubject => '$purpose: $subject';

  /// The details sit above the message, so they survive a reply.
  String get body {
    final lines = [
      'Purpose: $purpose',
      'Name: $firstName $lastName',
      'Email: $email',
      if (organization.trim().isNotEmpty) 'Organization: ${organization.trim()}',
      if (phone.trim().isNotEmpty) 'Phone: ${phone.trim()}',
      '',
      message,
    ];
    return lines.join('\n');
  }
}

/// Used when [contactEndpoint] is empty, and offered as a fallback when sending
/// fails. It hands the filled-in message to the reader's own mail program.
Uri contactMailto(ContactMessage m) => Uri.parse(
      'mailto:$contactAddress'
      '?subject=${Uri.encodeComponent(m.fullSubject)}'
      '&body=${Uri.encodeComponent(m.body)}',
    );

/// The form fields read by doPost in tools/apps_script/Code.gs.
/// `name` supports the original simple script; the other fields support the
/// hardened script.
/// [website] is the hidden honeypot and stays empty for real visitors.
Map<String, String> contactPayload(ContactMessage m, {String website = ''}) => {
  'purpose': m.purpose,
  'name': '${m.firstName} ${m.lastName}',
  'firstName': m.firstName,
  'lastName': m.lastName,
  'email': m.email,
  'organization': m.organization.trim(),
  'phone': m.phone.trim(),
  'subject': m.subject,
  'message': m.message,
  'website': website,
};

/// Matches the server check, so a visitor sees the problem before sending.
/// Only used when the form posts to the web app.
bool contactEmailLooksValid(String email) {
  if (email.length > 254) return false;
  const forbidden = '<>,;:"()[]';
  for (var i = 0; i < email.length; i++) {
    final c = email[i];
    if (c.trim().isEmpty || forbidden.contains(c) || c.codeUnitAt(0) == 92) {
      return false;
    }
  }
  final parts = email.split('@');
  if (parts.length != 2 || parts[0].isEmpty) return false;
  final domain = parts[1];
  // The domain needs a dot with at least one character on each side.
  for (var i = 1; i < domain.length - 1; i++) {
    if (domain[i] == '.') return true;
  }
  return false;
}
