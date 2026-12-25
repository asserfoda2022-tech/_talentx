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

const Color kBrand = Color(0xFF5B3DF5);
const Color kAccent = Color(0xFF00B8A9);

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: kBrand, secondary: kAccent);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: const Color(0xFFF7F6FB),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      centerTitle: true,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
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
