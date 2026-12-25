import '../l10n/tr.dart';

enum UserRole { talent, trainer, organization, admin }

extension UserRoleX on UserRole {
  String get label {
    switch (this) {
      case UserRole.talent:
        return td('موهبة');
      case UserRole.trainer:
        return td('مدرب');
      case UserRole.organization:
        return td('مؤسسة');
      case UserRole.admin:
        return td('مدير النظام');
    }
  }

  bool get isOrgLike =>
      this == UserRole.trainer || this == UserRole.organization;
}

UserRole roleFromName(String s) => UserRole.values
    .firstWhere((e) => e.name == s, orElse: () => UserRole.talent);

String today() => DateTime.now().toIso8601String().substring(0, 10);

class Skill {
  final String name;
  final String categoryId;
  final int level; // 1..5
  const Skill(
      {required this.name, required this.categoryId, required this.level});

  Map<String, dynamic> toJson() =>
      {'name': name, 'categoryId': categoryId, 'level': level};

  factory Skill.fromJson(Map<String, dynamic> j) => Skill(
        name: j['name'] as String,
        categoryId: j['categoryId'] as String,
        level: (j['level'] as num).toInt(),
      );
}

class Project {
  final String id;
  final String title;
  final String description;
  final String categoryId;
  const Project({
    required this.id,
    required this.title,
    required this.description,
    required this.categoryId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'categoryId': categoryId,
      };

  factory Project.fromJson(Map<String, dynamic> j) => Project(
        id: j['id'] as String,
        title: j['title'] as String,
        description: (j['description'] ?? '') as String,
        categoryId: j['categoryId'] as String,
      );
}

class Achievement {
  final String id;
  final String title;
  final String issuer;
  final String date;
  final String categoryId;
  const Achievement({
    required this.id,
    required this.title,
    required this.issuer,
    required this.date,
    required this.categoryId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'issuer': issuer,
        'date': date,
        'categoryId': categoryId,
      };

  factory Achievement.fromJson(Map<String, dynamic> j) => Achievement(
        id: j['id'] as String,
        title: j['title'] as String,
        issuer: (j['issuer'] ?? '') as String,
        date: (j['date'] ?? '') as String,
        categoryId: j['categoryId'] as String,
      );
}

class UserAccount {
  final String id;
  String name;
  String email;
  String passwordHash;
  String salt;
  UserRole role;
  int? age;
  String orgName;
  bool verified; // trainers & organizations must be verified by an admin
  bool suspended;
  bool guardianConsent;
  String guardianName;
  String guardianEmail;
  String bio;
  String city;
  bool shareWithOrgs;
  bool onboarded; // talents take the discovery quiz once, right after sign-up
  List<String> interests;
  List<Skill> skills;
  List<Project> projects;
  List<Achievement> achievements;
  List<String> completedSteps;
  List<Map<String, double>> assessmentHistory;

  UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.salt,
    required this.role,
    this.age,
    this.orgName = '',
    this.verified = false,
    this.suspended = false,
    this.guardianConsent = false,
    this.guardianName = '',
    this.guardianEmail = '',
    this.bio = '',
    this.city = '',
    this.shareWithOrgs = false,
    this.onboarded = true,
    List<String>? interests,
    List<Skill>? skills,
    List<Project>? projects,
    List<Achievement>? achievements,
    List<String>? completedSteps,
    List<Map<String, double>>? assessmentHistory,
  })  : interests = interests ?? [],
        skills = skills ?? [],
        projects = projects ?? [],
        achievements = achievements ?? [],
        completedSteps = completedSteps ?? [],
        assessmentHistory = assessmentHistory ?? [];

  bool get isMinor => age != null && age! < 18;

  /// Minors are shown by first name only outside their own profile.
  String get publicName => isMinor ? name.split(' ').first : name;

