import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'services/storage_service.dart';
import 'viewmodels/chore_viewmodel.dart';
import 'views/home_view.dart';

void main() => runApp(const ChoreApp());

// Change this one color to re-theme the whole app.
const _seed = Color(0xFF00897B);

ThemeData _buildTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(seedColor: _seed, brightness: brightness);
  final base = ThemeData(
      brightness: brightness, colorScheme: scheme, useMaterial3: true);

  // Nunito for body text, Fredoka for headings and titles.
    // Nunito for body text, Fredoka for headings and titles.
  final t = base.textTheme;
  TextStyle? n(TextStyle? s) => GoogleFonts.nunito(textStyle: s);
  final textTheme = t.copyWith(
    displayLarge: n(t.displayLarge),
    displayMedium: n(t.displayMedium),
    displaySmall: n(t.displaySmall),
    headlineLarge: n(t.headlineLarge),
    headlineMedium: n(t.headlineMedium),
    headlineSmall: GoogleFonts.fredoka(
        textStyle: t.headlineSmall, fontWeight: FontWeight.w600),
    titleLarge: GoogleFonts.fredoka(
        textStyle: t.titleLarge, fontWeight: FontWeight.w600),
    titleMedium: GoogleFonts.nunito(
        textStyle: t.titleMedium, fontWeight: FontWeight.w700),
    titleSmall: n(t.titleSmall),
    bodyLarge: n(t.bodyLarge),
    bodyMedium: n(t.bodyMedium),
    bodySmall: n(t.bodySmall),
    labelLarge: n(t.labelLarge),
    labelMedium: n(t.labelMedium),
    labelSmall: n(t.labelSmall),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    textTheme: textTheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.fredoka(
        fontSize: 26,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelStyle: GoogleFonts.nunito(fontWeight: FontWeight.w800, fontSize: 15),
      unselectedLabelStyle:
          GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 15),
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerHigh,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: scheme.secondaryContainer,
      labelStyle: GoogleFonts.nunito(
        color: scheme.onSecondaryContainer,
        fontWeight: FontWeight.w800,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
  );
}

class ChoreApp extends StatelessWidget {
  const ChoreApp({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (_) => ChoreViewModel(StorageService())..start(),
        child: MaterialApp(
          title: 'FAIR SHARE',
          debugShowCheckedModeBanner: false,
          theme: _buildTheme(Brightness.light),
          darkTheme: _buildTheme(Brightness.dark),
          home: const HomeView(),
        ),
      );
}