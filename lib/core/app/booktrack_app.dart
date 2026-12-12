import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/auth/login_screen.dart';
import '../../features/catalogue/book_repository.dart';
import '../../features/catalogue/explore_screen.dart';
import '../../features/catalogue/search_model.dart';
import '../../features/profile/settings_model.dart';
import 'app_theme.dart';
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
      initialRoute: signedIn ? Routes.explore : Routes.login,
      routes: {
        Routes.login: (_) => const LoginScreen(),
        // The search model lives as long as the screen.
        Routes.explore: (context) => ChangeNotifierProvider(
          create: (context) => SearchModel(context.read<BookRepository>()),
          child: const ExploreScreen(),
        ),
      },
    );
  }
}
