import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/catalog.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../l10n/tr.dart';

class ApplicationsScreen extends StatelessWidget {
  const ApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final opps = app.myOpportunities;
    final entries = <MapEntry<Opportunity, Application>>[];
    for (final o in opps) {
      for (final a in app.applicationsFor(o.id)) {
        entries.add(MapEntry(o, a));
      }
    }
    if (entries.isEmpty) {
      return EmptyState(
          icon: Icons.inbox,
          message: tr('لا توجد تقديمات على فرصك حتى الآن',
              'No applications to your opportunities yet'));
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final e in entries)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(td(e.value.userName),
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('${td(e.key.title)} • ${e.value.date}'),
                    if (e.value.note.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text('"${e.value.note}"'),
                      ),
                    const SizedBox(height: 8),
                    if (e.value.status == 'pending')
                      Row(children: [
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(42)),
                            onPressed: () =>
                                app.setApplicationStatus(e.value, 'accepted'),
                            child: Text(tr('قبول', 'Accept')),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(42)),
                            onPressed: () =>
                                app.setApplicationStatus(e.value, 'rejected'),
                            child: Text(tr('رفض', 'Reject')),
                          ),
                        ),
                      ])
                    else
                      Chip(
                        label: Text(e.value.status == 'accepted'
                            ? tr('تم القبول', 'Accepted')
                            : tr('تم الرفض', 'Rejected')),
                        avatar: Icon(
                            e.value.status == 'accepted'
                                ? Icons.check_circle
                                : Icons.cancel,
                            color: e.value.status == 'accepted'
                                ? Colors.green
                                : Colors.red),
                      ),
                  ]),
            ),
          ),
      ],
    );
  }
}
