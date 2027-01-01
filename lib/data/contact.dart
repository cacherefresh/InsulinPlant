/// Where the contact form sends to. A project alias Rob chose to publish; it
/// forwards to him. This is the one address on the site, by his decision.
const contactAddress = 'insulinplant@cacherefresh.com';

/// The reason for writing, picked first and put in front of the subject.
const contactPurposes = [
  'Funding Support',
  'Science Support',
  'Other Questions',
];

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

/// The site is static, with nothing to receive a form post, so submitting
/// hands the filled-in message to the reader's own mail program. They press
/// send, which also means Rob gets a real reply-to address.
Uri contactMailto(ContactMessage m) => Uri.parse(
      'mailto:$contactAddress'
      '?subject=${Uri.encodeComponent(m.fullSubject)}'
      '&body=${Uri.encodeComponent(m.body)}',
    );
