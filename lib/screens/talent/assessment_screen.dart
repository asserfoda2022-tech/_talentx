import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/catalog.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../l10n/tr.dart';

class AssessmentScreen extends StatefulWidget {
  /// true when shown right after sign-up (as the app's first screen).
  final bool onboarding;
  const AssessmentScreen({super.key, this.onboarding = false});
  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  late final List<int?> _answers = List<int?>.filled(kQuestions.length, null);
  int _index = 0;
  Map<String, double>? _result;

  Future<void> _finish() async {
    final r = await context.read<AppState>().submitAssessment(_answers);
    if (!mounted) return;
    setState(() => _result = r);
  }

  @override
  Widget build(BuildContext context) {
    if (_result != null) {
      return _ResultView(scores: _result!, onboarding: widget.onboarding);
    }

    final q = kQuestions[_index];
    final last = _index == kQuestions.length - 1;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.onboarding
            ? tr('لنكتشف موهبتك', 'Let\'s discover your talent')
            : tr('اكتشاف المواهب', 'Talent discovery')),
        automaticallyImplyLeading: !widget.onboarding,
        actions: [
          const BrandMark(),
          if (widget.onboarding)
            TextButton(
              onPressed: () => context.read<AppState>().completeOnboarding(),
              child: Text(tr('تخطي', 'Skip')),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(
                value: (_index + 1) / kQuestions.length,
                minHeight: 7,
                borderRadius: BorderRadius.circular(8)),
            const SizedBox(height: 6),
            Text(
                tr('سؤال ${_index + 1} من ${kQuestions.length}',
                    'Question ${_index + 1} of ${kQuestions.length}'),
                style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 20),
            if (q.level > 0)
              Text(
                  tr(
                      'المستوى: ${[
                        '',
                        tr('سهل', 'Easy'),
                        tr('متوسط', 'Medium'),
                        tr('صعب', 'Hard')
                      ][q.level]}',
                      'Level: ${[
                        '',
                        tr('سهل', 'Easy'),
                        tr('متوسط', 'Medium'),
                        tr('صعب', 'Hard')
                      ][q.level]}'),
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.primary)),
            Text(q.text,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: [
                  for (var i = 0; i < q.options.length; i++)
                    Card(
                      color: _answers[_index] == i
                          ? Theme.of(context).colorScheme.primaryContainer
                          : null,
                      child: ListTile(
                        title: Text(q.options[i].text),
                        trailing: _answers[_index] == i
                            ? const Icon(Icons.check_circle)
                            : const Icon(Icons.circle_outlined),
                        onTap: () => setState(() => _answers[_index] = i),
                      ),
                    ),
                ],
              ),
            ),
            Row(children: [
              if (_index > 0)
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50)),
                    onPressed: () => setState(() => _index--),
                    child: Text(tr('السابق', 'Back')),
                  ),
                ),
              if (_index > 0) const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: _answers[_index] == null
                      ? null
                      : () => last ? _finish() : setState(() => _index++),
                  child: Text(last
                      ? tr('إظهار النتيجة', 'Show result')
                      : tr('التالي', 'Next')),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  final Map<String, double> scores;
  final bool onboarding;
  const _ResultView({required this.scores, this.onboarding = false});

  @override
  Widget build(BuildContext context) {
    final sorted = scores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('نتيجة التقييم', 'Assessment result')),
        automaticallyImplyLeading: !onboarding,
        actions: const [BrandMark()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          RoleBanner(
            text: tr(
                'هذه النتيجة نقطة بداية فقط. أعد التقييم مع الوقت وأضف مهاراتك '
                    'وأعمالك ليصبح الاقتراح أدق.',
                'This result is only a starting point. Retake the assessment over time and add your skills and work for better suggestions.'),
            color: Colors.teal,
            icon: Icons.lightbulb,
          ),
          for (final e in sorted)
            Card(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: ScoreBar(
                    label: categoryById(e.key).name,
                    value: e.value,
                    icon: categoryById(e.key).icon),
              ),
            ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () {
              if (onboarding) {
                context.read<AppState>().completeOnboarding();
              } else {
                Navigator.pop(context);
              }
            },
            child: Text(onboarding
                ? tr('ابدأ رحلتك', 'Start your journey')
                : tr('عرض مسارات التطوير المقترحة', 'View suggested paths')),
          ),
        ],
      ),
    );
  }
}
