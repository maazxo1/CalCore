import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/food_analysis_provider.dart';
import 'providers/history_provider.dart';
import 'screens/food_analysis_screen.dart';
import 'screens/onboarding_screen.dart';
import 'services/history_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final showOnboarding =
      !(await HistoryService().hasCompletedOnboarding());
  runApp(CalCoreApp(showOnboarding: showOnboarding));
}

class CalCoreApp extends StatelessWidget {
  final bool showOnboarding;

  const CalCoreApp({super.key, required this.showOnboarding});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FoodAnalysisProvider()),
        ChangeNotifierProvider(create: (_) => HistoryProvider()),
      ],
      child: MaterialApp(
        title: 'CalCore',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: showOnboarding
            ? const OnboardingScreen()
            : const FoodAnalysisScreen(),
      ),
    );
  }
}
