import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'l10n/tr.dart';
import 'models/models.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/auth/login_screen.dart';
import 'screens/org/org_shell.dart';
import 'screens/talent/assessment_screen.dart';
import 'screens/talent/talent_shell.dart';
import 'state/app_state.dart';

const Color kBrand = Color(0xFF23408E);
const Color kNavy = Color(0xFF1E2F5C);
const Color kInk = Color(0xFF15234A);
const Color kAccent = Color(0xFFE0A458);
const Color kBg = Color(0xFFF3F5FB);
const Color kLine = Color(0xFFDDE2EF);

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: kBrand).copyWith(
    primary: kBrand,
    onPrimary: Colors.white,
    primaryContainer: const Color(0xFFE1E6F4),
    onPrimaryContainer: kInk,
    secondaryContainer: const Color(0xFFDCE2F5),
    surface: kBg,
    onSurface: kInk,
    outlineVariant: kLine,
  );
  RoundedRectangleBorder round(double r) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(r));
  OutlineInputBorder field(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: c));
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: kBg,
    appBarTheme: const AppBarTheme(
      backgroundColor: kBg,
      surfaceTintColor: Colors.transparent,
      foregroundColor: kInk,
      elevation: 0,
      centerTitle: true,
      titleTextStyle:
          TextStyle(color: kInk, fontSize: 20, fontWeight: FontWeight.w700),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      shadowColor: kNavy.withOpacity(0.25),
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      shape: round(14),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: field(kLine),
      enabledBorder: field(kLine),
      focusedBorder: field(kBrand),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: round(10),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: kInk,
        side: const BorderSide(color: kNavy),
        shape: round(10),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: kBrand),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: const Color(0xFFE1E6F4),
      side: BorderSide.none,
      shape: round(20),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: kBrand,
      linearTrackColor: kLine,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: kBrand,
      foregroundColor: Colors.white,
    ),
  );
}

class TalentXApp extends StatelessWidget {
  const TalentXApp({super.key});

  @override
  Widget build(BuildContext context) {
    context.select<AppState, bool>((_) => gEnglish);
    return MaterialApp(
      title: 'TalentX',
      debugShowCheckedModeBanner: false,
      locale: Locale(gEnglish ? 'en' : 'ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: buildTheme(),
      home: const RootGate(),
    );
  }
}

/// Chooses the right experience according to the signed-in user's role.
class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    if (state.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final user = state.user;
    if (user == null) return const LoginScreen();
    switch (user.role) {
      case UserRole.talent:
        return user.onboarded
            ? const TalentShell()
            : const AssessmentScreen(onboarding: true);
      case UserRole.trainer:
      case UserRole.organization:
        return const OrgShell();
      case UserRole.admin:
        return const AdminShell();
    }
  }
}
