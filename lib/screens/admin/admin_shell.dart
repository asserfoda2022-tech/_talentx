import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/catalog.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../l10n/tr.dart';

/// Central moderation dashboard.
class AdminShell extends StatelessWidget {
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tr('لوحة التحكم', 'Dashboard')),
          actions: [
            IconButton(
              tooltip: tr('إعادة ضبط البيانات التجريبية', 'Reset demo data'),
              icon: const Icon(Icons.restart_alt),
              onPressed: () async {
                if (await confirm(
                    context,
                    tr('سيتم حذف كل البيانات وإعادة البيانات التجريبية. متابعة؟',
                        'All data will be deleted and the demo data restored. Continue?'))) {
                  await app.resetAllData();
                }
              },
            ),
            IconButton(
              tooltip: tr('تسجيل الخروج', 'Log out'),
              icon: const Icon(Icons.logout),
              onPressed: () => app.logout(),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: tr('نظرة عامة', 'Overview')),
              Tab(
                  text: tr('التحقق (${app.pendingVerifications.length})',
                      'Verification (${app.pendingVerifications.length})')),
              Tab(
                  text: tr('الفرص (${app.pendingOpportunities.length})',
                      'Opportunities (${app.pendingOpportunities.length})')),
              Tab(
                  text: tr('البلاغات (${app.openReports.length})',
                      'Reports (${app.openReports.length})')),
              Tab(text: tr('المستخدمون', 'Users')),
            ],
          ),
        ),
        body: const TabBarView(children: [
          _Overview(),
          _Verification(),
          _OppReview(),
          _Reports(),
          _Users(),
        ]),
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview();
  @override
  Widget build(BuildContext context) {
    final db = context.watch<AppState>().db;
    final talents = db.users.where((u) => u.role == UserRole.talent).length;
    final orgs = db.users.where((u) => u.role.isOrgLike).length;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [
        StatTile(
            icon: Icons.person,
            value: '$talents',
            label: tr('موهبة', 'Talent')),
        StatTile(
            icon: Icons.business,
            value: '$orgs',
            label: tr('جهة', 'Organizations')),
      ]),
      Row(children: [
        StatTile(
            icon: Icons.campaign,
            value: '${db.opportunities.where((o) => o.approved).length}',
            label: tr('فرصة منشورة', 'Published')),
        StatTile(
            icon: Icons.assignment,
            value: '${db.applications.length}',
            label: tr('تقديم', 'Applications')),
      ]),
      Row(children: [
        StatTile(
            icon: Icons.forum,
            value: '${db.posts.length}',
            label: tr('مشاركة', 'Post')),
        StatTile(
            icon: Icons.flag,
            value: '${db.reports.where((r) => r.status == 'open').length}',
            label: tr('بلاغ مفتوح', 'Open reports')),
      ]),
    ]);
  }
}

class _Verification extends StatelessWidget {
  const _Verification();
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final list = app.pendingVerifications;
    if (list.isEmpty) {
      return EmptyState(
          icon: Icons.verified_user,
          message: tr('لا توجد طلبات تحقق', 'No verification requests'));
    }
    return ListView(padding: const EdgeInsets.all(16), children: [
      for (final u in list)
        Card(
          child: ListTile(
            title: Text(td(u.displayName)),
            subtitle: Text('${u.role.label} • ${td(u.name)} • ${u.email}'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                  tooltip: tr('اعتماد', 'Approve'),
                  icon: const Icon(Icons.check_circle, color: Colors.green),
                  onPressed: () => app.verifyUser(u, true)),
              IconButton(
                  tooltip: tr('رفض', 'Reject'),
                  icon: const Icon(Icons.cancel, color: Colors.red),
                  onPressed: () => app.verifyUser(u, false)),
            ]),
          ),
        ),
    ]);
  }
}

class _OppReview extends StatelessWidget {
  const _OppReview();
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final list = app.pendingOpportunities;
    if (list.isEmpty) {
      return EmptyState(
          icon: Icons.task_alt,
          message: tr('لا توجد فرص بانتظار المراجعة',
              'No opportunities waiting for review'));
    }
    return ListView(padding: const EdgeInsets.all(16), children: [
      for (final o in list)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(td(o.title),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              Text(
                  '${td(o.type)} • ${categoryById(o.categoryId).name} • ${td(o.orgName)}'),
              const SizedBox(height: 4),
              Text(td(o.description)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(42)),
                    onPressed: () => app.reviewOpportunity(o, true),
                    child: Text(tr('موافقة', 'Approve')),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(42)),
                    onPressed: () => app.reviewOpportunity(o, false),
                    child: Text(tr('رفض', 'Reject')),
                  ),
                ),
              ]),
            ]),
          ),
        ),
    ]);
  }
}

class _Reports extends StatelessWidget {
  const _Reports();
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final list = app.openReports;
    if (list.isEmpty) {
      return EmptyState(
          icon: Icons.flag_outlined,
          message: tr('لا توجد بلاغات مفتوحة', 'No open reports'));
    }
    return ListView(padding: const EdgeInsets.all(16), children: [
      for (final r in list)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  r.targetType == 'post'
                      ? tr('مشاركة', 'Post')
                      : tr('فرصة', 'Opportunity'),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(td(r.preview)),
              Text(
                  tr('السبب: ${td(r.reason)} • ${r.date}',
                      'Reason: ${td(r.reason)} • ${r.date}'),
                  style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(42)),
                    onPressed: () => app.resolveReport(r, takeAction: true),
                    child: Text(tr('إخفاء/حذف المحتوى', 'Hide/remove content')),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(42)),
                    onPressed: () => app.resolveReport(r, takeAction: false),
                    child: Text(tr('تجاهل', 'Dismiss')),
                  ),
                ),
              ]),
            ]),
          ),
        ),
    ]);
  }
}

class _Users extends StatelessWidget {
  const _Users();
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final users = app.db.users.where((u) => u.role != UserRole.admin).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      for (final u in users)
        Card(
          child: SwitchListTile(
            title: Text('${td(u.displayName)} (${u.role.label})'),
            subtitle: Text(
                '${u.email}${u.role.isOrgLike ? (u.verified ? tr(' • موثّق', ' • Verified') : tr(' • غير موثّق', ' • Not verified')) : ''}'),
            value: !u.suspended,
            onChanged: (active) => app.setSuspended(u, !active),
          ),
        ),
    ]);
  }
}
