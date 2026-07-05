import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'features/gallery/screens/gallery_screen.dart';
import 'features/recording/screens/home_screen.dart';
import 'features/splash/screens/splash_screen.dart';
import 'features/settings/bloc/settings_bloc.dart';
import 'features/settings/screens/settings_screen.dart';

class ScreenRecorderApp extends StatelessWidget {
  const ScreenRecorderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, settings) {
        return MaterialApp(
          title: 'ScreenRec Pro',
          debugShowCheckedModeBanner: false,
          themeMode: settings.themeMode,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          initialRoute: '/',
          routes: {
            '/': (ctx) => const SplashScreen(),
            '/home': (ctx) => const HomeScreen(),
            '/gallery': (ctx) => const GalleryScreen(),
            '/settings': (ctx) => const SettingsScreen(),
          },
        );
      },
    );
  }
}
