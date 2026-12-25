import 'package:flutter/foundation.dart';

import '../data/seed.dart';
import '../models/models.dart';
import '../services/ai_engine.dart';
import '../services/security.dart';
import '../services/storage.dart';
import '../l10n/tr.dart';

/// Single source of truth. Every screen reads from and writes through here,
/// so UI, database and AI engine are always in sync.
class AppState extends ChangeNotifier {
  final Storage _storage = Storage();
  Db db = Db();
  UserAccount? user;
  bool loading = true;

  Future<void> init() async {
    await _storage.init();
    gEnglish = _storage.loadEnglish();
    var loaded = _storage.loadDb();
    if (loaded == null || loaded.users.isEmpty) {
      loaded = buildSeed();
      await _storage.saveDb(loaded);
    }
    db = loaded;
    final sid = _storage.loadSession();
    if (sid != null) {
      final matches = db.users.where((u) => u.id == sid && !u.suspended);
      user = matches.isEmpty ? null : matches.first;
    }
    loading = false;
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    gEnglish = !gEnglish;
    await _storage.saveEnglish(gEnglish);
    notifyListeners();
  }

  Future<void> _commit() async {
    await _storage.saveDb(db);
    notifyListeners();
  }

  // ---------------------------------------------------------------- auth

  /// Returns null on success, otherwise an Arabic error message.
  Future<String?> login(String email, String password) async {
    final e = email.trim().toLowerCase();
    final matches = db.users.where((u) => u.email.toLowerCase() == e);
    if (matches.isEmpty)
      return tr('البريد الإلكتروني أو كلمة المرور غير صحيحة',
          'Incorrect email or password');
    final u = matches.first;
    if (Security.hash(password, u.salt) != u.passwordHash) {
      return tr('البريد الإلكتروني أو كلمة المرور غير صحيحة',
          'Incorrect email or password');
    }
    if (u.suspended)
      return tr('تم إيقاف هذا الحساب. تواصل مع الإدارة.',
          'This account has been suspended. Contact the administrator.');
    user = u;
    await _storage.saveSession(u.id);
    notifyListeners();
    return null;
  }