  String get displayName =>
      role.isOrgLike && orgName.isNotEmpty ? orgName : name;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'passwordHash': passwordHash,
        'salt': salt,
        'role': role.name,
        'age': age,
        'orgName': orgName,
        'verified': verified,
        'suspended': suspended,
        'guardianConsent': guardianConsent,
        'guardianName': guardianName,
        'guardianEmail': guardianEmail,
        'bio': bio,
        'city': city,
        'shareWithOrgs': shareWithOrgs,
        'onboarded': onboarded,
        'interests': interests,
        'skills': skills.map((e) => e.toJson()).toList(),
        'projects': projects.map((e) => e.toJson()).toList(),
        'achievements': achievements.map((e) => e.toJson()).toList(),
        'completedSteps': completedSteps,
        'assessmentHistory': assessmentHistory,
      };

  factory UserAccount.fromJson(Map<String, dynamic> j) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) f) =>
        ((j[key] as List?) ?? [])
            .map((e) => f(Map<String, dynamic>.from(e as Map)))
            .toList();

    return UserAccount(
      id: j['id'] as String,
      name: j['name'] as String,
      email: j['email'] as String,
      passwordHash: j['passwordHash'] as String,
      salt: j['salt'] as String,
      role: roleFromName(j['role'] as String),
      age: (j['age'] as num?)?.toInt(),
      orgName: (j['orgName'] ?? '') as String,
      verified: (j['verified'] ?? false) as bool,
      suspended: (j['suspended'] ?? false) as bool,
      guardianConsent: (j['guardianConsent'] ?? false) as bool,
      guardianName: (j['guardianName'] ?? '') as String,
      guardianEmail: (j['guardianEmail'] ?? '') as String,
      bio: (j['bio'] ?? '') as String,
      city: (j['city'] ?? '') as String,
      shareWithOrgs: (j['shareWithOrgs'] ?? false) as bool,
      onboarded: (j['onboarded'] ?? true) as bool,
      interests:
          ((j['interests'] as List?) ?? []).map((e) => e as String).toList(),
      skills: list('skills', Skill.fromJson),
      projects: list('projects', Project.fromJson),
      achievements: list('achievements', Achievement.fromJson),
      completedSteps: ((j['completedSteps'] as List?) ?? [])
          .map((e) => e as String)
          .toList(),
      assessmentHistory: ((j['assessmentHistory'] as List?) ?? [])
          .map((e) => (e as Map).map<String, double>(
              (k, v) => MapEntry(k as String, (v as num).toDouble())))
          .toList(),
    );
  }
}

class Opportunity {
  final String id;
  String title;
  String
      type; // مسابقة، ورشة عمل، برنامج تدريبي، فعالية، معسكر تعليمي، برنامج اكتشاف مواهب
  String categoryId;
  final String orgId;
  String orgName;
  String description;
  String deadline;
  String city;
  int minAge;
  int maxAge;
  int minLevel; // 1..3
  String status; // pending | approved | removed

  Opportunity({
    required this.id,
    required this.title,
    required this.type,
    required this.categoryId,
    required this.orgId,
    required this.orgName,
    required this.description,
    required this.deadline,
    this.city = 'أونلاين',
    this.minAge = 6,
    this.maxAge = 25,
    this.minLevel = 1,
    this.status = 'pending',
  });

  bool get approved => status == 'approved';

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'type': type,
        'categoryId': categoryId,
        'orgId': orgId,
        'orgName': orgName,
        'description': description,
        'deadline': deadline,
        'city': city,
        'minAge': minAge,
        'maxAge': maxAge,
        'minLevel': minLevel,
        'status': status,
      };

  factory Opportunity.fromJson(Map<String, dynamic> j) => Opportunity(
        id: j['id'] as String,
        title: j['title'] as String,
        type: j['type'] as String,
        categoryId: j['categoryId'] as String,
        orgId: j['orgId'] as String,
        orgName: j['orgName'] as String,
        description: (j['description'] ?? '') as String,
        deadline: (j['deadline'] ?? '') as String,
        city: (j['city'] ?? 'أونلاين') as String,
        minAge: (j['minAge'] as num?)?.toInt() ?? 6,
        maxAge: (j['maxAge'] as num?)?.toInt() ?? 25,
        minLevel: (j['minLevel'] as num?)?.toInt() ?? 1,
        status: (j['status'] ?? 'pending') as String,
      );
}

