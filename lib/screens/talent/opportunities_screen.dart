import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/catalog.dart';
import '../../models/models.dart';
import '../../services/ai_engine.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../l10n/tr.dart';

class OpportunitiesScreen extends StatefulWidget {
  const OpportunitiesScreen({super.key});
  @override
  State<OpportunitiesScreen> createState() => _OpportunitiesScreenState();
}

class _OpportunitiesScreenState extends State<OpportunitiesScreen> {
  String? _cat;
  bool _showApps = false;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final u = app.user!;

    if (_showApps)
      return _MyApplications(onBack: () => setState(() => _showApps = false));

    var matches = AiEngine.matchOpportunities(u, app.db.opportunities);
    if (_cat != null)
      matches = matches.where((m) => m.opp.categoryId == _cat).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(children: [
          Expanded(
            child: Text(tr('الفرص والمسابقات', 'Opportunities & competitions'),
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
          ),
          TextButton.icon(
            onPressed: () => setState(() => _showApps = true),
            icon: const Icon(Icons.assignment_turned_in),
            label: Text(tr('طلباتي', 'My applications')),
          ),
        ]),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: ChoiceChip(
                    label: Text(tr('الكل', 'All')),
                    selected: _cat == null,
                    onSelected: (_) => setState(() => _cat = null)),
              ),
              for (final c in kCategories)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: ChoiceChip(
                      label: Text(c.name),
                      selected: _cat == c.id,
                      onSelected: (_) => setState(() => _cat = c.id)),
                ),
            ],
          ),
        ),
        if (matches.isEmpty)
          EmptyState(
              icon: Icons.search_off,
              message: tr('لا توجد فرص مناسبة لعمرك ومجالك حاليًا',
                  'No opportunities for your age and field right now'))
        else
          for (final m in matches) _OppCard(match: m),
      ],
    );
  }
}

class _OppCard extends StatelessWidget {
  final OppMatch match;
  const _OppCard({required this.match});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final o = match.opp;
    final applied = app.hasApplied(o.id);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showDetails(context, match),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(td(o.title),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              Chip(
                label: Text(tr('توافق ${match.score.round()}%',
                    'Match ${match.score.round()}%')),
                visualDensity: VisualDensity.compact,
              ),
            ]),
            Text('${td(o.type)} • ${td(o.orgName)}'),
            const SizedBox(height: 6),
            Wrap(spacing: 6, children: [
              CategoryChip(o.categoryId),
              Chip(
                  avatar: const Icon(Icons.event, size: 16),
                  label: Text(o.deadline, style: const TextStyle(fontSize: 12)),
                  visualDensity: VisualDensity.compact),
              if (applied)
                Chip(
                    avatar: Icon(Icons.check, size: 16),
                    label: Text(tr('تم التقديم', 'Applied'),
                        style: TextStyle(fontSize: 12)),
                    visualDensity: VisualDensity.compact),
            ]),
            if (match.reasons.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                    tr('لماذا اقترحناها؟ ${match.reasons.take(2).join(' • ')}',
                        'Why this suggestion? ${match.reasons.take(2).join(' • ')}'),
                    style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.outline)),
              ),
          ]),
        ),
      ),
    );
  }

  void _showDetails(BuildContext context, OppMatch m) {
    final app = context.read<AppState>();
    final o = m.opp;
    final note = TextEditingController();
    showForm(
      context,
      StatefulBuilder(builder: (ctx, setS) {
        final applied = app.hasApplied(o.id);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(td(o.title), style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text('${td(o.type)} • ${td(o.orgName)} • ${td(o.city)}'),
            const SizedBox(height: 10),
            Text(td(o.description)),
            const SizedBox(height: 8),
            Text(tr(
                'العمر: ${o.minAge}–${o.maxAge} • المستوى الأدنى: ${kLevelNames[o.minLevel]}',
                'Age: ${o.minAge}–${o.maxAge} • Minimum level: ${kLevelNames[o.minLevel]}')),
            Text(tr('آخر موعد: ${o.deadline}', 'Deadline: ${o.deadline}')),
            const SizedBox(height: 14),
            if (!applied) ...[
              TextField(
                controller: note,
                maxLines: 3,
                decoration: InputDecoration(
                    labelText: tr('لماذا تريد المشاركة؟ (اختياري)',
                        'Why do you want to join? (optional)')),
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: () async {
                  final err = await app.apply(o, note.text);
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  snack(
                      context,
                      err ??
                          tr('تم إرسال طلب التقديم ✅', 'Application sent ✅'));
                },
                child: Text(tr('قدّم الآن', 'Apply now')),
              ),
            ] else
              RoleBanner(
                  text: tr('سبق أن قدّمت على هذه الفرصة.',
                      'You have already applied to this opportunity.'),
                  color: Colors.green,
                  icon: Icons.check_circle),
            TextButton.icon(
              onPressed: () async {
                await app.reportOpportunity(o, 'محتوى غير مناسب');
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                snack(context,
                    tr('تم إرسال البلاغ للمراجعة', 'Report sent for review'));
              },
              icon: const Icon(Icons.flag_outlined),
              label:
                  Text(tr('الإبلاغ عن هذه الفرصة', 'Report this opportunity')),
            ),
          ],
        );
      }),
    );
  }
}

class _MyApplications extends StatelessWidget {
  final VoidCallback onBack;
  const _MyApplications({required this.onBack});

  String _label(String s) =>
      {
        'pending': tr('قيد المراجعة', 'Under review'),
        'accepted': tr('مقبول', 'Accepted'),
        'rejected': tr('مرفوض', 'Rejected')
      }[s] ??
      s;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final apps = app.myApplications.reversed.toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(children: [
          IconButton(
              onPressed: onBack,
              icon: Icon(gEnglish ? Icons.arrow_back : Icons.arrow_forward)),
          Text(tr('طلبات التقديم', 'Applications'),
              style: Theme.of(context).textTheme.titleLarge),
        ]),
        if (apps.isEmpty)
          EmptyState(
              icon: Icons.inbox,
              message: tr('لم تقدّم على أي فرصة بعد',
                  'You have not applied to any opportunity yet'))
        else
          for (final a in apps)
            Card(
              child: ListTile(
                title: Text(td(app.oppById(a.oppId)?.title ?? 'فرصة محذوفة')),
                subtitle: Text('${a.date} • ${_label(a.status)}'),
                trailing: Icon(
                  a.status == 'accepted'
                      ? Icons.check_circle
                      : a.status == 'rejected'
                          ? Icons.cancel
                          : Icons.hourglass_top,
                  color: a.status == 'accepted'
                      ? Colors.green
                      : a.status == 'rejected'
                          ? Colors.red
                          : Colors.orange,
                ),
              ),
            ),
      ],
    );
  }
}
