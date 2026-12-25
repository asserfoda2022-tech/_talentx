import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/catalog.dart';
import '../../data/resources.dart';
import '../../services/ai_engine.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../l10n/tr.dart';

class PathsScreen extends StatelessWidget {
  const PathsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final u = app.user!;
    final ranked = AiEngine.rankCategories(u);
    final suggested =
        ranked.where((c) => c.score >= 15).map((c) => c.categoryId).toSet();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(tr('مسارات التطوير', 'Development paths'),
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold)),
        Text(tr('مصادر • تدريبات • تحديات • مشروعات',
            'Resources • Practice • Challenges • Projects')),
        const SizedBox(height: 8),
        for (final c in ranked)
          _CategoryPath(
            categoryId: c.categoryId,
            recommended: suggested.contains(c.categoryId),
          ),
      ],
    );
  }
}

class _CategoryPath extends StatelessWidget {
  final String categoryId;
  final bool recommended;
  const _CategoryPath({required this.categoryId, required this.recommended});

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final u = context.watch<AppState>().user!;
    final cat = categoryById(categoryId);
    final steps = stepsFor(categoryId);
    final progress = AiEngine.progressFor(u, categoryId);
    final level = AiEngine.levelFor(u, categoryId);

    return Card(
      child: ExpansionTile(
        initiallyExpanded: recommended,
        shape: const Border(),
        leading: Icon(cat.icon, color: Theme.of(context).colorScheme.primary),
        title: Row(children: [
          Flexible(
              child: Text(cat.name,
                  style: const TextStyle(fontWeight: FontWeight.bold))),
          if (recommended) ...[
            const SizedBox(width: 6),
            const Icon(Icons.auto_awesome, size: 16, color: Colors.amber),
          ],
        ]),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            LinearProgressIndicator(value: progress, minHeight: 6),
            const SizedBox(height: 4),
            Text(
                tr('المستوى: ${kLevelNames[level]} • ${(progress * 100).round()}%',
                    'Level: ${kLevelNames[level]} • ${(progress * 100).round()}%'),
                style: const TextStyle(fontSize: 12)),
          ]),
        ),
        children: [
          for (final s in steps)
            CheckboxListTile(
              value: u.completedSteps.contains(s.id),
              onChanged: (_) => app.toggleStep(s.id),
              secondary: Icon(s.type.icon),
              title: Text(s.title),
              subtitle: Text(
                  '${s.type.label} • ${kLevelNames[s.level]}\n${s.description}'),
              isThreeLine: true,
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, 10, 16, 2),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                  tr('كورسات ومصادر تعليمية', 'Courses and learning resources'),
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          for (final r in resourcesFor(categoryId)) ResourceTile(resource: r),
        ],
      ),
    );
  }
}
