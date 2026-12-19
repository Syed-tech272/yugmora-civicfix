// CivicFix — Help & Support (citizen-facing). FAQs, languages, how-to, contact.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.canvas,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Help & Support', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 2),
            const Text('Everything you need to report a problem and track the fix.',
                style: TextStyle(color: AppColors.low)),
            const SizedBox(height: 18),

            LayoutBuilder(builder: (context, c) {
              final wide = c.maxWidth > 900;
              final left = Column(children: [_howTo(), const SizedBox(height: 16), _faqs()]);
              final right = Column(children: [_languages(), const SizedBox(height: 16), _contact()]);
              if (wide) {
                return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(flex: 6, child: left),
                  const SizedBox(width: 16),
                  Expanded(flex: 4, child: right),
                ]);
              }
              return Column(children: [left, const SizedBox(height: 16), right]);
            }),
          ],
        ),
      ),
    );
  }

  Widget _howTo() {
    return _panel(
      'How to report an issue',
      child: Column(children: const [
        _Step(1, Icons.photo_camera_rounded, 'Take a live photo',
            'Open the camera in "Report an Issue". Your GPS is tagged automatically — no gallery uploads, so reports can\'t be faked.'),
        _Step(2, Icons.record_voice_over_rounded, 'Describe it (type or speak)',
            'Type the problem, or tap the mic and speak in English, Hindi, Telugu or Hinglish.'),
        _Step(3, Icons.send_rounded, 'Submit',
            'We score the urgency and send it to the right department automatically.'),
        _Step(4, Icons.timeline_rounded, 'Track the fix',
            'Follow your complaint\'s status in "My Complaints" until it\'s resolved.'),
      ]),
    );
  }

  Widget _faqs() {
    const items = [
      [
        'Do I need to create an account?',
        'No. You can report a civic issue straight away. A phone number is optional, only so the department can update you.'
      ],
      [
        'Why camera-only — can\'t I upload from my gallery?',
        'To keep complaints genuine. A live photo is tagged with your GPS at the moment you shoot, so the picture and the location always match and old or fake images can\'t be submitted.'
      ],
      [
        'Which languages can I speak?',
        'English, हिंदी (Hindi), తెలుగు (Telugu) and Hinglish. Pick your language next to the mic button and speak — it types for you.'
      ],
      [
        'How is priority decided?',
        'By impact, not who complained first. We combine how serious the issue is, how many people it affects, and how many people reported it — so a sewage overflow near a school outranks a single cosmetic complaint.'
      ],
      [
        'I reported something others already reported. Is that a problem?',
        'No — that actually helps. Multiple reports of the same spot are merged into one ticket and its priority goes up, so the city sees it\'s affecting many people.'
      ],
      [
        'Is my personal information safe?',
        'We only collect what\'s needed to fix the issue — the photo, location and description (and your number if you add one). It\'s used for civic resolution, not shared or sold.'
      ],
      [
        'What happens after I submit?',
        'Your complaint is auto-routed to the right department (Roads, Drainage & Sewage, Garbage & Sanitation, or Streetlights), scored for urgency, and tracked to resolution.'
      ],
    ];
    return _panel(
      'Frequently asked questions',
      child: Column(
        children: [
          for (final q in items)
            Theme(
              data: ThemeData(dividerColor: Colors.transparent, useMaterial3: true),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: 12),
                iconColor: AppColors.brandDark,
                collapsedIconColor: AppColors.low,
                title: Text(q[0], style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(q[1],
                        style: const TextStyle(color: AppColors.low, fontSize: 13.5, height: 1.4)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _languages() {
    const langs = ['English', 'हिंदी', 'తెలుగు', 'Hinglish'];
    return _panel(
      'Report in your language',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Tap the mic in the report form and speak — no typing needed.',
            style: TextStyle(color: AppColors.low, fontSize: 13, height: 1.35)),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final l in langs)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.brand.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.brand.withValues(alpha: 0.35)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.mic_rounded, size: 14, color: AppColors.brandDark),
                const SizedBox(width: 6),
                Text(l, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.brandDark)),
              ]),
            ),
        ]),
      ]),
    );
  }

  Widget _contact() {
    return _panel(
      'Still need help?',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
        _ContactRow(Icons.call_rounded, 'City helpline', '1800-CIVIC-FIX (toll-free)'),
        SizedBox(height: 12),
        _ContactRow(Icons.mail_outline_rounded, 'Email', 'support@civicfix.app'),
        SizedBox(height: 12),
        _ContactRow(Icons.schedule_rounded, 'Hours', 'Mon–Sat, 9 AM – 7 PM'),
        SizedBox(height: 12),
        _ContactRow(Icons.warning_amber_rounded, 'Emergency', 'For fire, medical or crime, call 112 — not this app.'),
      ]),
    );
  }

  Widget _panel(String title, {required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 14),
        child,
      ]),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(this.n, this.icon, this.title, this.body);
  final int n;
  final IconData icon;
  final String title, body;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 30,
          height: 30,
          decoration: const BoxDecoration(color: AppColors.brandDark, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text('$n',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(icon, size: 16, color: AppColors.brand),
              const SizedBox(width: 6),
              Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700))),
            ]),
            const SizedBox(height: 2),
            Text(body, style: const TextStyle(color: AppColors.low, fontSize: 12.5, height: 1.35)),
          ]),
        ),
      ]),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow(this.icon, this.label, this.value);
  final IconData icon;
  final String label, value;
  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 18, color: AppColors.brandDark),
      const SizedBox(width: 10),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
          const SizedBox(height: 1),
          Text(value, style: const TextStyle(color: AppColors.low, fontSize: 12.5, height: 1.3)),
        ]),
      ),
    ]);
  }
}
