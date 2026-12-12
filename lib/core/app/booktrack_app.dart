import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/auth_repository.dart';
import '../../features/auth/login_screen.dart';
import '../../features/catalogue/book.dart';
import '../../features/catalogue/book_details_model.dart';
import '../../features/catalogue/book_details_screen.dart';
import '../../features/catalogue/book_repository.dart';
import '../../features/catalogue/search_model.dart';
import '../../features/library/entry_repository.dart';
import '../../features/library/library_entry.dart';
import '../../features/library/reading_progress_screen.dart';
import '../../features/library/stats_model.dart';
import '../../features/profile/about_screen.dart';
import '../../features/profile/photo_source.dart';
import '../../features/profile/profile_model.dart';
import '../../features/profile/settings_model.dart';
import '../storage/photo_store.dart';
import 'app_theme.dart';
import 'home_shell.dart';
import 'home_tabs.dart';
import 'routes.dart';

/// The app widget. Repositories and app-wide models come from main.dart.
class BookTrackApp extends StatelessWidget {
  const BookTrackApp({super.key, required this.signedIn});

  /// The first route depends on a stored token (R28, F3).
  final bool signedIn;

  @override
  Widget build(BuildContext context) {
    // select: rebuild the whole app only when the appearance changes (R18).
    final appearance = context.select<SettingsModel, Appearance>(
      (settings) => settings.appearance,
    );
    return MaterialApp(
      title: 'BookTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: switch (appearance) {
        Appearance.system => ThemeMode.system,
        Appearance.light => ThemeMode.light,
        Appearance.dark => ThemeMode.dark,
      },
      initialRoute: signedIn ? Routes.home : Routes.login,
      routes: {
        Routes.login: (_) => const LoginScreen(),
        Routes.home: (_) => const _HomeScope(),
        Routes.about: (_) => const AboutScreen(),
      },
      onGenerateRoute: _argumentRoute,
    );
  }

  /// Routes that need an argument.
  static Route<Object?>? _argumentRoute(RouteSettings settings) {
    final argument = settings.arguments;
    return switch ((settings.name, argument)) {
      (Routes.bookDetails, final Book book) => MaterialPageRoute(
        settings: settings,
        builder: (context) => ChangeNotifierProvider(
          create: (context) =>
              BookDetailsModel(context.read<BookRepository>(), book)..load(),
          child: const BookDetailsScreen(),
        ),
      ),
      (Routes.progress, final LibraryEntry entry) => MaterialPageRoute(
        settings: settings,
        builder: (_) => ReadingProgressScreen(entry: entry),
      ),
      _ => null,
    };
  }
}

/// Models that live as long as the signed-in home screen.
class _HomeScope extends StatelessWidget {
  const _HomeScope();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HomeTabs()),
        ChangeNotifierProvider(
          create: (context) => SearchModel(context.read<BookRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) => StatsModel(
            context.read<EntryRepository>(),
            context.read<BookRepository>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => ProfileModel(
            context.read<AuthRepository>(),
            context.read<PhotoSource>(),
            context.read<PhotoStore>(),
            context.read<SharedPreferences>(),
          ),
        ),
      ],
      child: const HomeShell(),
    );
  }
}
