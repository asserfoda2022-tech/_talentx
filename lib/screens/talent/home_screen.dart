import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/catalog.dart';
import '../../services/ai_engine.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import 'assessment_screen.dart';
import 'coach_screen.dart';
import '../../l10n/tr.dart';

class HomeScreen extends StatelessWidget {
  final void Function(int) onNavigate;
  const HomeScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final u = app.user!;
    final top = AiEngine.topCategories(u);
    final steps = AiEngine.nextSteps(u, max: 3);
    final challenge = AiEngine.dailyChallenge(u);
    final courses = AiEngine.recommendResources(u, max: 4);
    final matches =
        AiEngine.matchOpportunities(u, app.db.opportunities).take(3).toList();
    final progress = AiEngine.overallProgress(u);
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Align(
            alignment: AlignmentDirectional.centerEnd, child: BrandMark()),
        const SizedBox(height: 8),
        Text(
            tr('أهلًا ${td(u.name).split(' ').first} 👋',
                'Hi ${td(u.name).split(' ').first} 👋'),
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
        Text(tr('كل موهبة تستحق فرصة', 'Every talent deserves a chance'),
            textAlign: TextAlign.center),
        const SizedBox(height: 16),
        Card(
          color: const Color(0xFF1E2F5C),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('مستوى التطور', 'Development level'),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Row(children: [
                  SizedBox(
                    width: 84,
                    height: 84,
                    child: Stack(fit: StackFit.expand, children: [
                      CircularProgressIndicator(
                        value: (progress / 100).clamp(0.0, 1.0),
                        strokeWidth: 7,
                        color: const Color(0xFFE0A458),
                        backgroundColor: Colors.white24,
                      ),
                      Center(
                          child: Text('${progress.round()}%',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold))),
                    ]),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Text(tr('تقدمك العام', 'Your overall progress'),
                        style:
                            const TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                ]),
              ],
            ),
          ),
        ),
        Row(children: [
          StatTile(
              icon: Icons.check_circle,
              value: '${u.completedSteps.length}',
              label: tr('خطوة منجزة', 'Steps done')),
          StatTile(
              icon: Icons.folder_special,
              value: '${u.projects.length}',
              label: tr('مشروع', 'Projects')),
          StatTile(
              icon: Icons.military_tech,
              value: '${u.achievements.length}',
              label: tr('إنجاز', 'Achievements')),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AssessmentScreen())),
              icon: const Icon(Icons.psychology),
              label: Text(tr('اكتشف موهبتك', 'Discover talent')),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50)),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CoachScreen())),
              icon: const Icon(Icons.smart_toy),
              label: Text(tr('المدرّب الذكي', 'Smart Coach')),
            ),
          ),
        ]),
        SectionTitle(tr('مجالاتك الأقرب (اقتراحات الذكاء الاصطناعي)',
            'Your closest fields (AI suggestions)')),
        if (top.isEmpty)
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(tr(
                  'لم تظهر مجالات بعد. أجرِ التقييم أو أضف اهتماماتك ومهاراتك '
                      'من ملفك الشخصي لنقترح لك أفضل المجالات.',
                  'No fields yet. Take the assessment or add your interests and skills in your profile so we can suggest the best fields.')),
            ),
          )
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(children: [
                for (final c in top) ...[
                  ScoreBar(
                      label: categoryById(c.categoryId).name,
                      value: c.score,
                      icon: categoryById(c.categoryId).icon),
                  if (c.reasons.isNotEmpty)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(c.reasons.first,
                          style:
                              TextStyle(fontSize: 12, color: scheme.outline)),
                    ),
                ],
                const SizedBox(height: 8),
                Text(
                    tr('هذه اقتراحات قابلة للمراجعة وليست حكمًا نهائيًا على موهبتك.',
                        'These are suggestions you can revisit, not a final verdict on your talent.'),
                    style: TextStyle(fontSize: 11, color: scheme.outline)),
              ]),
            ),
          ),
        if (challenge != null) ...[
          SectionTitle(tr('تحدي اليوم', 'Today\'s challenge')),
          Card(
            color: scheme.primaryContainer,
            child: ListTile(
              leading: Icon(challenge.step.type.icon),
              title: Text(challenge.step.title),
              subtitle: Text(challenge.step.description),
              trailing: IconButton(
                icon: const Icon(Icons.check_circle_outline),
                tooltip: tr('تم الإنجاز', 'Mark as done'),
                onPressed: () {
                  app.toggleStep(challenge.step.id);
                  snack(
                      context,
                      tr('أحسنت! تم تسجيل الخطوة 🎉',
                          'Well done! Step recorded 🎉'));
                },
              ),
            ),
          ),
        ],
        if (steps.isNotEmpty) ...[
          SectionTitle(tr('خطواتك التالية', 'Your next steps'),
              trailing: TextButton(
                  onPressed: () => onNavigate(1),
                  child: Text(tr('كل المسارات', 'All paths')))),
          for (final s in steps)
            Card(
              child: ListTile(
                leading: Icon(s.step.type.icon),
                title: Text(s.step.title),
                subtitle: Text('${s.step.type.label} • ${s.why}'),
              ),
            ),
        ],
        if (courses.isNotEmpty) ...[
          SectionTitle(
              tr('كورسات ومصادر مقترحة لك', 'Suggested courses and resources')),
          for (final c in courses)
            Card(child: ResourceTile(resource: c.resource, why: c.why)),
        ],
        SectionTitle(tr('فرص مرشّحة لك', 'Opportunities for you'),
            trailing: TextButton(
                onPressed: () => onNavigate(2),
                child: Text(tr('عرض الكل', 'View all')))),
        if (matches.isEmpty)
          EmptyState(
              icon: Icons.search_off,
              message: tr(
                  'لا توجد فرص مناسبة الآن', 'No suitable opportunities now'))
        else
          for (final m in matches)
            Card(
              child: ListTile(
                leading: CircleAvatar(child: Text('${m.score.round()}')),
                title: Text(td(m.opp.title)),
                subtitle: Text('${td(m.opp.type)} • ${td(m.opp.orgName)}'),
                onTap: () => onNavigate(2),
              ),
            ),
      ],
    );
  }
}