class Application {
  final String id;
  final String oppId;
  final String userId;
  final String userName;
  final String note;
  String status; // pending | accepted | rejected
  final String date;

  Application({
    required this.id,
    required this.oppId,
    required this.userId,
    required this.userName,
    required this.note,
    this.status = 'pending',
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'oppId': oppId,
        'userId': userId,
        'userName': userName,
        'note': note,
        'status': status,
        'date': date,
      };

  factory Application.fromJson(Map<String, dynamic> j) => Application(
        id: j['id'] as String,
        oppId: j['oppId'] as String,
        userId: j['userId'] as String,
        userName: j['userName'] as String,
        note: (j['note'] ?? '') as String,
        status: (j['status'] ?? 'pending') as String,
        date: (j['date'] ?? '') as String,
      );
}

class Post {
  final String id;
  final String authorId;
  final String authorName;
  final String text;
  final String categoryId;
  final String date;
  bool hidden;
  List<String> likes;

  Post({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.text,
    required this.categoryId,
    required this.date,
    this.hidden = false,
    List<String>? likes,
  }) : likes = likes ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'authorId': authorId,
        'authorName': authorName,
        'text': text,
        'categoryId': categoryId,
        'date': date,
        'hidden': hidden,
        'likes': likes,
      };

  factory Post.fromJson(Map<String, dynamic> j) => Post(
        id: j['id'] as String,
        authorId: j['authorId'] as String,
        authorName: j['authorName'] as String,
        text: j['text'] as String,
        categoryId: j['categoryId'] as String,
        date: (j['date'] ?? '') as String,
        hidden: (j['hidden'] ?? false) as bool,
        likes: ((j['likes'] as List?) ?? []).map((e) => e as String).toList(),
      );
}

class Report {
  final String id;
  final String targetType; // post | opportunity
  final String targetId;
  final String preview;
  final String reporterId;
  final String reason;
  String status; // open | resolved
  final String date;

  Report({
    required this.id,
    required this.targetType,
    required this.targetId,
    required this.preview,
    required this.reporterId,
    required this.reason,
    this.status = 'open',
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'targetType': targetType,
        'targetId': targetId,
        'preview': preview,
        'reporterId': reporterId,
        'reason': reason,
        'status': status,
        'date': date,
      };

  factory Report.fromJson(Map<String, dynamic> j) => Report(
        id: j['id'] as String,
        targetType: j['targetType'] as String,
        targetId: j['targetId'] as String,
        preview: (j['preview'] ?? '') as String,
        reporterId: j['reporterId'] as String,
        reason: (j['reason'] ?? '') as String,
        status: (j['status'] ?? 'open') as String,
        date: (j['date'] ?? '') as String,
      );
}

/// The whole local database (persisted as one JSON document).
class Db {
  List<UserAccount> users;
  List<Opportunity> opportunities;
  List<Application> applications;
  List<Post> posts;
  List<Report> reports;

  Db({
    List<UserAccount>? users,
    List<Opportunity>? opportunities,
    List<Application>? applications,
    List<Post>? posts,
    List<Report>? reports,
  })  : users = users ?? [],
        opportunities = opportunities ?? [],
        applications = applications ?? [],
        posts = posts ?? [],
        reports = reports ?? [];

  Map<String, dynamic> toJson() => {
        'users': users.map((e) => e.toJson()).toList(),
        'opportunities': opportunities.map((e) => e.toJson()).toList(),
        'applications': applications.map((e) => e.toJson()).toList(),
        'posts': posts.map((e) => e.toJson()).toList(),
        'reports': reports.map((e) => e.toJson()).toList(),
      };

  factory Db.fromJson(Map<String, dynamic> j) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) f) =>
        ((j[key] as List?) ?? [])
            .map((e) => f(Map<String, dynamic>.from(e as Map)))
            .toList();
    return Db(
      users: list('users', UserAccount.fromJson),
      opportunities: list('opportunities', Opportunity.fromJson),
      applications: list('applications', Application.fromJson),
      posts: list('posts', Post.fromJson),
      reports: list('reports', Report.fromJson),
    );
  }
}
