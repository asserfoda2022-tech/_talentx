import 'package:flutter/material.dart';
import '../l10n/tr.dart';

class TalentCategory {
  final String id;
  final String _name;
  String get name => td(_name);
  final IconData icon;
  const TalentCategory(this.id, this._name, this.icon);
}

const List<TalentCategory> kCategories = [
  TalentCategory('tech', 'البرمجة والتكنولوجيا', Icons.code),
  TalentCategory('ai', 'الذكاء الاصطناعي', Icons.psychology),
  TalentCategory('science', 'العلوم والابتكار', Icons.science),
  TalentCategory('math', 'الرياضيات', Icons.calculate),
  TalentCategory('arts', 'الفنون والرسم والتصميم', Icons.palette),
  TalentCategory('writing', 'الكتابة والتأليف', Icons.edit_note),
  TalentCategory('music', 'الموسيقى', Icons.music_note),
  TalentCategory('sport', 'الرياضة', Icons.sports_soccer),
  TalentCategory('leadership', 'القيادة وريادة الأعمال', Icons.groups),
  TalentCategory('speaking', 'الإلقاء والتواصل', Icons.record_voice_over),
];

TalentCategory categoryById(String id) =>
    kCategories.firstWhere((c) => c.id == id, orElse: () => kCategories.first);

const List<String> kOpportunityTypes = [
  'مسابقة',
  'ورشة عمل',
  'برنامج تدريبي',
  'فعالية',
  'معسكر تعليمي',
  'برنامج اكتشاف مواهب',
];

List<String> get kLevelNames => ['', td('مبتدئ'), td('متوسط'), td('متقدم')];

// ---------------------------------------------------------------------------
// Assessment
// ---------------------------------------------------------------------------

class AnswerOption {
  final String _text;
  String get text => td(_text);
  final Map<String, int> weights; // categoryId -> weight
  const AnswerOption(this._text, this.weights);
}

class AssessmentQuestion {
  final String _text;
  String get text => td(_text);
  final List<AnswerOption> options;

  /// 0 = interest question, 1 = easy, 2 = medium, 3 = hard.
  final int level;
  const AssessmentQuestion(this._text, this.options, {this.level = 0});
}

