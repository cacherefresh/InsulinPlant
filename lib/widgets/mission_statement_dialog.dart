import 'dart:ui';

import 'package:flutter/material.dart';

import '../data/mission_docs.dart';
import 'common.dart';
import 'simple_markdown.dart';

const _barrier = Color(0x99000000);
const _paneFill = Color(0xD91A0B2E);
const _paneBorder = Color(0x4DC084FC);
const _glow = Color(0x99A855F7);
const _eyebrow = Color(0xFFD8B4FE);
const _closeBorder = Color(0x66C084FC);
const _closeText = Color(0xFFE9D5FF);
const _body = Color(0xE6FFFFFF);
const _curve = Cubic(0.22, 1.0, 0.36, 1.0);
const _investigationalNote =
    'Plant-made insulin is investigational. No FDA-approved plant-made insulin '
    'exists. A cure is a research goal, not a current capability.';

/// Opens the Mission Statement pane. Escape and a tap outside dismiss it
/// because [barrierDismissible] is true on the dialog route.
Future<void> showMissionStatementDialog(BuildContext context) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close',
    barrierColor: _barrier,
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (context, animation, secondaryAnimation) {
      return const MissionStatementDialog();
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: _curve);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.98, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class MissionStatementDialog extends StatefulWidget {
  const MissionStatementDialog({super.key});

  @override
  State<MissionStatementDialog> createState() => _MissionStatementDialogState();
}

class _MissionStatementDialogState extends State<MissionStatementDialog> {
  int _tab = 0;
  final _scroll = ScrollController();
  late final Future<String> _mission = loadMissionMarkdown();
  late final Future<String> _letter = loadFounderLetterMarkdown();
  late final Future<String> _missionAlt = loadMissionAltMarkdown();
  late final Future<String> _letterAlt = loadFounderLetterAltMarkdown();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _selectTab(int tab) {
    setState(() => _tab = tab);
    if (_scroll.hasClients) {
      _scroll.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.8;
    const bodyStyle = TextStyle(
      fontSize: 15,
      height: 1.6,
      color: _body,
    );
    const headingStyle = TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: Colors.white,
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 560, maxHeight: maxHeight),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: _glow,
                    blurRadius: 40,
                    spreadRadius: -12,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Material(
                    color: _paneFill,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: _paneBorder, width: 1),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'INSULIN PLANT',
                            style: const TextStyle(
                              fontSize: 11,
                              letterSpacing: 3.3,
                              color: _eyebrow,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Semantics(
                            header: true,
                            child: const Text(
                              'Mission Statement',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SegmentedButton<int>(
                            segments: const [
                              ButtonSegment<int>(
                                value: 0,
                                label: Text('Mission'),
                              ),
                              ButtonSegment<int>(
                                value: 1,
                                label: Text('Founder letter'),
                              ),
                            ],
                            selected: {_tab},
                            onSelectionChanged: (next) => _selectTab(next.first),
                            showSelectedIcon: false,
                            style: SegmentedButton.styleFrom(
                              foregroundColor: _closeText,
                              selectedForegroundColor: Colors.white,
                              selectedBackgroundColor: const Color(0x66C084FC),
                              backgroundColor: const Color(0x33C084FC),
                              side: const BorderSide(color: _closeBorder),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Expanded(
                            child: Scrollbar(
                              controller: _scroll,
                              thumbVisibility: true,
                              child: SingleChildScrollView(
                                controller: _scroll,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _DraftSection(
                                      label: "ROB'S DRAFT",
                                      future: _tab == 0 ? _mission : _letter,
                                      bodyStyle: bodyStyle,
                                      headingStyle: headingStyle,
                                    ),
                                    if (_tab == 0) ...[
                                      const SizedBox(height: 16),
                                      const RobPlaceholder(entryId: 'mission'),
                                      const SizedBox(height: 16),
                                      const RobPlaceholder(
                                        entryId: 'cure_patent_precedent',
                                      ),
                                    ] else ...[
                                      const SizedBox(height: 16),
                                      const RobPlaceholder(
                                        entryId: 'immunosuppression',
                                      ),
                                      const SizedBox(height: 16),
                                      const RobPlaceholder(
                                        entryId: 'history_book',
                                      ),
                                      const SizedBox(height: 16),
                                      const RobPlaceholder(
                                        entryId: 'founder_letter_raw',
                                      ),
                                    ],
                                    const SizedBox(height: 24),
                                    const Divider(color: _closeBorder, height: 1),
                                    const SizedBox(height: 24),
                                    _DraftSection(
                                      label: 'Alternative draft (Lead Scientist)',
                                      future: _tab == 0 ? _missionAlt : _letterAlt,
                                      bodyStyle: bodyStyle,
                                      headingStyle: headingStyle,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _investigationalNote,
                            style: bodyStyle.copyWith(fontSize: 14),
                          ),
                          const SizedBox(height: 16),
                          Tooltip(
                            message: 'Close',
                            child: Semantics(
                              button: true,
                              label: 'Close',
                              child: SizedBox(
                                width: double.infinity,
                                child: TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  style: TextButton.styleFrom(
                                    foregroundColor: _closeText,
                                    minimumSize: const Size.fromHeight(48),
                                    side: const BorderSide(
                                      color: _closeBorder,
                                      width: 1,
                                    ),
                                  ),
                                  child: const Text('Close'),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DraftSection extends StatelessWidget {
  const _DraftSection({
    required this.label,
    required this.future,
    required this.bodyStyle,
    required this.headingStyle,
  });

  final String label;
  final Future<String> future;
  final TextStyle bodyStyle;
  final TextStyle headingStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            letterSpacing: 3.3,
            color: _eyebrow,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        FutureBuilder<String>(
          future: future,
          builder: (context, snap) {
            if (snap.hasError) {
              return Text(
                'Could not load this draft.',
                style: bodyStyle,
              );
            }
            if (!snap.hasData) {
              // Static placeholder. A CircularProgressIndicator would
              // keep pumpAndSettle from finishing in widget tests.
              return const SizedBox(height: 24);
            }
            return SimpleMarkdown(
              snap.data!,
              bodyStyle: bodyStyle,
              headingStyle: headingStyle,
            );
          },
        ),
      ],
    );
  }
}
