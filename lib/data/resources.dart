import 'package:flutter/material.dart';
import '../l10n/tr.dart';

/// YouTube learning resources (channels, playlists, searches) per category.
///
/// To add or edit a resource, just change this list - nothing else needs to
/// be touched. [categoryId] must match an id in `kCategories`.
/// [level]: 1 = beginner, 2 = intermediate, 3 = advanced.
/// [ar]: true when the resource is available in Arabic.
enum ResourceKind { course, video, practice, reading, tool }

extension ResourceKindX on ResourceKind {
  String get label {
    switch (this) {
      case ResourceKind.course:
        return td('كورس');
      case ResourceKind.video:
        return td('فيديو');
      case ResourceKind.practice:
        return td('تدريب');
      case ResourceKind.reading:
        return td('قراءة');
      case ResourceKind.tool:
        return td('أداة');
    }
  }

  IconData get icon {
    switch (this) {
      case ResourceKind.course:
        return Icons.school;
      case ResourceKind.video:
        return Icons.play_circle;
      case ResourceKind.practice:
        return Icons.fitness_center;
      case ResourceKind.reading:
        return Icons.menu_book;
      case ResourceKind.tool:
        return Icons.handyman;
    }
  }
}

class Resource {
  final String categoryId;
  final String _title;
  final String _provider;
  String get title => td(_title);
  String get provider => td(_provider);
  final String url;
  final ResourceKind kind;
  final int level;
  final bool ar;
  const Resource(this.categoryId, this._title, this._provider, this.url,
      this.kind, this.level,
      {this.ar = false});
}

const _course = ResourceKind.course;
const _video = ResourceKind.video;

