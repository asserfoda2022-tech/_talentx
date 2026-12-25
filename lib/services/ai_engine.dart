import '../data/catalog.dart';
import '../data/resources.dart';
import '../models/models.dart';
import '../l10n/tr.dart';

class CategoryScore {
  final String categoryId;
  final double score; // 0..100
  final List<String> reasons;
  CategoryScore(this.categoryId, this.score, this.reasons);
}

class OppMatch {
  final Opportunity opp;
  final double score; // 0..100
  final List<String> reasons;
  OppMatch(this.opp, this.score, this.reasons);
}

class Suggestion {
  final PathStep step;
  final String why;
  Suggestion(this.step, this.why);
}

class ResourceSuggestion {
  final Resource resource;
  final String why;
  ResourceSuggestion(this.resource, this.why);
}

/// Offline, explainable recommendation engine (content-based scoring).
///
/// It never labels a person with a single "final" talent: it blends several
/// signals (assessments, interests, skills, projects, achievements) and always
/// returns suggestions with reasons, so results can be reviewed and refined.
class AiEngine {
  // --- Assessment ---------------------------------------------------------

  /// answers[i] = chosen option index for question i (null = skipped).
  /// Returns a score 0..100 for every category.
  static Map<String, double> scoreAssessment(List<int?> answers) {
    final raw = {for (final c in kCategories) c.id: 0.0};
    final max = {for (final c in kCategories) c.id: 0.0};

    for (var i = 0; i < kQuestions.length; i++) {
      final q = kQuestions[i];
      // maximum weight each category could have earned on this question
      for (final c in kCategories) {
        var best = 0;
        for (final o in q.options) {
          final w = o.weights[c.id] ?? 0;
          if (w > best) best = w;
        }
        max[c.id] = max[c.id]! + best;
      }
      final a = i < answers.length ? answers[i] : null;
      if (a == null || a < 0 || a >= q.options.length) continue;
      q.options[a].weights.forEach((cat, w) {
        raw[cat] = raw[cat]! + w;
      });
    }

    final out = <String, double>{};
    for (final c in kCategories) {
      final m = max[c.id]!;
      out[c.id] = m == 0 ? 0 : (raw[c.id]! / m * 100).clamp(0, 100).toDouble();
    }
    return out;
  }

  // --- Category ranking ---------------------------------------------------

  static List<CategoryScore> rankCategories(UserAccount u) {
    final result = <CategoryScore>[];
    final latest =
        u.assessmentHistory.isNotEmpty ? u.assessmentHistory.last : null;
    final previous = u.assessmentHistory.length > 1
        ? u.assessmentHistory[u.assessmentHistory.length - 2]
        : null;

    for (final c in kCategories) {
      var score = 0.0;
      final reasons = <String>[];

      if (latest != null) {
        var a = latest[c.id] ?? 0;
        // smooth with the earlier attempt so one test is never decisive
        if (previous != null) a = a * 0.65 + (previous[c.id] ?? 0) * 0.35;
        score += a * 0.5;
        if (a >= 40)
          reasons.add(tr('نتيجتك في التقييم مرتفعة في هذا المجال',
              'Your assessment score is high in this field'));
      }
      if (u.interests.contains(c.id)) {
        score += 20;
        reasons.add(tr(
            'ضمن اهتماماتك التي اخترتها', 'One of the interests you selected'));
      }
      final skills = u.skills.where((s) => s.categoryId == c.id).toList();
      if (skills.isNotEmpty) {
        final avg =
            skills.map((s) => s.level).reduce((a, b) => a + b) / skills.length;
        score += (avg / 5) * 15;
        reasons.add(tr('لديك ${skills.length} مهارة مسجلة فيه',
            'You have ${skills.length} skill(s) listed in it'));
      }
      final pr = u.projects.where((p) => p.categoryId == c.id).length;
      if (pr > 0) {
        score += (pr * 4).clamp(0, 10).toDouble();
        reasons.add(tr('أنجزت $pr مشروعًا/عملًا فيه',
            'You completed $pr project(s)/work(s) in it'));
      }
      final ac = u.achievements.where((a) => a.categoryId == c.id).length;
      if (ac > 0) {
        score += (ac * 2.5).clamp(0, 5).toDouble();
        reasons.add(tr('حصلت على $ac إنجاز/شهادة فيه',
            'You earned $ac achievement(s)/certificate(s) in it'));
      }
      result.add(CategoryScore(c.id, score.clamp(0, 100).toDouble(), reasons));
    }
    result.sort((a, b) => b.score.compareTo(a.score));
    return result;
  }

