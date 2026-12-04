import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../services/age_service.dart';
import '../services/share_service.dart';
import '../widgets/ui_parts.dart';

class AgeCalculatorScreen extends StatefulWidget {
  const AgeCalculatorScreen({super.key});

  @override
  State<AgeCalculatorScreen> createState() => _AgeCalculatorScreenState();
}

class _AgeCalculatorScreenState extends State<AgeCalculatorScreen> {
  DateTime? _birthDate;
  AgeResult? _result;
  String? _errorKey;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? now,
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: tr(context, 'select_dob_help'),
    );
    if (picked != null) {
      setState(() {
        _birthDate = picked;
        _result = null;
        _errorKey = null;
      });
    }
  }

  void _calculate() {
    if (_birthDate == null) {
      setState(() => _errorKey = 'select_dob_first');
      return;
    }
    setState(() {
      _errorKey = null;
      _result = calculateAge(_birthDate!);
    });
  }

  /// Text sent through the share menu (no date of birth is included).
  String _shareText(AgeResult r) {
    final ymd = tr(context, 'ymd', {
      'y': '${r.years}',
      'm': '${r.months}',
      'd': '${r.days}',
    });
    final next = r.daysToNextBirthday == 0
        ? tr(context, 'today_birthday')
        : tr(context, 'in_days', {'n': formatNumber(r.daysToNextBirthday)});
    return '${tr(context, 'share_my_age')}: $ymd\n'
        '${tr(context, 'total_days')}: ${formatNumber(r.totalDays)}\n'
        '${tr(context, 'next_birthday')}: $next\n\n'
        '${tr(context, 'share_footer')}';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final r = _result;
    final dob = _birthDate;

    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'btn_calculator'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          DateField(
            icon: Icons.calendar_month_rounded,
            filled: dob != null,
            text: dob == null
                ? tr(context, 'select_dob')
                : tr(context, 'dob_label', {'date': formatDate(dob)}),
            onTap: _pickDate,
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            icon: const Icon(Icons.calculate_rounded),
            label: Text(tr(context, 'calculate_age')),
            onPressed: _calculate,
          ),
          if (_errorKey != null) ...[
            const SizedBox(height: 14),
            Text(
              tr(context, _errorKey!),
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.error, fontWeight: FontWeight.w600),
            ),
          ],
          if (r != null && dob != null) ...[
            const SizedBox(height: 24),
            GradientCard(
              child: Row(
                children: [
                  Expanded(child: StatBox(value: '${r.years}', label: tr(context, 'unit_years'))),
                  const SizedBox(width: 10),
                  Expanded(child: StatBox(value: '${r.months}', label: tr(context, 'unit_months'))),
                  const SizedBox(width: 10),
                  Expanded(child: StatBox(value: '${r.days}', label: tr(context, 'unit_days'))),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                leading: const IconBadge(Icons.cake_rounded),
                title: Text(
                  tr(context, 'next_birthday'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: Text(
                  r.daysToNextBirthday == 0
                      ? tr(context, 'today_birthday')
                      : tr(context, 'in_days', {'n': formatNumber(r.daysToNextBirthday)}),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: scheme.primary,
                  ),
                ),
              ),
            ),
            SectionTitle(tr(context, 'total_title')),
            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              // Fixed tile height, so the content always fits.
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 124,
              ),
              children: [
                InfoTile(
                  icon: Icons.calendar_view_month_rounded,
                  value: formatNumber(r.totalMonths),
                  label: tr(context, 'total_months'),
                ),
                InfoTile(
                  icon: Icons.date_range_rounded,
                  value: formatNumber(r.totalWeeks),
                  label: tr(context, 'total_weeks'),
                ),
                InfoTile(
                  icon: Icons.today_rounded,
                  value: formatNumber(r.totalDays),
                  label: tr(context, 'total_days'),
                ),
                InfoTile(
                  icon: Icons.schedule_rounded,
                  value: formatNumber(r.totalHours),
                  label: tr(context, 'total_hours'),
                ),
              ],
            ),
            SectionTitle(tr(context, 'birth_details')),
            Card(
              child: Column(
                children: [
                  _DetailRow(Icons.event_rounded, tr(context, 'born_on'),
                      tr(context, weekdayKey(dob))),
                  const Divider(height: 1),
                  _DetailRow(Icons.auto_awesome_rounded, tr(context, 'zodiac_sign'),
                      tr(context, zodiacKey(dob))),
                  const Divider(height: 1),
                  _DetailRow(Icons.groups_rounded, tr(context, 'generation_label'),
                      tr(context, generationKey(dob.year))),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
              icon: const Icon(Icons.share_rounded),
              label: Text(tr(context, 'share_button')),
              onPressed: () => shareText(_shareText(r)),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _DetailRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: IconBadge(icon, size: 40),
      title: Text(label),
      trailing: Text(
        value,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    );
  }
}
