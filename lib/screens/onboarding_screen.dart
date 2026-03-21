import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/food_analysis_provider.dart';
import '../providers/history_provider.dart';
import '../services/history_service.dart';
import 'food_analysis_screen.dart';
import 'tdee_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  final _urlController = TextEditingController();
  final _calorieController = TextEditingController(text: '2000');

  int _currentPage = 0;
  bool _testingConnection = false;
  bool? _connectionOk;

  @override
  void initState() {
    super.initState();
    final currentUrl = context.read<FoodAnalysisProvider>().serverUrl;
    _urlController.text = currentUrl;
  }

  @override
  void dispose() {
    _pageController.dispose();
    _urlController.dispose();
    _calorieController.dispose();
    super.dispose();
  }

  void _next() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _finish();
    }
  }

  void _prev() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutCubic,
    );
  }

  Future<void> _testConnection() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;
    setState(() {
      _testingConnection = true;
      _connectionOk = null;
    });
    final provider = context.read<FoodAnalysisProvider>();
    provider.updateServerUrl(url);
    await provider.checkHealth();
    if (mounted) {
      setState(() {
        _testingConnection = false;
        _connectionOk = provider.serverHealthy;
      });
    }
  }

  Future<void> _openTdee() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TdeeScreen()),
    );
    if (!mounted) return;
    final goal = context.read<HistoryProvider>().goals.calories;
    _calorieController.text = goal.toStringAsFixed(0);
  }

  Future<void> _finish() async {
    // Save calorie goal
    final calories = double.tryParse(_calorieController.text) ?? 2000;
    final history = context.read<HistoryProvider>();
    await history.updateGoals(history.goals.copyWith(calories: calories));

    // Mark onboarding done
    await HistoryService().setOnboardingComplete();

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const FoodAnalysisScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0E14),
      body: SafeArea(
        child: Column(
          children: [
            // Progress dots
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Row(
                children: List.generate(3, (i) {
                  final active = i == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.only(right: 6),
                    width: active ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(99),
                      color: active
                          ? const Color(0xFF00FFCC)
                          : Colors.white.withValues(alpha: 0.15),
                    ),
                  );
                }),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (p) => setState(() => _currentPage = p),
                children: [
                  _Page1(),
                  _Page2(
                    urlController: _urlController,
                    testingConnection: _testingConnection,
                    connectionOk: _connectionOk,
                    onTest: _testConnection,
                  ),
                  _Page3(
                    calorieController: _calorieController,
                    onOpenTdee: _openTdee,
                  ),
                ],
              ),
            ),
            // Navigation buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
              child: Row(
                children: [
                  if (_currentPage > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _prev,
                        style: OutlinedButton.styleFrom(
                          padding:
                              const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('Back'),
                      ),
                    ),
                  if (_currentPage > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: _next,
                      style: FilledButton.styleFrom(
                        padding:
                            const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        _currentPage == 2 ? 'Get Started' : 'Next',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Page 1 — Welcome
// ---------------------------------------------------------------------------

class _Page1 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF00FFCC).withValues(alpha: 0.1),
              border: Border.all(
                  color: const Color(0xFF00FFCC).withValues(alpha: 0.3),
                  width: 2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00FFCC).withValues(alpha: 0.2),
                  blurRadius: 40,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: const Icon(Icons.restaurant_menu_rounded,
                color: Color(0xFF00FFCC), size: 48),
          ),
          const SizedBox(height: 40),
          const Text(
            'CalCore',
            style: TextStyle(
              color: Colors.white,
              fontSize: 42,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Nutrition Intelligence',
            style: TextStyle(
              color: Color(0xFF00FFCC),
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Snap a photo of your meal. Our AI pipeline detects, weighs and analyses every ingredient — giving you precise macros in seconds.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white54,
              fontSize: 15,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 40),
          _FeatureRow(
              icon: Icons.camera_alt_rounded,
              text: 'Multi-angle photo analysis'),
          const SizedBox(height: 12),
          _FeatureRow(
              icon: Icons.scale_rounded,
              text: 'AI-powered volume & weight estimation'),
          const SizedBox(height: 12),
          _FeatureRow(
              icon: Icons.history_rounded,
              text: 'Daily logs with streak tracking'),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeatureRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: const Color(0xFF00FFCC).withValues(alpha: 0.1),
          ),
          child:
              Icon(icon, color: const Color(0xFF00FFCC), size: 18),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(text,
              style: const TextStyle(color: Colors.white70, fontSize: 14)),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Page 2 — Server Setup
// ---------------------------------------------------------------------------

class _Page2 extends StatelessWidget {
  final TextEditingController urlController;
  final bool testingConnection;
  final bool? connectionOk;
  final VoidCallback onTest;

  const _Page2({
    required this.urlController,
    required this.testingConnection,
    required this.connectionOk,
    required this.onTest,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: const Color(0xFF1982C4).withValues(alpha: 0.15),
            ),
            child: const Icon(Icons.wifi_rounded,
                color: Color(0xFF1982C4), size: 28),
          ),
          const SizedBox(height: 24),
          const Text(
            'Connect to Your Server',
            style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          const Text(
            'CalCore talks to a Python AI server running on your machine or local network. Enter the server address below.',
            style: TextStyle(color: Colors.white54, fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 32),
          const Text('SERVER URL',
              style: TextStyle(
                  color: Color(0xFF00FFCC),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2)),
          const SizedBox(height: 8),
          TextField(
            controller: urlController,
            keyboardType: TextInputType.url,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'http://192.168.x.x:8000',
              hintStyle: const TextStyle(color: Colors.white24),
              filled: true,
              fillColor: const Color(0xFF141A25),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    BorderSide(color: Colors.white.withValues(alpha: 0.1)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    BorderSide(color: Colors.white.withValues(alpha: 0.1)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                    color: Color(0xFF00FFCC), width: 1.5),
              ),
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 14),
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: testingConnection ? null : onTest,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              minimumSize: const Size(double.infinity, 0),
            ),
            icon: testingConnection
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Color(0xFF00FFCC)),
                  )
                : const Icon(Icons.cable_rounded),
            label: Text(testingConnection
                ? 'Testing...'
                : 'Test Connection'),
          ),
          if (connectionOk != null) ...[
            const SizedBox(height: 14),
            _ConnectionStatus(ok: connectionOk!),
          ],
          const SizedBox(height: 24),
          Text(
            'You can skip this and configure it later in Settings.',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.3), fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ConnectionStatus extends StatelessWidget {
  final bool ok;
  const _ConnectionStatus({required this.ok});

  @override
  Widget build(BuildContext context) {
    final color =
        ok ? const Color(0xFF39FF14) : const Color(0xFFFF3366);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(
              ok ? Icons.check_circle_rounded : Icons.error_rounded,
              color: color,
              size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              ok
                  ? 'Connected — models loaded and ready.'
                  : 'Could not connect. Check the URL and server status.',
              style: TextStyle(color: color, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Page 3 — Set Goals
// ---------------------------------------------------------------------------

class _Page3 extends StatelessWidget {
  final TextEditingController calorieController;
  final VoidCallback onOpenTdee;

  const _Page3({
    required this.calorieController,
    required this.onOpenTdee,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: const Color(0xFFFFD700).withValues(alpha: 0.12),
            ),
            child: const Icon(Icons.flag_rounded,
                color: Color(0xFFFFD700), size: 28),
          ),
          const SizedBox(height: 24),
          const Text(
            'Set Your Daily Goal',
            style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          const Text(
            'How many calories do you want to target each day? You can always adjust this later.',
            style: TextStyle(color: Colors.white54, fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 32),
          const Text('DAILY CALORIE GOAL',
              style: TextStyle(
                  color: Color(0xFF00FFCC),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2)),
          const SizedBox(height: 8),
          TextField(
            controller: calorieController,
            keyboardType: TextInputType.number,
            style: const TextStyle(
                color: Color(0xFFFFD700),
                fontSize: 28,
                fontWeight: FontWeight.w900),
            decoration: InputDecoration(
              suffix: const Text('kcal',
                  style: TextStyle(color: Colors.white38, fontSize: 16)),
              filled: true,
              fillColor: const Color(0xFF141A25),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    BorderSide(color: Colors.white.withValues(alpha: 0.1)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    BorderSide(color: Colors.white.withValues(alpha: 0.1)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                    color: Color(0xFFFFD700), width: 1.5),
              ),
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 14),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onOpenTdee,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 0),
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: const BorderSide(
                  color: Color(0xFFFFD700), width: 1.2),
              foregroundColor: const Color(0xFFFFD700),
            ),
            icon: const Icon(Icons.calculate_rounded),
            label: const Text('Calculate with TDEE Calculator'),
          ),
          const SizedBox(height: 12),
          const Text(
            'The TDEE calculator uses your age, weight, height and activity level to find your ideal calorie target.',
            style: TextStyle(color: Colors.white30, fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }
}
