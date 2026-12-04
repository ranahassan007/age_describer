import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../services/age_service.dart';
import '../widgets/ui_parts.dart';

class AgeDescriberScreen extends StatefulWidget {
  const AgeDescriberScreen({super.key});

  @override
  State<AgeDescriberScreen> createState() => _AgeDescriberScreenState();
}

class _AgeDescriberScreenState extends State<AgeDescriberScreen> {
  final TextEditingController _controller = TextEditingController();
  String? _resultKey; // translation key of the result

  void _describe() {
    FocusScope.of(context).unfocus();
    final age = int.tryParse(_controller.text.trim());
    setState(() {
      _resultKey = age == null ? 'invalid_number' : describeAgeKey(age);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final key = _resultKey;
    final isError = key == 'invalid_number' || key == 'age_negative';

    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'btn_describer'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const SizedBox(height: 12),
          const Center(child: IconBadge(Icons.person_search_rounded, size: 84)),
          const SizedBox(height: 28),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _describe(),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              labelText: tr(context, 'enter_age'),
              prefixIcon: const Icon(Icons.cake_outlined),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            icon: const Icon(Icons.auto_awesome),
            label: Text(tr(context, 'describe_my_age')),
            onPressed: _describe,
          ),
          const SizedBox(height: 24),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: key == null
                ? const SizedBox.shrink(key: ValueKey('empty'))
                : Container(
                    key: ValueKey(key),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
                    decoration: BoxDecoration(
                      color: isError ? scheme.errorContainer : scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Text(
                      tr(context, key),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        height: 1.3,
                        fontWeight: FontWeight.w800,
                        color: isError
                            ? scheme.onErrorContainer
                            : scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
