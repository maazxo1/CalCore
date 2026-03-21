import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/history_provider.dart';

enum _Sex { male, female }

enum _Activity {
  sedentary,
  light,
  moderate,
  active,
  veryActive,
}

extension _ActivityLabel on _Activity {
  String get label {
    switch (this) {
      case _Activity.sedentary:
        return 'Sedentary (desk job, no exercise)';
      case _Activity.light:
        return 'Light (1–3 days/week)';
      case _Activity.moderate:
        return 'Moderate (3–5 days/week)';
      case _Activity.active:
        return 'Active (6–7 days/week)';
      case _Activity.veryActive:
        return 'Very Active (physical job + training)';
    }
  }

  double get multiplier {
    switch (this) {
      case _Activity.sedentary:
        return 1.2;
      case _Activity.light:
        return 1.375;
      case _Activity.moderate:
        return 1.55;
      case _Activity.active:
        return 1.725;
      case _Activity.veryActive:
        return 1.9;
    }
  }
}

class TdeeScreen extends StatefulWidget {
  const TdeeScreen({super.key});

  @override
  State<TdeeScreen> createState() => _TdeeScreenState();
}

class _TdeeScreenState extends State<TdeeScreen> {
  final _ageCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();

  _Sex _sex = _Sex.male;
  _Activity _activity = _Activity.moderate;
  bool _useKg = true;
  bool _useCm = true;

  double? _bmr;
  double? _tdee;

  @override
  void dispose() {
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    super.dispose();
  }

  void _calculate() {
    final age = int.tryParse(_ageCtrl.text);
    final weightRaw = double.tryParse(_weightCtrl.text);
    final heightRaw = double.tryParse(_heightCtrl.text);

    if (age == null || weightRaw == null || heightRaw == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields.')),
      );
      return;
    }

    final weightKg = _useKg ? weightRaw : weightRaw * 0.453592;
    final heightCm = _useCm ? heightRaw : heightRaw * 2.54;

    // Mifflin-St Jeor
    final bmr = _sex == _Sex.male
        ? (10 * weightKg) + (6.25 * heightCm) - (5 * age) + 5
        : (10 * weightKg) + (6.25 * heightCm) - (5 * age) - 161;

