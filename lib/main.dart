import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/billing/purchase_service.dart';
import 'core/common/app_state.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'data/providers/job_provider.dart';
import 'navigation/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final appState        = AppState();
  final purchaseService = PurchaseService();
  final jobProvider     = JobProvider();

  await appState.init();
  await purchaseService.init();
  await jobProvider.init();
  await NotificationService.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: appState),
        ChangeNotifierProvider.value(value: purchaseService),
        ChangeNotifierProvider.value(value: jobProvider),
      ],
      child: const PasswordForgeApp(),
    ),
  );
}

class PasswordForgeApp extends StatelessWidget {
  const PasswordForgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<AppState>().themeMode;
    return MaterialApp.router(
      title: 'PasswordForge',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: AppRouter.router,
      debugShowCheckedModeBanner: false,
    );
  }
}