const List<AssessmentQuestion> kQuestions = [
  AssessmentQuestion('في وقت فراغك، ما النشاط الذي تستمتع به أكثر؟', [
    AnswerOption('بناء تطبيق أو لعبة بسيطة', {'tech': 3, 'ai': 1}),
    AnswerOption('الرسم أو التصميم', {'arts': 3}),
    AnswerOption('ممارسة رياضة', {'sport': 3}),
    AnswerOption(
        'كتابة قصة أو الحديث مع الآخرين', {'writing': 3, 'speaking': 1}),
  ]),
  AssessmentQuestion('عندما تواجهك مشكلة جديدة، ماذا تفعل أولًا؟', [
    AnswerOption('أحللها بالأرقام والمنطق', {'math': 3, 'science': 1}),
    AnswerOption('أجرّب أفكارًا وتجارب مختلفة', {'science': 3, 'tech': 1}),
    AnswerOption('أجمع الناس وأوزّع الأدوار', {'leadership': 3, 'speaking': 1}),
    AnswerOption('أبحث عن نمط يمكن أن تتعلمه الآلة', {'ai': 3, 'math': 1}),
  ]),
  AssessmentQuestion('ما الحصة المدرسية المفضلة لديك؟', [
    AnswerOption('الرياضيات', {'math': 3}),
    AnswerOption('العلوم والمعمل', {'science': 3}),
    AnswerOption('الإذاعة المدرسية والمناقشات', {'speaking': 3}),
    AnswerOption('الموسيقى والفنون', {'music': 3, 'arts': 1}),
  ]),
  AssessmentQuestion('في مشروع جماعي، أي دور تفضّل؟', [
    AnswerOption('قيادة الفريق', {'leadership': 3}),
    AnswerOption('كتابة الكود وبناء الحل', {'tech': 3}),
    AnswerOption('تصميم الشكل النهائي', {'arts': 3}),
    AnswerOption('كتابة المحتوى والنصوص', {'writing': 3}),
  ]),
  AssessmentQuestion('ماذا تتمنى أن تتعلم؟', [
    AnswerOption('العزف على آلة موسيقية', {'music': 3}),
    AnswerOption('لعبة رياضية جديدة', {'sport': 3}),
    AnswerOption('كيف تعمل الروبوتات والذكاء الاصطناعي', {'ai': 3, 'tech': 1}),
    AnswerOption('كيف أبدأ مشروعي الخاص', {'leadership': 3}),
  ]),
  AssessmentQuestion('أي شيء يشدّ انتباهك أكثر؟', [
    AnswerOption('الألغاز المنطقية', {'math': 3}),
    AnswerOption('اختراع جهاز جديد', {'science': 3, 'tech': 1}),
    AnswerOption('القصص الخيالية', {'writing': 3, 'arts': 1}),
    AnswerOption('الخطابة أمام جمهور', {'speaking': 3}),
  ]),
  AssessmentQuestion('كيف تحب أن تقضي يومًا مميزًا؟', [
    AnswerOption('في ملعب أو صالة تدريب', {'sport': 3}),
    AnswerOption('في استوديو موسيقى أو غناء', {'music': 3}),
    AnswerOption('في مسابقة برمجة', {'tech': 3, 'ai': 1}),
    AnswerOption('في تنفيذ مشروع ريادي صغير', {'leadership': 3}),
  ]),
  AssessmentQuestion('ماذا يقول عنك الناس؟', [
    AnswerOption('مقنع ومتحدث جيد', {'speaking': 3, 'leadership': 1}),
    AnswerOption('مبدع وفنان', {'arts': 3}),
    AnswerOption('منطقي ودقيق', {'math': 3, 'tech': 1}),
    AnswerOption('فضولي ودائم السؤال: لماذا؟', {'science': 3}),
  ]),
  AssessmentQuestion('أول خطوة تفعلها عند تعلّم شيء جديد؟', [
    AnswerOption('أقرأ وأدوّن ملاحظات', {'writing': 3}),
    AnswerOption('أجرّب بنفسي مباشرة', {'tech': 3, 'science': 1}),
    AnswerOption('أتدرب وأكرر كثيرًا', {'sport': 2, 'music': 2}),
    AnswerOption('أسأل وأناقش مع الآخرين', {'speaking': 3, 'leadership': 1}),
  ]),
  AssessmentQuestion('ماذا تحب مشاهدته؟', [
    AnswerOption('وثائقيات علمية', {'science': 3}),
    AnswerOption('شروحات عن الذكاء الاصطناعي', {'ai': 3}),
    AnswerOption('حفلات موسيقية', {'music': 3}),
    AnswerOption('مباريات ومنافسات رياضية', {'sport': 3}),
  ]),
  AssessmentQuestion('عند استخدامك الكمبيوتر، تفضّل أن:', [
    AnswerOption('تكتب كودًا', {'tech': 3}),
    AnswerOption('تحلّل بيانات وتدرّب نماذج', {'ai': 3, 'math': 1}),
    AnswerOption('ترسم وتصمم', {'arts': 3}),
    AnswerOption('تؤلف قصصًا ومقالات', {'writing': 3}),
  ]),
  AssessmentQuestion('ما الحلم الأقرب إليك؟', [
    AnswerOption('أن أقود مؤسسة أو شركة', {'leadership': 3}),
    AnswerOption('أن أكون عالمًا أو مخترعًا', {'science': 3, 'math': 1}),
    AnswerOption('أن أكون فنانًا أو موسيقيًا', {'arts': 2, 'music': 2}),
    AnswerOption('أن أكون خطيبًا أو إعلاميًا', {'speaking': 3, 'writing': 1}),
  ]),

  // --- Knowledge questions: a correct answer is worth its level (1..3)
  // tech
  AssessmentQuestion(
      'ما الذي يُستخدم لبناء هيكل صفحة الويب؟',
      [
        AnswerOption('HTML', {'tech': 1}),
        AnswerOption('Excel', {}),
        AnswerOption('Photoshop', {}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 1),
  AssessmentQuestion(
      'كم مرة تتنفذ الحلقة for i in range(3)؟',
      [
        AnswerOption('مرتين', {}),
        AnswerOption('3 مرات', {'tech': 2}),
        AnswerOption('4 مرات', {}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 2),
  AssessmentQuestion(
      'أي طريقة بحث تقسم القائمة المرتبة إلى نصفين في كل خطوة؟',
      [
        AnswerOption('البحث الخطي', {}),
        AnswerOption('ترتيب الفقاعات', {}),
        AnswerOption('البحث الثنائي', {'tech': 3}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 3),
  // ai
  AssessmentQuestion(
      'أي من هذه يستخدم الذكاء الاصطناعي؟',
      [
        AnswerOption('المساعد الصوتي في الهاتف', {'ai': 1}),
        AnswerOption('المسطرة', {}),
        AnswerOption('المصباح العادي', {}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 1),
  AssessmentQuestion(
      'ماذا نحتاج لتدريب نموذج يفرّق بين القطط والكلاب؟',
      [
        AnswerOption('شاشة أكبر', {}),
        AnswerOption('صورًا كثيرة للقطط والكلاب', {'ai': 2}),
        AnswerOption('صورة واحدة فقط', {}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 2),
  AssessmentQuestion(
      'نموذج ممتاز على بيانات التدريب وضعيف على البيانات الجديدة، ماذا تسمى هذه المشكلة؟',
      [
        AnswerOption('ضغط البيانات', {}),
        AnswerOption('التعلّم المعزز', {}),
        AnswerOption('فرط التخصيص (Overfitting)', {'ai': 3}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 3),
  // science
  AssessmentQuestion(
      'ما أقرب كوكب إلى الشمس؟',
      [
        AnswerOption('عطارد', {'science': 1}),
        AnswerOption('الزهرة', {}),
        AnswerOption('المريخ', {}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 1),
  AssessmentQuestion(
      'ما الغاز الذي يمتصه النبات في عملية البناء الضوئي؟',
      [
        AnswerOption('الأكسجين', {}),
        AnswerOption('ثاني أكسيد الكربون', {'science': 2}),
        AnswerOption('الهيدروجين', {}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 2),
  AssessmentQuestion(
      'لمعرفة أثر الضوء على نمو النبات، ما الذي يجب تغييره في التجربة؟',
      [
        AnswerOption('الضوء والماء معًا', {}),
        AnswerOption('نوع النبات والتربة', {}),
        AnswerOption('كمية الضوء فقط', {'science': 3}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 3),
  // math
  AssessmentQuestion(
      'ما ناتج 7 × 8؟',
      [
        AnswerOption('56', {'math': 1}),
        AnswerOption('54', {}),
        AnswerOption('64', {}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 1),
  AssessmentQuestion(
      'ما العدد التالي: 2 ، 6 ، 18 ، 54 ؟',
      [
        AnswerOption('108', {}),
        AnswerOption('162', {'math': 2}),
        AnswerOption('72', {}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 2),
  AssessmentQuestion(
      'إذا كان 3س + 5 = 26 فما قيمة س؟',
      [
        AnswerOption('9', {}),
        AnswerOption('10', {}),
        AnswerOption('7', {'math': 3}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 3),
  // arts
  AssessmentQuestion(
      'ما الألوان الأساسية في الرسم؟',
      [
        AnswerOption('الأحمر والأصفر والأزرق', {'arts': 1}),
        AnswerOption('الأخضر والبرتقالي والبنفسجي', {}),
        AnswerOption('الأسود والأبيض والرمادي', {}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 1),
  AssessmentQuestion(
      'ما ناتج خلط الأزرق مع الأصفر؟',
      [
        AnswerOption('البرتقالي', {}),
        AnswerOption('الأخضر', {'arts': 2}),
        AnswerOption('البنفسجي', {}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 2),
  AssessmentQuestion(
      'ماذا تسمى الألوان المتقابلة في دائرة الألوان؟',
      [
        AnswerOption('الألوان المتجاورة', {}),
        AnswerOption('الألوان المحايدة', {}),
        AnswerOption('الألوان المتكاملة', {'arts': 3}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 3),
  // writing
  AssessmentQuestion(
      'ماذا نسمي الشخصية التي تدور حولها أحداث القصة؟',
      [
        AnswerOption('البطل', {'writing': 1}),
        AnswerOption('الناشر', {}),
        AnswerOption('القارئ', {}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 1),
  AssessmentQuestion(
      'ماذا نسمي اللحظة التي يبلغ فيها الصراع أشدّه؟',
      [
        AnswerOption('المقدمة', {}),
        AnswerOption('الذروة', {'writing': 2}),
        AnswerOption('الخاتمة', {}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 2),
  AssessmentQuestion(
      'في جملة: دخلتُ الغرفة فارتجف قلبي، من أي منظور يُحكى الحدث؟',
      [
        AnswerOption('الغائب', {}),
        AnswerOption('المخاطب', {}),
        AnswerOption('المتكلم', {'writing': 3}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 3),
  // music
  AssessmentQuestion(
      'أي من هذه آلة وترية؟',
      [
        AnswerOption('العود', {'music': 1}),
        AnswerOption('الطبلة', {}),
        AnswerOption('الناي', {}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 1),
  AssessmentQuestion(
      'كم عدد النغمات الأساسية: دو، ري، مي ...؟',
      [
        AnswerOption('5', {}),
        AnswerOption('7', {'music': 2}),
        AnswerOption('10', {}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 2),
  AssessmentQuestion(
      'كم نبضة تساوي النغمة المستديرة في ميزان 4/4؟',
      [
        AnswerOption('نبضتان', {}),
        AnswerOption('نبضة واحدة', {}),
        AnswerOption('4 نبضات', {'music': 3}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 3),
  // sport
  AssessmentQuestion(
      'ماذا يجب أن تفعل قبل بدء التمرين؟',
      [
        AnswerOption('الإحماء', {'sport': 1}),
        AnswerOption('تناول وجبة كبيرة', {}),
        AnswerOption('النوم مباشرة', {}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 1),
  AssessmentQuestion(
      'كم عدد لاعبي فريق الكرة الطائرة داخل الملعب؟',
      [
        AnswerOption('5', {}),
        AnswerOption('6', {'sport': 2}),
        AnswerOption('7', {}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 2),
  AssessmentQuestion(
      'أي تمرين يطوّر التحمّل الهوائي أكثر؟',
      [
        AnswerOption('رفع ثقل كبير مرة واحدة', {}),
        AnswerOption('القفز مرة واحدة', {}),
        AnswerOption('الجري لمسافة طويلة', {'sport': 3}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 3),
  // leadership
  AssessmentQuestion(
      'ماذا يفعل القائد الجيد عند اختلاف أعضاء فريقه؟',
      [
        AnswerOption('يستمع للطرفين ويبحث عن حل', {'leadership': 1}),
        AnswerOption('يختار رأي صديقه', {}),
        AnswerOption('يتجاهل الخلاف', {}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 1),
  AssessmentQuestion(
      'ما أول خطوة قبل إطلاق مشروع جديد؟',
      [
        AnswerOption('طباعة الإعلانات', {}),
        AnswerOption('فهم المشكلة واحتياج الناس', {'leadership': 2}),
        AnswerOption('شراء مكتب', {}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 2),
  AssessmentQuestion(
      'تكلفة القطعة 10 جنيهات وبيعها 15، والتكاليف الثابتة 500. كم قطعة تبيع لتغطي تكاليفك؟',
      [
        AnswerOption('50 قطعة', {}),
        AnswerOption('34 قطعة', {}),
        AnswerOption('100 قطعة', {'leadership': 3}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 3),
  // speaking
  AssessmentQuestion(
      'ما الذي يساعد المتحدث على التواصل مع جمهوره؟',
      [
        AnswerOption('النظر إليهم', {'speaking': 1}),
        AnswerOption('القراءة من الورقة طوال الوقت', {}),
        AnswerOption('التحدث وظهره لهم', {}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 1),
  AssessmentQuestion(
      'ما أفضل طريقة لبداية تجذب الانتباه؟',
      [
        AnswerOption('الاعتذار عن التوتر', {}),
        AnswerOption('سؤال أو قصة قصيرة', {'speaking': 2}),
        AnswerOption('سرد كل التفاصيل', {}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 2),
  AssessmentQuestion(
      'ما أقوى رد في المناظرة؟',
      [
        AnswerOption('السخرية من شخصه', {}),
        AnswerOption('رفع الصوت', {}),
        AnswerOption('مناقشة حجة الطرف الآخر بدليل', {'speaking': 3}),
        AnswerOption('لا أعرف', {}),
      ],
      level: 3),
];

// ---------------------------------------------------------------------------
// Development paths
// ---------------------------------------------------------------------------

enum StepType { resource, practice, challenge, project }

extension StepTypeX on StepType {
  String get label {
    switch (this) {
      case StepType.resource:
        return td('مصدر تعليمي');
      case StepType.practice:
        return td('تدريب عملي');
      case StepType.challenge:
        return td('تحدٍّ');
      case StepType.project:
        return td('مشروع تطبيقي');
    }
  }

  IconData get icon {
    switch (this) {
      case StepType.resource:
        return Icons.menu_book;
      case StepType.practice:
        return Icons.fitness_center;
      case StepType.challenge:
        return Icons.flag;
      case StepType.project:
        return Icons.build_circle;
    }
  }
}

class PathStep {
  final String id;
  final String categoryId;
  final StepType type;
  final int level; // 1..3
  final String _title;
  final String _description;
  String get title => td(_title);
  String get description => td(_description);
  const PathStep(this.id, this.categoryId, this.type, this.level, this._title,
      this._description);
}

PathStep _s(String c, int i, StepType t, int lvl, String title, String desc) =>
    PathStep('${c}_$i', c, t, lvl, title, desc);

const R = StepType.resource;
const P = StepType.practice;
const C = StepType.challenge;
const J = StepType.project;

final List<PathStep> kSteps = [
  // tech
  _s('tech', 1, R, 1, 'أساسيات البرمجة',
      'تعلّم المتغيرات والشروط والحلقات باستخدام Python أو Scratch.'),
  _s('tech', 2, P, 1, 'برنامج الآلة الحاسبة',
      'اكتب برنامجًا بسيطًا ينفذ العمليات الحسابية الأربع.'),
  _s('tech', 3, C, 2, 'تحدي 7 أيام برمجة',
      'حلّ مسألة برمجية صغيرة كل يوم لمدة أسبوع.'),
  _s('tech', 4, J, 2, 'موقع تعريفي بنفسك',
      'ابنِ صفحة ويب بـ HTML وCSS وJavaScript تعرض مهاراتك.'),
  _s('tech', 5, J, 3, 'تطبيق كامل بقاعدة بيانات',
      'صمّم تطبيقًا يحفظ بياناته في SQLite وارفعه على GitHub.'),
  // ai
  _s('ai', 1, R, 1, 'ما هو الذكاء الاصطناعي؟',
      'تعرّف على التعلّم الآلي والفرق بين التصنيف والتوقّع.'),
  _s('ai', 2, P, 1, 'درّب نموذج تصنيف بسيط',
      'استخدم أداة بلا كود لتدريب نموذج يميّز بين صورتين.'),
  _s('ai', 3, C, 2, 'تحليل بيانات حقيقية',
      'حلّل ملف CSV واستخرج ثلاث ملاحظات مفيدة.'),
  _s('ai', 4, J, 2, 'نظام توصيات صغير',
      'ابنِ نظامًا يقترح كتبًا أو أفلامًا حسب اهتمامات المستخدم.'),
  _s('ai', 5, J, 3, 'نموذج تعلّم آلي بـ Python',
      'درّب نموذجًا باستخدام scikit-learn وقيّم دقته واشرح النتائج.'),
  // science
  _s('science', 1, R, 1, 'المنهج العلمي',
      'افهم خطوات الملاحظة وطرح الفرضية وإجراء التجربة.'),
  _s('science', 2, P, 1, 'تجربة منزلية آمنة',
      'نفّذ تجربة بسيطة ودوّن ملاحظاتك ونتائجها.'),
  _s('science', 3, C, 2, 'تحدي سؤال الأسبوع',
      'اختر سؤالًا علميًا وابحث عن إجابته من ثلاثة مصادر.'),
  _s('science', 4, J, 2, 'مشروع ابتكار صغير',
      'صمّم نموذجًا يحلّ مشكلة من بيئتك.'),
  _s('science', 5, J, 3, 'بحث علمي مصغّر',
      'اكتب بحثًا قصيرًا بفرضية وتجارب ونتائج وشارك به في معرض علمي.'),
  // math
  _s('math', 1, R, 1, 'التفكير المنطقي', 'مارس ألغاز المنطق والأنماط العددية.'),
  _s('math', 2, P, 1, 'مسائل يومية', 'حلّ خمس مسائل رياضية متنوعة كل يوم.'),
  _s('math', 3, C, 2, 'أولمبياد تمهيدي',
      'جرّب حلّ أسئلة من مسابقات الرياضيات السابقة.'),
  _s('math', 4, J, 2, 'الرياضيات في الحياة',
      'اعرض فكرة رياضية تُطبَّق في الحياة اليومية بشرح مبسّط.'),
  _s('math', 5, J, 3, 'حلّ مبتكر لمسألة صعبة',
      'اكتب إثباتًا أو حلًّا مبتكرًا وقدّمه لزملائك.'),
  // arts
  _s('arts', 1, R, 1, 'أساسيات الرسم', 'تعلّم الخطوط والظل والنِّسَب.'),
  _s('arts', 2, P, 1, 'رسم يومي', 'ارسم عنصرًا واحدًا كل يوم لمدة أسبوع.'),
  _s('arts', 3, C, 2, 'تحدي الألوان', 'أنجز لوحة باستخدام ثلاثة ألوان فقط.'),
  _s('arts', 4, J, 2, 'معرض صغير', 'اجمع خمسة أعمال في معرض رقمي.'),
  _s('arts', 5, J, 3, 'هوية بصرية كاملة',
      'صمّم شعارًا وألوانًا ومطبوعات لمشروع حقيقي أو افتراضي.'),
  // writing
  _s('writing', 1, R, 1, 'عناصر القصة', 'تعرّف على الشخصيات والحبكة والصراع.'),
  _s('writing', 2, P, 1, 'كتابة يومية', 'اكتب 150 كلمة كل يوم عن موضوع مختلف.'),
  _s('writing', 3, C, 2, 'قصة قصيرة في أسبوع',
      'اكتب قصة من 500 كلمة وخذ رأي صديق.'),
  _s('writing', 4, J, 2, 'مدوّنة شخصية', 'انشر خمس مقالات في مدوّنتك.'),
  _s('writing', 5, J, 3, 'مجموعة قصصية',
      'أنهِ مجموعة من ثلاث قصص أو فصول وراجعها بعناية.'),
  // music
  _s('music', 1, R, 1, 'نظرية الموسيقى',
      'تعلّم النغمات والإيقاع والمقامات الأساسية.'),
  _s('music', 2, P, 1, 'تمرين يومي 15 دقيقة',
      'تدرّب على آلتك أو صوتك بانتظام.'),
  _s('music', 3, C, 2, 'مقطوعة في أسبوعين', 'أتقن مقطوعة كاملة وسجّلها.'),
  _s('music', 4, J, 2, 'تسجيل أداء', 'سجّل أداءك وشاركه مع مدرّبك.'),
  _s('music', 5, J, 3, 'حفل مصغّر', 'نظّم أداءً حيًّا أمام جمهور صغير.'),
  // sport
  _s('sport', 1, R, 1, 'اللياقة والتغذية',
      'افهم أساسيات الإحماء والتغذية والراحة.'),
  _s('sport', 2, P, 1, 'برنامج تدريب أسبوعي',
      'التزم بثلاث حصص تدريب أسبوعيًا.'),
  _s('sport', 3, C, 2, 'تحدي تطوير الأداء',
      'اختر مهارة واحدة وحسّن مقياسها خلال شهر.'),
  _s('sport', 4, J, 2, 'سجل إنجازات رياضي', 'وثّق نتائجك وتقدّمك أسبوعيًا.'),
  _s('sport', 5, J, 3, 'المشاركة في بطولة',
      'سجّل في بطولة محلية أو مدرسية وشارك فيها.'),
  // leadership
  _s('leadership', 1, R, 1, 'مهارات القيادة',
      'تعرّف على التواصل وتوزيع المهام وحلّ الخلافات.'),
  _s('leadership', 2, P, 1, 'قيادة نشاط صغير',
      'نظّم نشاطًا مع أصدقائك ووزّع الأدوار.'),
  _s('leadership', 3, C, 2, 'فكرة مشروع',
      'اكتب فكرة مشروع تتضمن الحل والمستفيدين والتكلفة التقديرية.'),
  _s('leadership', 4, J, 2, 'مبادرة مجتمعية',
      'نفّذ مبادرة صغيرة في مدرستك أو حيّك.'),
  _s('leadership', 5, J, 3, 'خطة عمل متكاملة',
      'ابنِ خطة عمل بسيطة وقدّمها أمام لجنة.'),
  // speaking
  _s('speaking', 1, R, 1, 'أساسيات الإلقاء',
      'تعلّم نبرة الصوت ولغة الجسد والتنفّس.'),
  _s('speaking', 2, P, 1, 'تسجيل دقيقة يوميًا',
      'سجّل نفسك تتحدث دقيقة عن موضوع وراجع التسجيل.'),
  _s('speaking', 3, C, 2, 'عرض أمام الأصدقاء',
      'قدّم عرضًا من خمس دقائق وخذ ملاحظاتهم.'),
  _s('speaking', 4, J, 2, 'حلقة إذاعية أو بودكاست',
      'أعدّ حلقة أو فقرة إذاعية كاملة.'),
  _s('speaking', 5, J, 3, 'مناظرة أو مسابقة خطابة',
      'شارك في مناظرة أو مسابقة خطابة.'),
];

List<PathStep> stepsFor(String categoryId) =>
    kSteps.where((s) => s.categoryId == categoryId).toList();