  /// Top categories with a meaningful signal (at least 1, up to [n]).
  static List<CategoryScore> topCategories(UserAccount u, {int n = 3}) {
    final ranked = rankCategories(u);
    final strong = ranked.where((c) => c.score >= 15).take(n).toList();
    return strong;
  }

  // --- Levels & progress --------------------------------------------------

  /// Level 1..3 for a category, inferred from completed steps, skills and work.
  static int levelFor(UserAccount u, String categoryId) {
    final steps = stepsFor(categoryId);
    final done = steps.where((s) => u.completedSteps.contains(s.id)).length;
    final skills = u.skills.where((s) => s.categoryId == categoryId).toList();
    final avgSkill = skills.isEmpty
        ? 0.0
        : skills.map((s) => s.level).reduce((a, b) => a + b) / skills.length;
    final pr = u.projects.where((p) => p.categoryId == categoryId).length;

    final points = done * 2 + avgSkill + pr * 1.5;
    if (points >= 9) return 3;
    if (points >= 4) return 2;
    return 1;
  }

  static double progressFor(UserAccount u, String categoryId) {
    final steps = stepsFor(categoryId);
    if (steps.isEmpty) return 0;
    final done = steps.where((s) => u.completedSteps.contains(s.id)).length;
    return done / steps.length;
  }

  /// Overall development level, 0..100.
  static double overallProgress(UserAccount u) {
    final total = kSteps.length;
    final done = u.completedSteps.length;
    final base = done / total * 70;
    final extra = (u.projects.length * 4 +
            u.achievements.length * 3 +
            u.skills.length * 1.5)
        .clamp(0, 30)
        .toDouble();
    return (base + extra).clamp(0, 100).toDouble();
  }

  // --- Learning path suggestions ------------------------------------------

  /// Next best steps: for each top category, the first unfinished step that
  /// fits the user's level (with a small stretch).
  static List<Suggestion> nextSteps(UserAccount u, {int max = 6}) {
    final cats = topCategories(u, n: 3);
    final out = <Suggestion>[];
    for (final cs in cats) {
      final level = levelFor(u, cs.categoryId);
      final steps = stepsFor(cs.categoryId)
          .where(
              (s) => !u.completedSteps.contains(s.id) && s.level <= level + 1)
          .toList();
      for (final s in steps.take(2)) {
        final why = s.level > level
            ? tr(
                'خطوة تحدٍّ لرفع مستواك في ${categoryById(cs.categoryId).name}',
                'A challenge step to raise your level in ${categoryById(cs.categoryId).name}')
            : tr(
                'مناسبة لمستواك الحالي (${kLevelNames[level]}) في ${categoryById(cs.categoryId).name}',
                'Fits your current level (${kLevelNames[level]}) in ${categoryById(cs.categoryId).name}');
        out.add(Suggestion(s, why));
      }
    }
    return out.take(max).toList();
  }

