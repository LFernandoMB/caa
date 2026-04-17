import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/card_provider.dart';
import 'providers/category_provider.dart';
import 'repositories/card_repository.dart';
import 'repositories/category_repository.dart';
import 'services/database_service.dart';
import 'services/image_picker_service.dart';
import 'utils/app_routes.dart';
import 'utils/app_theme.dart';
import 'views/pages/home_page.dart';
import 'views/pages/settings_page.dart';
import 'views/pages/splash_page.dart';

class CaaApp extends StatelessWidget {
  const CaaApp({
    required this.databaseService,
    required this.imagePickerService,
    super.key,
  });

  final DatabaseService databaseService;
  final ImagePickerService imagePickerService;

  @override
  Widget build(BuildContext context) {
    final categoryRepository = CategoryRepository(databaseService);
    final cardRepository = CardRepository(databaseService);

    return MultiProvider(
      providers: [
        Provider<CategoryRepository>.value(value: categoryRepository),
        Provider<CardRepository>.value(value: cardRepository),
        Provider<ImagePickerService>.value(value: imagePickerService),
        // Provider foi escolhido por ter baixo atrito para um app local-first
        // de médio porte, com fluxo simples de leitura e escrita e fácil
        // evolução para testes e novas features como áudio nos cards.
        ChangeNotifierProvider<CategoryProvider>(
          create: (_) => CategoryProvider(
            repository: categoryRepository,
          )..initialize(),
        ),
        ChangeNotifierProvider<CardProvider>(
          create: (_) => CardProvider(repository: cardRepository),
        ),
      ],
      child: MaterialApp(
        title: 'CAA App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme(),
        routes: {
          AppRoutes.splash: (_) => const SplashPage(),
          AppRoutes.home: (_) => const HomePage(),
          AppRoutes.settings: (_) => const SettingsPage(),
        },
        initialRoute: AppRoutes.splash,
      ),
    );
  }
}