    setState(() {
      _bmr = bmr;
      _tdee = bmr * _activity.multiplier;
    });
  }

  Future<void> _applyGoal(double tdee) async {
    final current = context.read<HistoryProvider>().goals;
    final updated = current.copyWith(calories: tdee.roundToDouble());
    await context.read<HistoryProvider>().updateGoals(updated);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Daily goal set to ${tdee.toStringAsFixed(0)} kcal'),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0E14),
      appBar: AppBar(
        title: const Text('TDEE Calculator'),
        backgroundColor: const Color(0xFF141A25),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _sectionLabel('Biological Sex'),
            const SizedBox(height: 10),
            _glassCard(
              child: Row(
                children: [
                  _sexOption(_Sex.male, 'Male', Icons.male_rounded),
                  const SizedBox(width: 12),
                  _sexOption(_Sex.female, 'Female', Icons.female_rounded),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _sectionLabel('Measurements'),
            const SizedBox(height: 10),
            _glassCard(
              child: Column(
                children: [
                  _inputRow(
                    label: 'Age',
                    controller: _ageCtrl,
                    unit: 'years',
                    unitColor: Colors.white54,
                  ),
                  _divider(),
                  _inputRow(
                    label: 'Weight',
                    controller: _weightCtrl,
                    unit: _useKg ? 'kg' : 'lbs',
                    unitColor: const Color(0xFF00FFCC),
                    trailing: _unitToggle(
                      a: 'kg',
                      b: 'lbs',
                      useA: _useKg,
                      onToggle: (v) => setState(() => _useKg = v),
                    ),
                  ),
                  _divider(),
                  _inputRow(
                    label: 'Height',
                    controller: _heightCtrl,
                    unit: _useCm ? 'cm' : 'in',
                    unitColor: const Color(0xFF00FFCC),
                    trailing: _unitToggle(
                      a: 'cm',
                      b: 'in',
                      useA: _useCm,
                      onToggle: (v) => setState(() => _useCm = v),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _sectionLabel('Activity Level'),
            const SizedBox(height: 10),
            _glassCard(
              child: Column(
                children: _Activity.values.map((a) {
                  final selected = _activity == a;
                  return InkWell(
                    onTap: () => setState(() => _activity = a),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 4),
                      child: Row(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected
                                    ? const Color(0xFF00FFCC)
                                    : Colors.white30,
                                width: 2,
                              ),
                              color: selected
                                  ? const Color(0xFF00FFCC)
                                  : Colors.transparent,
                            ),
                            child: selected
                                ? const Icon(Icons.check,
                                    size: 11, color: Color(0xFF0B0E14))
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              a.label,
                              style: TextStyle(
                                color: selected ? Colors.white : Colors.white60,
                                fontSize: 13,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _calculate,
              icon: const Icon(Icons.calculate_rounded),
              label: const Text('Calculate'),
              style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16)),
            ),
            if (_bmr != null && _tdee != null) ...[
              const SizedBox(height: 24),
              _ResultCard(
                bmr: _bmr!,
                tdee: _tdee!,
                onApply: () => _applyGoal(_tdee!),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _sexOption(_Sex sex, String label, IconData icon) {
    final selected = _sex == sex;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _sex = sex),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: selected
                ? const Color(0xFF00FFCC).withValues(alpha: 0.15)
                : Colors.white.withValues(alpha: 0.04),
            border: Border.all(
              color: selected
                  ? const Color(0xFF00FFCC).withValues(alpha: 0.5)
                  : Colors.white.withValues(alpha: 0.08),
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Icon(icon,
                  color: selected ? const Color(0xFF00FFCC) : Colors.white38,
                  size: 26),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected ? const Color(0xFF00FFCC) : Colors.white54,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputRow({
    required String label,
    required TextEditingController controller,
    required String unit,
    required Color unitColor,
    Widget? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Text(label,
                style:
                    const TextStyle(color: Colors.white70, fontSize: 13)),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textAlign: TextAlign.right,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                suffix: Text(unit,
                    style:
                        TextStyle(color: unitColor, fontSize: 12)),
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 12),
            trailing,
          ],
        ],
      ),
    );
  }

  Widget _unitToggle({
    required String a,
    required String b,
    required bool useA,
    required void Function(bool) onToggle,
  }) {
    return GestureDetector(
      onTap: () => onToggle(!useA),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white.withValues(alpha: 0.07),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: a,
                style: TextStyle(
                  color: useA ? const Color(0xFF00FFCC) : Colors.white30,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
              const TextSpan(
                  text: ' / ',
                  style: TextStyle(color: Colors.white24, fontSize: 11)),
              TextSpan(
                text: b,
                style: TextStyle(
                  color: !useA ? const Color(0xFF00FFCC) : Colors.white30,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _glassCard({required Widget child}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: const Color(0xFF141A25),
          border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
        ),
        child: child,
      );

  Widget _sectionLabel(String text) => Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: Color(0xFF00FFCC),
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ),
      );

  Widget _divider() =>
      Divider(height: 1, color: Colors.white.withValues(alpha: 0.06));
}

class _ResultCard extends StatelessWidget {
  final double bmr;
  final double tdee;
  final VoidCallback onApply;

  const _ResultCard(
      {required this.bmr, required this.tdee, required this.onApply});

  @override
  Widget build(BuildContext context) {
    final goals = [
      ('Lose weight', tdee - 500, const Color(0xFF39FF14)),
      ('Maintain', tdee, const Color(0xFF00FFCC)),
      ('Gain muscle', tdee + 300, const Color(0xFFFFD700)),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: const Color(0xFF141A25),
        border: Border.all(
            color: const Color(0xFF00FFCC).withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00FFCC).withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bolt_rounded,
                  color: Color(0xFF00FFCC), size: 20),
              const SizedBox(width: 8),
              const Text('Your Results',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _statBox('BMR', bmr, 'kcal/day',
                  'Calories at complete rest', Colors.white54),
              const SizedBox(width: 12),
              _statBox('TDEE', tdee, 'kcal/day',
                  'Total daily energy expenditure',
                  const Color(0xFF00FFCC)),
            ],
          ),
          const SizedBox(height: 20),
          const Text('DAILY CALORIE TARGETS',
              style: TextStyle(
                  color: Colors.white38,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1)),
          const SizedBox(height: 10),
          ...goals.map((g) => _goalRow(
              context, g.$1, g.$2, g.$3,
              onTap: () async {
                final current =
                    context.read<HistoryProvider>().goals;
                final updated =
                    current.copyWith(calories: g.$2.roundToDouble());
                await context
                    .read<HistoryProvider>()
                    .updateGoals(updated);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(
                            'Goal set to ${g.$2.toStringAsFixed(0)} kcal (${g.$1})')),
                  );
                  Navigator.pop(context);
                }
              })),
        ],
      ),
    );
  }

  Widget _statBox(String label, double value, String unit, String sub,
      Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: color.withValues(alpha: 0.07),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(value.toStringAsFixed(0),
                style: TextStyle(
                    color: color,
                    fontSize: 22,
                    fontWeight: FontWeight.w900)),
            Text(unit,
                style: const TextStyle(
                    color: Colors.white38, fontSize: 11)),
            const SizedBox(height: 4),
            Text(sub,
                style: const TextStyle(
                    color: Colors.white30, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _goalRow(BuildContext context, String label, double calories,
      Color color,
      {required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: color.withValues(alpha: 0.07),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color,
                      boxShadow: [
                        BoxShadow(
                            color: color.withValues(alpha: 0.6),
                            blurRadius: 6)
                      ])),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(label,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13))),
              Text('${calories.toStringAsFixed(0)} kcal',
                  style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w800,
                      fontSize: 13)),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_ios_rounded,
                  size: 12, color: color.withValues(alpha: 0.6)),
            ],
          ),
        ),
      ),
    );
  }
}
