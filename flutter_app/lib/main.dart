import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'providers/settings_provider.dart';
import 'providers/health_provider.dart';
import 'services/api_service.dart';
import 'localization/app_localizations.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HealthMateApp());
}

class HealthMateApp extends StatelessWidget {
  const HealthMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProxyProvider<SettingsProvider, HealthProvider>(
          create: (ctx) {
            final settings = Provider.of<SettingsProvider>(ctx, listen: false);
            return HealthProvider(
              apiService: ApiService(baseUrl: settings.baseUrl),
            );
          },
          update: (ctx, settings, health) {
            health?.updateApiBaseUrl(settings.baseUrl);
            return health ??
                HealthProvider(
                  apiService: ApiService(baseUrl: settings.baseUrl),
                );
          },
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: 'HealthMate AI',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.buildTheme(
              brightness: Brightness.light,
              locale: settings.locale,
            ),
            darkTheme: AppTheme.buildTheme(
              brightness: Brightness.dark,
              locale: settings.locale,
            ),
            themeMode: settings.themeMode,
            locale: settings.locale,
            supportedLocales: const [
              Locale('en', ''),
              Locale('ar', ''),
            ],
            localizationsDelegates: const [
              AppLocalizationsDelegate(),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
