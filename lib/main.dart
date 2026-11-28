import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'features/data/finance_provider.dart';
import 'features/navigation/main_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  runApp(
    const ProviderScope(
      child: UFinanceApp(),
    ),
  );
}

class UFinanceApp extends ConsumerWidget {
  const UFinanceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeProvider);

    return MaterialApp(
      title: 'UFinance',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.getTheme(state.currentTheme),
      home: const MainNavigationShell(),
    );
  }
}
