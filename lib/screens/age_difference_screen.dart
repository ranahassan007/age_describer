import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../services/age_service.dart';
import '../services/share_service.dart';
import '../widgets/ui_parts.dart';

class AgeDifferenceScreen extends StatefulWidget {
  const AgeDifferenceScreen({super.key});

  @override
  State<AgeDifferenceScreen> createState() => _AgeDifferenceScreenState();
}

class _AgeDifferenceScreenState extends State<AgeDifferenceScreen> {
  DateTime? _first;
  DateTime? _second;
  DateDiff? _diff;
  String? _errorKey;

  Future<void> _pick(bool isFirst) async {
    final now = DateTime.now();
    final current = isFirst ? _first : _second;
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: tr(context, isFirst ? 'person1_help' : 'person2_help'),
    );
    if (picked != null) {
      setState(() {
        if (isFirst) {
          _first = picked;
        } else {
          _second = picked;
        }
        _diff = null;
        _errorKey = null;
      });
    }
  }

  void _compare() {
    if (_first == null || _second == null) {
      setState(() => _errorKey = 'select_both');
      return;
    }
    setState(() {
      _errorKey = null;
      _diff = compareDates(_first!, _second!);
    });
  }

  String _olderKey() {
    if (_first!.isAtSameMomentAs(_second!)) return 'same_day';
    return _first!.isBefore(_second!) ? 'person1_older' : 'person2_older';
  }

  /// Text sent through the share menu.
  String _shareText(DateDiff d) {
    final ymd = tr(context, 'ymd', {
      'y': '${d.years}',
      'm': '${d.months}',
      'd': '${d.days}',
    });
    return '${tr(context, 'share_age_difference')}: $ymd\n'
        '${tr(context, 'days_apart', {'n': formatNumber(d.totalDays)})}\n'
        '${tr(context, _olderKey())}\n\n'
        '${tr(context, 'share_footer')}';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final d = _diff;

    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'btn_difference'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          DateField(
            icon: Icons.person_rounded,
            filled: _first != null,
            text: _first == null
                ? tr(context, 'person1_dob')
                : tr(context, 'person1_label', {'date': formatDate(_first!)}),
            onTap: () => _pick(true),
          ),
          const SizedBox(height: 12),
          DateField(
            icon: Icons.person_outline_rounded,
            filled: _second != null,
            text: _second == null
                ? tr(context, 'person2_dob')
                : tr(context, 'person2_label', {'date': formatDate(_second!)}),
            onTap: () => _pick(false),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            icon: const Icon(Icons.compare_arrows_rounded),
            label: Text(tr(context, 'compare')),
            onPressed: _compare,
          ),
          if (_errorKey != null) ...[
            const SizedBox(height: 14),
            Text(
              tr(context, _errorKey!),
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.error, fontWeight: FontWeight.w600),
            ),
          ],
          if (d != null) ...[
            const SizedBox(height: 24),
            GradientCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: StatBox(value: '${d.years}', label: tr(context, 'unit_years'))),
                      const SizedBox(width: 10),
                      Expanded(child: StatBox(value: '${d.months}', label: tr(context, 'unit_months'))),
                      const SizedBox(width: 10),
                      Expanded(child: StatBox(value: '${d.days}', label: tr(context, 'unit_days'))),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    tr(context, 'days_apart', {'n': formatNumber(d.totalDays)}),
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withValues(alpha: 0.92),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr(context, _olderKey()),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
              icon: const Icon(Icons.share_rounded),
              label: Text(tr(context, 'share_button')),
              onPressed: () => shareText(_shareText(d)),
            ),
          ],
        ],
      ),
    );
  }
}
