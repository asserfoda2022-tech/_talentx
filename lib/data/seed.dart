import '../models/models.dart';
import '../services/security.dart';

const String kAdminEmail = 'admin@talentx.app';
const String kAdminPassword = 'Admin@123';
const String kOrgEmail = 'org@talentx.app';
const String kOrgPassword = 'Org@12345';
const String kDemoEmail = 'demo@talentx.app';
const String kDemoPassword = 'Demo@1234';

UserAccount _user({
  required String name,
  required String email,
  required String password,
  required UserRole role,
  int? age,
  String orgName = '',
  bool verified = true,
  bool guardianConsent = false,
  String guardianName = '',
  String guardianEmail = '',
  String city = '',
  bool share = false,
  List<String> interests = const [],
  List<Skill> skills = const [],
  List<Project> projects = const [],
  List<Achievement> achievements = const [],
  String bio = '',
}) {
  final salt = Security.newSalt();
  return UserAccount(
    id: Security.newId(),
    name: name,
    email: email,
    salt: salt,
    passwordHash: Security.hash(password, salt),
    role: role,
    age: age,
    orgName: orgName,
    verified: verified,
    guardianConsent: guardianConsent,
    guardianName: guardianName,
    guardianEmail: guardianEmail,
    city: city,
    shareWithOrgs: share,
    interests: List.of(interests),
    skills: List.of(skills),
    projects: List.of(projects),
    achievements: List.of(achievements),
    bio: bio,
  );
}

String _in(int days) =>
    DateTime.now().add(Duration(days: days)).toIso8601String().substring(0, 10);

Db buildSeed() {
  final admin = _user(
    name: 'مدير النظام',
    email: kAdminEmail,
    password: kAdminPassword,
    role: UserRole.admin,
  );

  final org = _user(
    name: 'أحمد سعيد',
    email: kOrgEmail,
    password: kOrgPassword,
    role: UserRole.organization,
    orgName: 'أكاديمية المستقبل',
    city: 'القاهرة',
    bio: 'أكاديمية تدريبية تهتم باكتشاف وتنمية المواهب.',
  );

  final demo = _user(
    name: 'سارة محمد',
    email: kDemoEmail,
    password: kDemoPassword,
    role: UserRole.talent,
    age: 15,
    city: 'القاهرة',
    guardianConsent: true,
    guardianName: 'محمد علي',
    guardianEmail: 'parent@talentx.app',
    share: true,
    interests: ['tech', 'ai'],
    skills: const [
      Skill(name: 'Python', categoryId: 'tech', level: 3),
      Skill(name: 'رسم رقمي', categoryId: 'arts', level: 2),
    ],
    projects: const [
      Project(
        id: 'p1',
        title: 'موقع المدرسة',
        description: 'موقع بسيط يعرض أخبار المدرسة.',
        categoryId: 'tech',
      ),
    ],
    achievements: const [
      Achievement(
        id: 'a1',
        title: 'المركز الثاني في مسابقة البرمجة المدرسية',
        issuer: 'مدرسة النيل',
        date: '2026-03-10',
        categoryId: 'tech',
      ),
    ],
    bio: 'أحب البرمجة والذكاء الاصطناعي.',
  );

  Opportunity opp(String id, String title, String type, String cat, String desc,
          int days,
          {int minAge = 8,
          int maxAge = 22,
          int minLevel = 1,
          String city = 'أونلاين'}) =>
      Opportunity(
        id: id,
        title: title,
        type: type,
        categoryId: cat,
        orgId: org.id,
        orgName: org.orgName,
        description: desc,
        deadline: _in(days),
        city: city,
        minAge: minAge,
        maxAge: maxAge,
        minLevel: minLevel,
        status: 'approved',
      );

  final opps = [
    opp('o1', 'مسابقة المبرمج الصغير', 'مسابقة', 'tech',
        'مسابقة برمجة للمبتدئين والمتوسطين بجوائز قيّمة.', 21),
    opp('o2', 'ورشة الذكاء الاصطناعي للناشئة', 'ورشة عمل', 'ai',
        'ورشة عملية لتدريب أول نموذج تعلّم آلي.', 10,
        minAge: 12),
    opp('o3', 'معسكر الابتكار العلمي', 'معسكر تعليمي', 'science',
        'معسكر لمدة أسبوع لتنفيذ مشروعات علمية.', 30,
        city: 'القاهرة'),
    opp('o4', 'برنامج اكتشاف المواهب الفنية', 'برنامج اكتشاف مواهب', 'arts',
        'معرض وورش للفنون والتصميم.', 25),
    opp('o5', 'فعالية الإلقاء والمناظرة', 'فعالية', 'speaking',
        'مناظرات ومسابقات خطابة للشباب.', 15,
        minAge: 10),
    opp('o6', 'برنامج ريادة الأعمال للشباب', 'برنامج تدريبي', 'leadership',
        'تدريب على بناء فكرة مشروع وعرضها على لجنة.', 40,
        minAge: 14, minLevel: 2),
  ];

  final posts = [
    Post(
      id: 'po1',
      authorId: demo.id,
      authorName: demo.publicName,
      text: 'أنهيت أول مشروع لي في البرمجة: موقع للمدرسة! 🎉',
      categoryId: 'tech',
      date: today(),
    ),
  ];

  return Db(
    users: [admin, org, demo],
    opportunities: opps,
    posts: posts,
  );
}
