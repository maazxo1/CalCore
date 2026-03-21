import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/food_analysis_provider.dart';
import '../providers/history_provider.dart';
import '../services/history_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _urlController;
  late TextEditingController _caloriesController;
  late TextEditingController _proteinController;
  late TextEditingController _carbsController;
  late TextEditingController _fatController;

  @override
  void initState() {
    super.initState();
    final apiProvider = context.read<FoodAnalysisProvider>();
    final historyProvider = context.read<HistoryProvider>();
    final goals = historyProvider.goals;

    _urlController = TextEditingController(text: apiProvider.serverUrl);
    _caloriesController =
        TextEditingController(text: goals.calories.toStringAsFixed(0));
    _proteinController =
        TextEditingController(text: goals.protein.toStringAsFixed(0));
    _carbsController =
        TextEditingController(text: goals.carbs.toStringAsFixed(0));
    _fatController =
        TextEditingController(text: goals.fat.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _urlController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final apiProvider = context.read<FoodAnalysisProvider>();
    final historyProvider = context.read<HistoryProvider>();

    final url = _urlController.text.trim();
    if (url.isNotEmpty) {
      apiProvider.updateServerUrl(url);
    }

    final goals = DailyGoals(
      calories: double.tryParse(_caloriesController.text) ?? 2000,
      protein: double.tryParse(_proteinController.text) ?? 150,
      carbs: double.tryParse(_carbsController.text) ?? 250,
      fat: double.tryParse(_fatController.text) ?? 65,
    );
    await historyProvider.updateGoals(goals);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings saved')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0E14),
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: const Color(0xFF141A25),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text(
              'Save',
              style: TextStyle(
                color: Color(0xFF00FFCC),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionHeader('API Connection'),
          const SizedBox(height: 12),
          _glassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label('Server URL'),
                const SizedBox(height: 8),
                _textField(
                  controller: _urlController,
                  hint: 'http://192.168.1.x:8000',
                  keyboardType: TextInputType.url,
                ),
                const SizedBox(height: 8),
                Text(
                  'The IP address of the machine running the Python API server.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white38,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _sectionHeader('Daily Nutrition Goals'),
          const SizedBox(height: 12),
          _glassCard(
            child: Column(
              children: [
                _goalRow(
                  label: 'Calories',
                  unit: 'kcal',
                  controller: _caloriesController,
                  color: const Color(0xFFFFD700),
                ),
                _divider(),
                _goalRow(
                  label: 'Protein',
                  unit: 'g',
                  controller: _proteinController,
                  color: const Color(0xFF39FF14),
                ),
                _divider(),
                _goalRow(
                  label: 'Carbs',
                  unit: 'g',
                  controller: _carbsController,
                  color: const Color(0xFF00F0FF),
                ),
                _divider(),
                _goalRow(
                  label: 'Fat',
                  unit: 'g',
                  controller: _fatController,
                  color: const Color(0xFFFF3366),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _sectionHeader('Data'),
          const SizedBox(height: 12),
          _glassCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: const Color(0xFFFF3366).withValues(alpha: 0.15),
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFFF3366),
                  size: 20,
                ),
              ),
              title: const Text(
                'Clear Meal History',
                style: TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                'Delete all logged meals permanently.',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Colors.white38),
              ),
              onTap: _confirmClearHistory,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClearHistory() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF141A25),
        title: const Text('Clear history?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'This will delete all logged meals and cannot be undone.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Color(0xFFFF3366))),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await context.read<HistoryProvider>().clearAll();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('History cleared')),
        );
      }
    }
  }

  Widget _sectionHeader(String text) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: const Color(0xFF00FFCC),
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
    );
  }

  Widget _glassCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xFF141A25),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: child,
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: Colors.white70,
          ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: Color(0xFF00FFCC), width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }

  Widget _goalRow({
    required String label,
    required String unit,
    required TextEditingController controller,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 6),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(
            width: 90,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
              ),
              decoration: InputDecoration(
                suffix: Text(
                  ' $unit',
                  style: const TextStyle(color: Colors.white38, fontSize: 12),
                ),
                isDense: true,
                filled: true,
                fillColor: color.withValues(alpha: 0.07),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: color.withValues(alpha: 0.2)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: color.withValues(alpha: 0.2)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: color, width: 1.5),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Divider(
      height: 1,
      color: Colors.white.withValues(alpha: 0.06),
    );
  }
}