  Future<String?> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    int? age,
    String orgName = '',
    String guardianName = '',
    String guardianEmail = '',
    bool guardianConsent = false,
  }) async {
    final e = email.trim().toLowerCase();
    if (name.trim().isEmpty) return tr('الاسم مطلوب', 'Name is required');
    if (!e.contains('@') || !e.contains('.'))
      return tr('بريد إلكتروني غير صالح', 'Invalid email address');
    if (password.length < 8)
      return tr('كلمة المرور يجب ألا تقل عن 8 أحرف',
          'Password must be at least 8 characters');
    if (db.users.any((u) => u.email.toLowerCase() == e)) {
      return tr('هذا البريد مسجّل بالفعل', 'This email is already registered');
    }
    if (role == UserRole.admin)
      return tr('نوع حساب غير مسموح', 'Account type not allowed');

    if (role == UserRole.talent) {
      if (age == null || age < 6 || age > 30)
        return tr(
            'العمر يجب أن يكون بين 6 و30 سنة', 'Age must be between 6 and 30');
      if (age < 18) {
        if (guardianName.trim().isEmpty || !guardianEmail.contains('@')) {
          return tr('بيانات ولي الأمر مطلوبة للقاصرين',
              'Guardian details are required for minors');
        }
        if (!guardianConsent)
          return tr('موافقة ولي الأمر مطلوبة لإنشاء الحساب',
              'Guardian consent is required to create the account');
      }
    } else if (orgName.trim().isEmpty) {
      return tr('اسم الجهة مطلوب', 'Organization name is required');
    }

    final salt = Security.newSalt();
    final u = UserAccount(
      id: Security.newId(),
      name: name.trim(),
      email: e,
      salt: salt,
      passwordHash: Security.hash(password, salt),
      role: role,
      age: role == UserRole.talent ? age : null,
      orgName: orgName.trim(),
      verified: role == UserRole.talent, // trainers/orgs wait for admin review
      guardianName: guardianName.trim(),
      guardianEmail: guardianEmail.trim(),
      guardianConsent: guardianConsent,
      onboarded: role != UserRole.talent, // new talents start with the quiz
    );
    db.users.add(u);
    user = u;
    await _storage.saveSession(u.id);
    await _commit();
    return null;
  }

  Future<void> logout() async {
    user = null;
    await _storage.saveSession(null);
    notifyListeners();
  }

  Future<void> resetAllData() async {
    db = buildSeed();
    user = null;
    await _storage.saveSession(null);
    await _commit();
  }

  // ------------------------------------------------------------- profile

  Future<void> updateProfile({
    String? name,
    String? bio,
    String? city,
    bool? share,
    List<String>? interests,
  }) async {
    final u = user!;
    if (name != null && name.trim().isNotEmpty) u.name = name.trim();
    if (bio != null) u.bio = bio.trim();
    if (city != null) u.city = city.trim();
    if (share != null) {
      // minors can only be shared once a guardian has consented
      u.shareWithOrgs = share && (!u.isMinor || u.guardianConsent);
    }
    if (interests != null) u.interests = interests;
    await _commit();
  }

  Future<void> addSkill(Skill s) async {
    user!.skills
        .removeWhere((x) => x.name == s.name && x.categoryId == s.categoryId);
    user!.skills.add(s);
    await _commit();
  }

  Future<void> removeSkill(Skill s) async {
    user!.skills.remove(s);
    await _commit();
  }

  Future<void> addProject(String title, String desc, String cat) async {
    user!.projects.add(Project(
        id: Security.newId(),
        title: title,
        description: desc,
        categoryId: cat));
    await _commit();
  }

  Future<void> removeProject(String id) async {
    user!.projects.removeWhere((p) => p.id == id);
    await _commit();
  }

  Future<void> addAchievement(String title, String issuer, String cat) async {
    user!.achievements.add(Achievement(
        id: Security.newId(),
        title: title,
        issuer: issuer,
        date: today(),
        categoryId: cat));
    await _commit();
  }

  Future<void> removeAchievement(String id) async {
    user!.achievements.removeWhere((a) => a.id == id);
    await _commit();
  }

  // ---------------------------------------------------------- assessment

  /// Ends the first-run quiz (finished or skipped) and opens the main app.
  Future<void> completeOnboarding() async {
    user!.onboarded = true;
    await _commit();
  }

  Future<Map<String, double>> submitAssessment(List<int?> answers) async {
    final scores = AiEngine.scoreAssessment(answers);
    user!.assessmentHistory.add(scores);
    if (user!.assessmentHistory.length > 10)
      user!.assessmentHistory.removeAt(0);
    await _commit();
    return scores;
  }

  // ---------------------------------------------------------------- path

  Future<void> toggleStep(String stepId) async {
    final u = user!;
    if (u.completedSteps.contains(stepId)) {
      u.completedSteps.remove(stepId);
    } else {
      u.completedSteps.add(stepId);
    }
    await _commit();
  }

  // --------------------------------------------------------- opportunities

  List<Opportunity> get approvedOpportunities =>
      db.opportunities.where((o) => o.approved).toList();

  bool hasApplied(String oppId) =>
      db.applications.any((a) => a.oppId == oppId && a.userId == user!.id);

  Future<String?> apply(Opportunity o, String note) async {
    final u = user!;
    if (hasApplied(o.id))
      return tr('سبق أن قدّمت على هذه الفرصة',
          'You have already applied to this opportunity');
    if (u.age != null && (u.age! < o.minAge || u.age! > o.maxAge)) {
      return tr('عمرك خارج الفئة العمرية المطلوبة',
          'Your age is outside the required range');
    }
    db.applications.add(Application(
      id: Security.newId(),
      oppId: o.id,
      userId: u.id,
      userName: u.publicName,
      note: note.trim(),
      date: today(),
    ));
    await _commit();
    return null;
  }

  List<Application> get myApplications =>
      db.applications.where((a) => a.userId == user!.id).toList();

  Opportunity? oppById(String id) {
    for (final o in db.opportunities) {
      if (o.id == id) return o;
    }
    return null;
  }

  // ----------------------------------------------------------- community

  List<Post> get visiblePosts =>
      db.posts.where((p) => !p.hidden).toList().reversed.toList();

  Future<void> addPost(String text, String cat) async {
    final u = user!;
    db.posts.add(Post(
      id: Security.newId(),
      authorId: u.id,
      authorName: u.role == UserRole.talent ? u.publicName : u.displayName,
      text: text.trim(),
      categoryId: cat,
      date: today(),
    ));
    await _commit();
  }

  Future<void> toggleLike(Post p) async {
    final id = user!.id;
    p.likes.contains(id) ? p.likes.remove(id) : p.likes.add(id);
    await _commit();
  }

  Future<void> reportPost(Post p, String reason) async {
    db.reports.add(Report(
      id: Security.newId(),
      targetType: 'post',
      targetId: p.id,
      preview: p.text,
      reporterId: user!.id,
      reason: reason,
      date: today(),
    ));
    await _commit();
  }

  Future<void> reportOpportunity(Opportunity o, String reason) async {
    db.reports.add(Report(
      id: Security.newId(),
      targetType: 'opportunity',
      targetId: o.id,
      preview: o.title,
      reporterId: user!.id,
      reason: reason,
      date: today(),
    ));
    await _commit();
  }

  // ------------------------------------------------------- organizations

  bool get canPublish => user != null && user!.role.isOrgLike && user!.verified;

  List<Opportunity> get myOpportunities => db.opportunities
      .where((o) => o.orgId == user!.id && o.status != 'removed')
      .toList();

  Future<void> saveOpportunity(Opportunity o, {required bool isNew}) async {
    if (isNew) {
      db.opportunities.add(o);
    } else {
      o.status = 'pending'; // edits are re-reviewed
    }
    await _commit();
  }

  Future<void> removeOpportunity(Opportunity o) async {
    o.status = 'removed';
    await _commit();
  }

  List<Application> applicationsFor(String oppId) =>
      db.applications.where((a) => a.oppId == oppId).toList();

  Future<void> setApplicationStatus(Application a, String status) async {
    a.status = status;
    await _commit();
  }

  UserAccount? userById(String id) {
    for (final u in db.users) {
      if (u.id == id) return u;
    }
    return null;
  }

  /// Talent profiles an organization is allowed to see.
  List<UserAccount> get shareableTalents => db.users
      .where((u) =>
          u.role == UserRole.talent &&
          u.shareWithOrgs &&
          !u.suspended &&
          (!u.isMinor || u.guardianConsent))
      .toList();

  // --------------------------------------------------------------- admin

  List<UserAccount> get pendingVerifications => db.users
      .where((u) => u.role.isOrgLike && !u.verified && !u.suspended)
      .toList();

  List<Opportunity> get pendingOpportunities =>
      db.opportunities.where((o) => o.status == 'pending').toList();

  List<Report> get openReports =>
      db.reports.where((r) => r.status == 'open').toList();

  Future<void> verifyUser(UserAccount u, bool ok) async {
    if (ok) {
      u.verified = true;
    } else {
      u.suspended = true;
    }
    await _commit();
  }

  Future<void> setSuspended(UserAccount u, bool v) async {
    if (u.role == UserRole.admin) return;
    u.suspended = v;
    await _commit();
  }

  Future<void> reviewOpportunity(Opportunity o, bool approve) async {
    o.status = approve ? 'approved' : 'removed';
    await _commit();
  }

  Future<void> resolveReport(Report r, {required bool takeAction}) async {
    if (takeAction) {
      if (r.targetType == 'post') {
        for (final p in db.posts) {
          if (p.id == r.targetId) p.hidden = true;
        }
      } else {
        for (final o in db.opportunities) {
          if (o.id == r.targetId) o.status = 'removed';
        }
      }
    }
    r.status = 'resolved';
    await _commit();
  }

  Future<void> hidePost(Post p, bool hidden) async {
    p.hidden = hidden;
    await _commit();
  }
}