const List<Resource> kResources = [
  // tech
  Resource(
      'tech',
      'كورس HTML',
      'Elzero Web School',
      'https://www.youtube.com/playlist?list=PLFp_RqJLdtYr0B8rtlvnXgLZvM4TZfpey',
      _course,
      1,
      ar: true),
  Resource(
      'tech',
      'أساسيات البرمجة للمبتدئين',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D8%A3%D8%B3%D8%A7%D8%B3%D9%8A%D8%A7%D8%AA+%D8%A7%D9%84%D8%A8%D8%B1%D9%85%D8%AC%D8%A9+%D9%84%D9%84%D9%85%D8%A8%D8%AA%D8%AF%D8%A6%D9%8A%D9%86',
      _video,
      1,
      ar: true),
  Resource(
      'tech',
      'بايثون من الصفر',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D9%83%D9%88%D8%B1%D8%B3+%D8%A8%D8%A7%D9%8A%D8%AB%D9%88%D9%86+%D9%84%D9%84%D9%85%D8%A8%D8%AA%D8%AF%D8%A6%D9%8A%D9%86+%D8%A8%D8%A7%D9%84%D8%B9%D8%B1%D8%A8%D9%8A',
      _video,
      2,
      ar: true),
  Resource(
      'tech',
      'تطبيقات Flutter',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D9%83%D9%88%D8%B1%D8%B3+%D9%81%D9%84%D8%A7%D8%AA%D8%B1+%D8%A8%D8%A7%D9%84%D8%B9%D8%B1%D8%A8%D9%8A',
      _video,
      3,
      ar: true),
  // ai
  Resource('ai', 'مدرسة الذكاء الاصطناعي', 'قناة يوتيوب',
      'https://www.youtube.com/@ArabianAiSchool', _course, 1,
      ar: true),
  Resource('ai', 'ذكاء مع ياقوت', 'قناة يوتيوب',
      'https://www.youtube.com/@moh1000', _video, 1,
      ar: true),
  Resource(
      'ai',
      'تعلّم الآلة بالعربي',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D9%83%D9%88%D8%B1%D8%B3+%D8%AA%D8%B9%D9%84%D9%85+%D8%A7%D9%84%D8%A2%D9%84%D8%A9+%D8%A8%D8%A7%D9%84%D8%B9%D8%B1%D8%A8%D9%8A',
      _video,
      2,
      ar: true),
  Resource(
      'ai',
      'التعلّم العميق',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D9%83%D9%88%D8%B1%D8%B3+%D8%A7%D9%84%D8%AA%D8%B9%D9%84%D9%85+%D8%A7%D9%84%D8%B9%D9%85%D9%8A%D9%82+%D8%A8%D8%A7%D9%84%D8%B9%D8%B1%D8%A8%D9%8A',
      _video,
      3,
      ar: true),
  // science
  Resource('science', 'الدحيح بلس', 'قناة يوتيوب',
      'https://www.youtube.com/@aldahiih', _video, 1,
      ar: true),
  Resource(
      'science',
      'تجارب علمية آمنة',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D8%AA%D8%AC%D8%A7%D8%B1%D8%A8+%D8%B9%D9%84%D9%85%D9%8A%D8%A9+%D8%B3%D9%87%D9%84%D8%A9+%D9%88%D8%A2%D9%85%D9%86%D8%A9+%D9%84%D9%84%D8%A3%D8%B7%D9%81%D8%A7%D9%84',
      _video,
      1,
      ar: true),
  Resource(
      'science',
      'المنهج العلمي',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D8%B4%D8%B1%D8%AD+%D8%A7%D9%84%D9%85%D9%86%D9%87%D8%AC+%D8%A7%D9%84%D8%B9%D9%84%D9%85%D9%8A',
      _video,
      2,
      ar: true),
  Resource(
      'science',
      'مشروعات ابتكار',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D8%A3%D9%81%D9%83%D8%A7%D8%B1+%D9%85%D8%B4%D8%B1%D9%88%D8%B9%D8%A7%D8%AA+%D8%B9%D9%84%D9%85%D9%8A%D8%A9+%D9%84%D9%84%D8%B7%D9%84%D8%A7%D8%A8',
      _video,
      2,
      ar: true),
  // math
  Resource('math', 'أكاديمية خان بالعربي', 'Khan Academy',
      'https://www.youtube.com/user/KhanAcademyArabi', _course, 1,
      ar: true),
  Resource('math', 'دروس الرياضيات', 'قناة يوتيوب',
      'https://www.youtube.com/@DroosMath4u', _course, 1,
      ar: true),
  Resource(
      'math',
      'ألغاز التفكير المنطقي',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D8%A3%D9%84%D8%BA%D8%A7%D8%B2+%D8%B1%D9%8A%D8%A7%D8%B6%D9%8A%D8%A7%D8%AA+%D9%88%D8%AA%D9%81%D9%83%D9%8A%D8%B1+%D9%85%D9%86%D8%B7%D9%82%D9%8A',
      _video,
      2,
      ar: true),
  Resource(
      'math',
      'أولمبياد الرياضيات',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D8%AD%D9%84+%D9%85%D8%B3%D8%A7%D8%A6%D9%84+%D8%A3%D9%88%D9%84%D9%85%D8%A8%D9%8A%D8%A7%D8%AF+%D8%A7%D9%84%D8%B1%D9%8A%D8%A7%D8%B6%D9%8A%D8%A7%D8%AA+%D8%A8%D8%A7%D9%84%D8%B9%D8%B1%D8%A8%D9%8A',
      _video,
      3,
      ar: true),
  // arts
  Resource('arts', 'تعليم الرسم', 'Mustafa Saadi',
      'https://www.youtube.com/c/mustafasaadi', _video, 1,
      ar: true),
  Resource('arts', 'رسم ولوحات', 'Ahmad arts',
      'https://www.youtube.com/c/Ahmadarts', _video, 1,
      ar: true),
  Resource(
      'arts',
      'أساسيات التصميم',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D8%A3%D8%B3%D8%A7%D8%B3%D9%8A%D8%A7%D8%AA+%D8%A7%D9%84%D8%AA%D8%B5%D9%85%D9%8A%D9%85+%D8%A7%D9%84%D8%AC%D8%B1%D8%A7%D9%81%D9%8A%D9%83+%D9%84%D9%84%D9%85%D8%A8%D8%AA%D8%AF%D8%A6%D9%8A%D9%86',
      _video,
      2,
      ar: true),
  Resource(
      'arts',
      'الرسم الرقمي',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D8%AA%D8%B9%D9%84%D9%8A%D9%85+%D8%A7%D9%84%D8%B1%D8%B3%D9%85+%D8%A7%D9%84%D8%B1%D9%82%D9%85%D9%8A+%D9%84%D9%84%D9%85%D8%A8%D8%AA%D8%AF%D8%A6%D9%8A%D9%86',
      _video,
      2,
      ar: true),
  // writing
  Resource(
      'writing',
      'أساسيات كتابة القصة',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D9%83%D9%8A%D9%81+%D8%A3%D9%83%D8%AA%D8%A8+%D9%82%D8%B5%D8%A9+%D9%82%D8%B5%D9%8A%D8%B1%D8%A9+%D9%84%D9%84%D9%85%D8%A8%D8%AA%D8%AF%D8%A6%D9%8A%D9%86',
      _video,
      1,
      ar: true),
  Resource(
      'writing',
      'الكتابة الإبداعية',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D8%AF%D9%88%D8%B1%D8%A9+%D8%A7%D9%84%D9%83%D8%AA%D8%A7%D8%A8%D8%A9+%D8%A7%D9%84%D8%A5%D8%A8%D8%AF%D8%A7%D8%B9%D9%8A%D8%A9+%D8%A8%D8%A7%D9%84%D8%B9%D8%B1%D8%A8%D9%8A',
      _video,
      1,
      ar: true),
  Resource('writing', 'كتابة السيناريو', 'المدرسة العربية للسيناريو',
      'https://www.youtube.com/@AkramNotes', _course, 2,
      ar: true),
  Resource(
      'writing',
      'كتابة الرواية',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D9%83%D9%8A%D9%81+%D8%A3%D9%83%D8%AA%D8%A8+%D8%B1%D9%88%D8%A7%D9%8A%D8%A9',
      _video,
      3,
      ar: true),
  // music
  Resource(
      'music',
      'تعلّم العود من الصفر',
      'قائمة تشغيل',
      'https://www.youtube.com/playlist?list=PLdMa3_We7wyn9cRyksLDlNWIDF1uOiPF9',
      _course,
      1,
      ar: true),
  Resource(
      'music',
      'تعليم النوتة الموسيقية',
      'قائمة تشغيل',
      'https://www.youtube.com/playlist?list=PLdMa3_We7wylWFTCzUOm5g1KXpgWm7T_H',
      _course,
      1,
      ar: true),
  Resource('music', 'النوتة الموسيقية العربية', 'قناة يوتيوب',
      'https://www.youtube.com/@musicechafi', _video, 2,
      ar: true),
  Resource(
      'music',
      'المقامات الموسيقية',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D8%B4%D8%B1%D8%AD+%D8%A7%D9%84%D9%85%D9%82%D8%A7%D9%85%D8%A7%D8%AA+%D8%A7%D9%84%D8%B9%D8%B1%D8%A8%D9%8A%D8%A9',
      _video,
      3,
      ar: true),
  // sport
  Resource('sport', 'أول جيم', 'قناة يوتيوب',
      'https://www.youtube.com/@AwalGymArabic', _video, 1,
      ar: true),
  Resource('sport', 'NAJ Fitness', 'قناة يوتيوب',
      'https://www.youtube.com/@NajFitness', _video, 1,
      ar: true),
  Resource(
      'sport',
      'الإحماء الصحيح',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D8%AA%D9%85%D8%A7%D8%B1%D9%8A%D9%86+%D8%A7%D9%84%D8%A5%D8%AD%D9%85%D8%A7%D8%A1+%D8%A7%D9%84%D8%B5%D8%AD%D9%8A%D8%AD%D8%A9',
      _video,
      1,
      ar: true),
  Resource(
      'sport',
      'تطوير اللياقة والتحمّل',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D8%AA%D9%85%D8%A7%D8%B1%D9%8A%D9%86+%D8%B2%D9%8A%D8%A7%D8%AF%D8%A9+%D8%A7%D9%84%D8%AA%D8%AD%D9%85%D9%84+%D9%88%D8%A7%D9%84%D9%84%D9%8A%D8%A7%D9%82%D8%A9',
      _video,
      2,
      ar: true),
  // leadership
  Resource('leadership', 'ريادة الأعمال', 'قناة يوتيوب',
      'https://www.youtube.com/@riadah', _video, 1,
      ar: true),
  Resource(
      'leadership',
      'مهارات القيادة',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D9%85%D9%87%D8%A7%D8%B1%D8%A7%D8%AA+%D8%A7%D9%84%D9%82%D9%8A%D8%A7%D8%AF%D8%A9+%D9%84%D9%84%D8%B4%D8%A8%D8%A7%D8%A8',
      _video,
      1,
      ar: true),
  Resource(
      'leadership',
      'نموذج العمل التجاري',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D8%B4%D8%B1%D8%AD+%D9%86%D9%85%D9%88%D8%B0%D8%AC+%D8%A7%D9%84%D8%B9%D9%85%D9%84+%D8%A7%D9%84%D8%AA%D8%AC%D8%A7%D8%B1%D9%8A+%D8%A8%D8%A7%D9%84%D8%B9%D8%B1%D8%A8%D9%8A',
      _video,
      2,
      ar: true),
  Resource(
      'leadership',
      'دراسة الجدوى',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D9%83%D9%8A%D9%81+%D8%A3%D8%B9%D9%85%D9%84+%D8%AF%D8%B1%D8%A7%D8%B3%D8%A9+%D8%AC%D8%AF%D9%88%D9%89+%D9%84%D9%85%D8%B4%D8%B1%D9%88%D8%B9+%D8%B5%D8%BA%D9%8A%D8%B1',
      _video,
      3,
      ar: true),
  // speaking
  Resource(
      'speaking',
      'كورس فن الخطابة والإلقاء',
      'قائمة تشغيل',
      'https://www.youtube.com/playlist?list=PL0VjGd7nigDsCC1OrJgvFLRVTmKWOcusP',
      _course,
      1,
      ar: true),
  Resource(
      'speaking',
      'دورة فن الإلقاء',
      'قائمة تشغيل',
      'https://www.youtube.com/playlist?list=PLamWMR2HJmw_Pl9sd-zf_IsPJtENa0idq',
      _course,
      1,
      ar: true),
  Resource(
      'speaking',
      'لغة الجسد',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D9%84%D8%BA%D8%A9+%D8%A7%D9%84%D8%AC%D8%B3%D8%AF+%D8%A3%D8%AB%D9%86%D8%A7%D8%A1+%D8%A7%D9%84%D8%A5%D9%84%D9%82%D8%A7%D8%A1',
      _video,
      2,
      ar: true),
  Resource(
      'speaking',
      'المناظرة',
      'بحث يوتيوب',
      'https://www.youtube.com/results?search_query=%D9%85%D9%87%D8%A7%D8%B1%D8%A7%D8%AA+%D8%A7%D9%84%D9%85%D9%86%D8%A7%D8%B8%D8%B1%D8%A9+%D8%A8%D8%A7%D9%84%D8%B9%D8%B1%D8%A8%D9%8A',
      _video,
      3,
      ar: true),
];

List<Resource> resourcesFor(String categoryId) =>
    kResources.where((r) => r.categoryId == categoryId).toList();
