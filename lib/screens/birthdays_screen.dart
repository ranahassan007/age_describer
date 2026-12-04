import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/birthday.dart';
import '../services/age_service.dart';
import '../services/birthday_storage.dart';
import '../services/notification_service.dart';
import '../widgets/ui_parts.dart';

class BirthdaysScreen extends StatefulWidget {
  const BirthdaysScreen({super.key});

  @override
  State<BirthdaysScreen> createState() => _BirthdaysScreenState();
}

class _BirthdaysScreenState extends State<BirthdaysScreen> {
  List<Birthday> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Soonest birthday first.
  List<Birthday> _sorted(List<Birthday> list) => [...list]
    ..sort((a, b) =>
        daysUntilBirthday(a.date).compareTo(daysUntilBirthday(b.date)));

  Future<void> _load() async {
    final items = await loadBirthdays();
    if (!mounted) return;
    setState(() {
      _items = _sorted(items);
      _loading = false;
    });
  }

  Future<void> _add() async {
    final birthday = await showDialog<Birthday>(
      context: context,
      builder: (_) => const _AddBirthdayDialog(),
    );
    if (birthday == null) return;
    setState(() => _items = _sorted([..._items, birthday]));
    await saveBirthdays(_items);
    await NotificationService.instance.refreshReminders();
  }

  Future<void> _delete(Birthday b) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(ctx, 'delete_title', {'name': b.name})),
        content: Text(tr(ctx, 'delete_msg')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr(ctx, 'cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr(ctx, 'delete')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _items = _items.where((x) => x.id != b.id).toList());
    await saveBirthdays(_items);
    await NotificationService.instance.refreshReminders();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Always sort on every build so the order can never be stale.
    final items = _sorted(_items);

    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'btn_birthdays'))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add_rounded),
        label: Text(tr(context, 'add')),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.cake_rounded,
                  size: 44,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                tr(context, 'no_birthdays'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.4,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        itemCount: items.length,
        itemBuilder: (context, i) {
          final b = items[i];
          final days = daysUntilBirthday(b.date);
          final turning = '${turningAge(b.date)}';
          final isToday = days == 0;
          final turnsText = isToday
              ? tr(context, 'turns_today', {'age': turning})
              : tr(context, 'turns_in',
              {'age': turning, 'n': formatNumber(days)});
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: heroColors(context),
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Text(
                        b.name.characters.first.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            b.name,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tr(context, 'born_date', {'date': formatDate(b.date)}),
                            style: TextStyle(
                              fontSize: 13,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: isToday
                                  ? scheme.tertiaryContainer
                                  : scheme.primaryContainer,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              turnsText,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: isToday
                                    ? scheme.onTertiaryContainer
                                    : scheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                      onPressed: () => _delete(b),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AddBirthdayDialog extends StatefulWidget {
  const _AddBirthdayDialog();

  @override
  State<_AddBirthdayDialog> createState() => _AddBirthdayDialogState();
}

class _AddBirthdayDialogState extends State<_AddBirthdayDialog> {
  final TextEditingController _name = TextEditingController();
  DateTime? _date;
  String? _errorKey;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: tr(context, 'pick_dob_help'),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty || _date == null) {
      setState(() => _errorKey = 'enter_name_date');
      return;
    }
    Navigator.pop(
      context,
      Birthday(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name,
        date: _date!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(tr(context, 'add_birthday')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 4),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: tr(context, 'name'),
                prefixIcon: const Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 12),
            DateField(
              icon: Icons.calendar_month_rounded,
              filled: _date != null,
              text: _date == null ? tr(context, 'select_dob') : formatDate(_date!),
              onTap: _pickDate,
            ),
            if (_errorKey != null) ...[
              const SizedBox(height: 12),
              Text(
                tr(context, _errorKey!),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(tr(context, 'cancel')),
        ),
        FilledButton(onPressed: _save, child: Text(tr(context, 'save'))),
      ],
    );
  }
}
