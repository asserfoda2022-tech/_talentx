import 'package:flutter_test/flutter_test.dart';
import 'package:talentx/data/catalog.dart';
import 'package:talentx/data/resources.dart';
import 'package:talentx/l10n/tr.dart';
import 'package:talentx/models/models.dart';
import 'package:talentx/services/ai_engine.dart';

UserAccount _u({List<String> interests = const [], int? age = 15}) =>
    UserAccount(
      id: 'u1',
      name: 'Test User',
      email: 't@t.com',
      passwordHash: '',
      salt: '',
      role: UserRole.talent,
      age: age,
      interests: List.of(interests),
    );

void main() {
  test('assessment favours the category the answers point to', () {
    // always pick the option whose weights contain "tech" when available
    final answers = <int?>[];
    for (final q in kQuestions) {
      var pick = 0;
      for (var i = 0; i < q.options.length; i++) {
        if ((q.options[i].weights['tech'] ?? 0) > 0) pick = i;
      }
      answers.add(pick);
    }
    final scores = AiEngine.scoreAssessment(answers);
    final best = scores.entries.reduce((a, b) => a.value >= b.value ? a : b);
    expect(best.key, 'tech');
  });

  test('every category has an easy, a medium and a hard question', () {
    for (final c in kCategories) {
      final levels = kQuestions
          .where((q) =>
              q.level > 0 && q.options.any((o) => o.weights.containsKey(c.id)))
          .map((q) => q.level)
          .toList();
      expect(levels, [1, 2, 3], reason: c.id);
    }
  });

  test('English mode translates categories and questions', () {
    gEnglish = true;
    addTearDown(() => gEnglish = false);
    final arabic = RegExp('[\u0600-\u06FF]');
    for (final c in kCategories) {
      expect(arabic.hasMatch(c.name), isFalse, reason: c.id);
    }
    for (final q in kQuestions) {
      expect(arabic.hasMatch(q.text), isFalse, reason: q.text);
      for (final o in q.options) {
        expect(arabic.hasMatch(o.text), isFalse, reason: o.text);
      }
    }
  });

  test('interests and assessment are blended, never a single-test verdict', () {
    final u = _u(interests: ['music']);
    u.assessmentHistory
        .add({for (final c in kCategories) c.id: c.id == 'tech' ? 80.0 : 0.0});
    final ranked = AiEngine.rankCategories(u);
    final ids = ranked.take(2).map((e) => e.categoryId).toSet();
    expect(ids, containsAll(['tech', 'music']));
  });

  test('opportunities outside the age range are filtered out', () {
    final u = _u(age: 9, interests: ['tech']);
    final opp = Opportunity(
      id: 'o',
      title: 't',
      type: 'مسابقة',
      categoryId: 'tech',
      orgId: 'x',
      orgName: 'x',
      description: '',
      deadline: '2999-01-01',
      minAge: 14,
      maxAge: 20,
      status: 'approved',
    );
    expect(AiEngine.matchOpportunities(u, [opp]), isEmpty);
  });

  test('minors are exposed by first name only', () {
    expect(_u(age: 12).publicName, 'Test');
    expect(_u(age: 25).publicName, 'Test User');
  });

  test('Db survives a JSON round-trip', () {
    final db = Db(users: [
      _u(interests: ['ai'])
    ]);
    final copy = Db.fromJson(db.toJson());
    expect(copy.users.first.interests, ['ai']);
  });

  test('every category has at least 4 valid resources', () {
    for (final c in kCategories) {
      final list = resourcesFor(c.id);
      expect(list.length, greaterThanOrEqualTo(4), reason: c.id);
      for (final r in list) {
        expect(r.url.startsWith('https://www.youtube.com/'), isTrue,
            reason: r.url);
        expect(r.level, inInclusiveRange(1, 3));
      }
    }
  });

  test('recommended resources follow the user strongest categories', () {
    final u = _u(interests: ['music']);
    u.assessmentHistory
        .add({for (final c in kCategories) c.id: c.id == 'music' ? 90.0 : 0.0});
    final recs = AiEngine.recommendResources(u);
    expect(recs, isNotEmpty);
    expect(recs.first.resource.categoryId, 'music');
  });

  test('new talent without any signal gets no recommendations', () {
    expect(AiEngine.recommendResources(_u()), isEmpty);
  });
}