  /// A single challenge of the day, matched to the user's strongest area.
  static Suggestion? dailyChallenge(UserAccount u) {
    final cats = topCategories(u, n: 1);
    if (cats.isEmpty) return null;
    final id = cats.first.categoryId;
    final level = levelFor(u, id);
    final options = stepsFor(id)
        .where((s) =>
            (s.type == StepType.challenge || s.type == StepType.practice) &&
            !u.completedSteps.contains(s.id) &&
            s.level <= level + 1)
        .toList();
    if (options.isEmpty) return null;
    final pick = options[DateTime.now().day % options.length];
    return Suggestion(
        pick,
        tr('تحدي اليوم في ${categoryById(id).name}',
            'Today\'s challenge in ${categoryById(id).name}'));
  }

  // --- Course / resource recommendations ----------------------------------

  /// Courses and resources for the user's strongest categories, matched to
  /// their level (Arabic first), one per category in turn.
  static List<ResourceSuggestion> recommendResources(UserAccount u,
      {int max = 4}) {
    final per = <List<ResourceSuggestion>>[];
    for (final cs in topCategories(u, n: 3)) {
      final level = levelFor(u, cs.categoryId);
      final list = resourcesFor(cs.categoryId)
          .where((r) => r.level <= level + 1)
          .toList();
      list.sort((a, b) {
        if (a.ar != b.ar) return a.ar ? -1 : 1;
        return a.level.compareTo(b.level);
      });
      final why = tr('مناسب لمستواك في ${categoryById(cs.categoryId).name}',
          'Fits your level in ${categoryById(cs.categoryId).name}');
      per.add([for (final r in list.take(3)) ResourceSuggestion(r, why)]);
    }
    final out = <ResourceSuggestion>[];
    for (var i = 0; out.length < max; i++) {
      var added = false;
      for (final l in per) {
        if (i < l.length && out.length < max) {
          out.add(l[i]);
          added = true;
        }
      }
      if (!added) break;
    }
    return out;
  }

  // --- Opportunity matching -----------------------------------------------

  static List<OppMatch> matchOpportunities(
      UserAccount u, List<Opportunity> all) {
    final ranked = {for (final c in rankCategories(u)) c.categoryId: c.score};
    final matches = <OppMatch>[];
    final now = DateTime.now();

    for (final o in all.where((o) => o.approved)) {
      final reasons = <String>[];
      var score = 0.0;

      // expired?
      final d = DateTime.tryParse(o.deadline);
      if (d != null && d.isBefore(DateTime(now.year, now.month, now.day)))
        continue;

      // age eligibility is a hard filter
      if (u.age != null && (u.age! < o.minAge || u.age! > o.maxAge)) continue;

      final cat = ranked[o.categoryId] ?? 0;
      score += cat * 0.65;
      if (cat >= 30)
        reasons.add(tr(
            'تتوافق مع مجال قوتك: ${categoryById(o.categoryId).name}',
            'Matches your strength: ${categoryById(o.categoryId).name}'));
      if (u.interests.contains(o.categoryId)) {
        score += 15;
        reasons.add(tr('تطابق اهتماماتك', 'Matches your interests'));
      }
      final level = levelFor(u, o.categoryId);
      if (level >= o.minLevel) {
        score += 10;
        reasons.add(
            tr('مستواك يناسب المتطلبات', 'Your level meets the requirements'));
      } else {
        score -= 15;
      }
      if (d != null) {
        final days = d.difference(now).inDays;
        if (days >= 0 && days <= 14) {
          score += 5;
          reasons.add(tr(
              'آخر موعد قريب ($days يومًا)', 'Deadline is soon ($days days)'));
        }
      }
      if (u.city.isNotEmpty && o.city == u.city) {
        score += 5;
        reasons.add(tr('في مدينتك', 'In your city'));
      }
      matches.add(OppMatch(o, score.clamp(0, 100).toDouble(), reasons));
    }
    matches.sort((a, b) => b.score.compareTo(a.score));
    return matches;
  }

  // --- Organization side --------------------------------------------------

