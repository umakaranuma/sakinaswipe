import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sakina_swipe/app/app_dependencies.dart';
import 'package:sakina_swipe/core/config/app_config.dart';
import 'package:sakina_swipe/core/theme/app_theme.dart';
import 'package:sakina_swipe/features/feed/presentation/feed_screen.dart';
import 'package:sakina_swipe/features/onboarding/presentation/onboarding_screen.dart';
import 'package:sakina_swipe/features/settings/application/settings_controller.dart';

class SakinaApp extends StatelessWidget {
  const SakinaApp({required this.dependencies, super.key});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: dependencies.catalog),
        Provider.value(value: dependencies.shareGateway),
        Provider.value(value: dependencies.dailyWidget),
        ChangeNotifierProvider.value(value: dependencies.auth),
        ChangeNotifierProvider.value(value: dependencies.sync),
        ChangeNotifierProvider.value(value: dependencies.pro),
        ChangeNotifierProvider.value(value: dependencies.history),
        Provider.value(value: dependencies.quran),
        Provider.value(value: dependencies.duaBook),
        Provider.value(value: dependencies.linkOpener),
        Provider.value(value: dependencies.licences),
        ChangeNotifierProvider.value(value: dependencies.settings),
        ChangeNotifierProvider.value(value: dependencies.bookmarks),
        ChangeNotifierProvider.value(value: dependencies.dailyProgress),
        ChangeNotifierProvider.value(value: dependencies.recitation),
        ChangeNotifierProvider.value(value: dependencies.reminders),
        ChangeNotifierProvider.value(value: dependencies.downloads),
        ChangeNotifierProvider.value(value: dependencies.prayers),
        ChangeNotifierProvider.value(value: dependencies.readingPosition),
      ],
      child: MaterialApp(
        title: AppConfig.appName,
        navigatorKey: dependencies.navigatorKey,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const _RootGate(),
      ),
    );
  }
}

/// Shows onboarding until it has been completed once.
class _RootGate extends StatelessWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context) {
    final isOnboarded = context.select<SettingsController, bool>(
      (controller) => controller.settings.isOnboardingComplete,
    );
    return isOnboarded ? const FeedScreen() : const OnboardingScreen();
  }
}
