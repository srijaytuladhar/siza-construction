import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/routes/app_router.dart';
import 'core/services/hive_service.dart';
import 'core/shared/providers.dart';
import 'core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive local offline databases and seed items
  await HiveService.init();

  runApp(
    const ProviderScope(
      child: SizaConstructionApp(),
    ),
  );
}

class SizaConstructionApp extends ConsumerWidget {
  const SizaConstructionApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch reactive theme shifts (light/dark mode toggles)
    final themeMode = ref.watch(themeProvider);

    return MaterialApp.router(
      title: 'Siza Construction',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: AppRouter.router,
    );
  }
}