  /// Finds shareable talent profiles that fit an opportunity.
  static List<MapEntry<UserAccount, double>> matchTalentsForOpportunity(
      Opportunity o, List<UserAccount> talents) {
    final out = <MapEntry<UserAccount, double>>[];
    for (final t in talents) {
      if (!t.shareWithOrgs || t.suspended) continue;
      if (t.isMinor && !t.guardianConsent) continue;
      if (t.age != null && (t.age! < o.minAge || t.age! > o.maxAge)) continue;
      final r =
          rankCategories(t).firstWhere((c) => c.categoryId == o.categoryId);
      if (r.score <= 0) continue;
      out.add(MapEntry(t, r.score));
    }
    out.sort((a, b) => b.value.compareTo(a.value));
    return out;
  }

  // --- Chat-style coach ---------------------------------------------------

  /// Rule-based "TalentX Coach" answers. Works fully offline.
  static String coachReply(
      UserAccount u, String message, List<Opportunity> opps) {
    final m = message.trim().toLowerCase();
    final top = topCategories(u, n: 3);

    bool has(List<String> words) => words.any((w) => m.contains(w));

    if (has(['مرحبا', 'اهلا', 'أهلا', 'السلام']) ||
        RegExp(r'\b(hello|hi|hey)\b').hasMatch(m)) {
      return tr(
          'أهلًا ${td(u.name).split(' ').first}! أنا مدرّب TalentX الذكي. اسألني عن مواهبك، '
              'الخطوة التالية في التطوير، أو الفرص المناسبة لك.',
          'Hi ${td(u.name).split(' ').first}! I\'m the TalentX smart coach. Ask me about your talents, your next development step, or suitable opportunities.');
    }

    if (has([
      'course',
      'resource',
      'link',
      'platform',
      'كورس',
      'دورة',
      'دورات',
      'مصدر',
      'مصادر',
      'رابط',
      'منصة'
    ])) {
      final rs = recommendResources(u, max: 4);
      if (rs.isEmpty) {
        return tr(
            'أجرِ التقييم أولًا وأضف اهتماماتك، وبعدها أرشّح لك كورسات ومصادر مناسبة.',
            'Take the assessment and add your interests first, then I will recommend courses and resources for you.');
      }
      final b = StringBuffer(
          tr('كورسات ومصادر مناسبة لك:\n', 'Courses and resources for you:\n'));
      for (final x in rs) {
        b.writeln(
            '• ${x.resource.title} (${x.resource.provider})\n  ${x.resource.url}');
      }
      b.write(tr('\nتجد المزيد في تبويب "مساري" داخل كل مجال.',
          '\nFind more in the "My Path" tab inside each field.'));
      return b.toString();
    }

    if (has([
      'talent',
      'field',
      'strength',
      'discover',
      'suit',
      'موهب',
      'مجال',
      'مناسب لي',
      'اكتشف',
      'قوتي',
      'نقاط'
    ])) {
      if (top.isEmpty) {
        return tr(
            'لسه ما عندي معلومات كافية. ابدأ بإجراء تقييم اكتشاف المواهب وأضف اهتماماتك '
                'ومهاراتك، وبعدها أقدر أقترح عليك مجالات بدقة أكبر.',
            'I don\'t have enough information yet. Take the talent discovery assessment and add your interests and skills, then I can suggest fields more accurately.');
      }
      final b = StringBuffer(tr(
          'بناءً على تقييمك واهتماماتك وأعمالك، هذه المجالات الأقرب لك:\n',
          'Based on your assessment, interests and work, these fields suit you best:\n'));
      for (final c in top) {
        b.writeln('• ${categoryById(c.categoryId).name} — ${c.score.round()}%'
            '${c.reasons.isEmpty ? '' : ' (${c.reasons.first})'}');
      }
      b.write(tr(
          '\nتذكّر: هذه اقتراحات قابلة للمراجعة، وليست حكمًا نهائيًا على موهبتك.',
          '\nRemember: these are suggestions you can revisit, not a final verdict on your talent.'));
      return b.toString();
    }

    if (has([
      'step',
      'start',
      'learn',
      'develop',
      'path',
      'train',
      'خطوة',
      'ابدأ',
      'ابدا',
      'اتعلم',
      'أتعلم',
      'تطوير',
      'مسار',
      'تدريب'
    ])) {
      final s = nextSteps(u, max: 3);
      if (s.isEmpty)
        return tr('أجرِ التقييم أولًا لأحدد لك مسار تطوير مناسب.',
            'Take the assessment first so I can plan a suitable development path.');
      final b = StringBuffer(
          tr('خطواتك المقترحة الآن:\n', 'Your suggested next steps:\n'));
      for (final x in s) {
        b.writeln('• ${x.step.title} (${x.step.type.label}) — ${x.why}');
      }
      return b.toString();
    }

    if (has([
      'opportunit',
      'competition',
      'workshop',
      'apply',
      'program',
      'camp',
      'فرص',
      'مسابق',
      'ورش',
      'تقديم',
      'برنامج',
      'معسكر'
    ])) {
      final ms = matchOpportunities(u, opps).take(3).toList();
      if (ms.isEmpty)
        return tr(
            'لا توجد فرص مناسبة حاليًا. جرّب إضافة اهتمامات أكثر أو عُد لاحقًا.',
            'No suitable opportunities right now. Add more interests or check back later.');
      final b = StringBuffer(
          tr('أفضل الفرص لك حاليًا:\n', 'Best opportunities for you now:\n'));
      for (final x in ms) {
        b.writeln(tr(
            '• ${td(x.opp.title)} — ${td(x.opp.orgName)} (توافق ${x.score.round()}%)',
            '• ${td(x.opp.title)} — ${td(x.opp.orgName)} (match ${x.score.round()}%)'));
      }
      return b.toString();
    }

    if (has(['challenge', 'تحدي', 'تحدى'])) {
      final d = dailyChallenge(u);
      return d == null
          ? tr(
              'أنهيت كل التحديات المتاحة في مجالاتك الحالية، ممتاز! جرّب مجالًا جديدًا.',
              'You finished all available challenges in your fields, great! Try a new field.')
          : tr('تحدي اليوم: ${d.step.title}\n${d.step.description}',
              'Today\'s challenge: ${d.step.title}\n${d.step.description}');
    }

    if (has([
      'progress',
      'level',
      'achievement',
      'تقدم',
      'تقدّم',
      'مستوى',
      'انجاز',
      'إنجاز'
    ])) {
      return tr(
          'مستوى تطورك العام ${overallProgress(u).round()}% — '
              'أنهيت ${u.completedSteps.length} خطوة من ${kSteps.length}، '
              'ولديك ${u.projects.length} مشروع و${u.achievements.length} إنجاز.',
          'Your overall progress is ${overallProgress(u).round()}% — you completed ${u.completedSteps.length} of ${kSteps.length} steps, and you have ${u.projects.length} project(s) and ${u.achievements.length} achievement(s).');
    }

    if (has(['privacy', 'safe', 'data', 'خصوص', 'أمان', 'امان', 'بياناتي'])) {
      return tr(
          'بياناتك محفوظة على جهازك، ولا تُعرض للمؤسسات إلا إذا فعّلت خيار المشاركة '
              'من الإعدادات. للقاصرين لا تتم المشاركة بدون موافقة ولي الأمر.',
          'Your data is stored on your device and is not shown to organizations unless you turn on sharing in settings. Minors are never shared without guardian consent.');
    }

    return tr(
        'يمكنني مساعدتك في: اكتشاف مجالات موهبتك، اقتراح خطوات التطوير، '
            'ترشيح الفرص، تحدي اليوم، أو متابعة تقدمك. جرّب أن تسألني عن أحدها.',
        'I can help you with: discovering your talent fields, development steps, opportunities, today\'s challenge, or tracking your progress. Try asking about one of them.');
  }
}
