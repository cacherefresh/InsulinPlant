import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/contact.dart';
import '../widgets/common.dart';

/// The contact form. Submitting opens the reader's own mail program with
/// everything filled in, because the site is static and has nothing to post
/// to. They press send.
class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final _formKey = GlobalKey<FormState>();
  String _purpose = contactPurposes.first;
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _organization = TextEditingController();
  final _phone = TextEditingController();
  final _subject = TextEditingController();
  final _message = TextEditingController();
  String? _error;

  @override
  void dispose() {
    for (final c in [_first, _last, _email, _organization, _phone, _subject, _message]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'This one is needed' : null;

  String? _checkEmail(String? v) {
    final required = _required(v);
    if (required != null) return required;
    final t = v!.trim();
    // Enough to catch a slip, not enough to reject an unusual address.
    if (!t.contains('@') || t.startsWith('@') || t.endsWith('@') || t.contains(' ')) {
      return 'That does not look like an email address';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final uri = contactMailto(ContactMessage(
      purpose: _purpose,
      firstName: _first.text.trim(),
      lastName: _last.text.trim(),
      email: _email.text.trim(),
      organization: _organization.text,
      phone: _phone.text,
      subject: _subject.text.trim(),
      message: _message.text.trim(),
    ));
    try {
      final ok = await launchUrl(uri);
      if (!ok) throw Exception('the mail program did not open');
    } catch (e) {
      if (!mounted) return;
      setState(() => _error =
          'Could not open your mail program. Write to $contactAddress instead.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contact')),
      body: Form(
        key: _formKey,
        child: PageBody(children: [
          const Lead(
            headline: 'Get in touch',
            body: 'Fill this in and your own mail program opens with the message '
                'ready. You press send, so you keep a copy and I can reply to you.',
          ),
          DropdownButtonFormField<String>(
            initialValue: _purpose,
            decoration: const InputDecoration(
              labelText: 'Purpose',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final p in contactPurposes)
                DropdownMenuItem(value: p, child: Text(p)),
            ],
            onChanged: (v) => setState(() => _purpose = v ?? contactPurposes.first),
          ),
          Row(children: [
            Expanded(
              child: TextFormField(
                controller: _first,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'First name',
                  border: OutlineInputBorder(),
                ),
                validator: _required,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _last,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Last name',
                  border: OutlineInputBorder(),
                ),
                validator: _required,
              ),
            ),
          ]),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              border: OutlineInputBorder(),
            ),
            validator: _checkEmail,
          ),
          TextFormField(
            controller: _organization,
            decoration: const InputDecoration(
              labelText: 'Organization (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone number (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          TextFormField(
            controller: _subject,
            decoration: const InputDecoration(
              labelText: 'Subject',
              helperText: 'The purpose is added in front of this.',
              border: OutlineInputBorder(),
            ),
            validator: _required,
          ),
          TextFormField(
            controller: _message,
            minLines: 5,
            maxLines: 12,
            decoration: const InputDecoration(
              labelText: 'Message',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
            validator: _required,
          ),
          if (_error != null)
            Text(_error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          FilledButton.icon(
            icon: const Icon(Icons.outgoing_mail),
            label: const Text('Submit'),
            onPressed: _submit,
          ),
        ]),
      ),
    );
  }
}
