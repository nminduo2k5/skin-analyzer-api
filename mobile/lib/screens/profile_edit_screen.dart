import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../l10n/l10n.dart';
import '../services/app_prefs.dart';
import '../theme/app_theme.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _nameController = TextEditingController();
  String? _skinType;
  int? _birthYear;
  bool _initialised = false;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;
    final prefs = AppScope.of(context).prefs;
    _nameController.text = prefs.name;
    _skinType = prefs.skinType;
    _birthYear = prefs.birthYear;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final prefs = AppScope.of(context).prefs;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final savedText = context.l10n.profileSaved;
    setState(() => _saving = true);
    await prefs.saveProfile(
      name: _nameController.text,
      skinType: _skinType,
      birthYear: _birthYear,
    );
    messenger.showSnackBar(SnackBar(content: Text(savedText)));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final thisYear = DateTime.now().year;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _Label(l10n.profileNameLabel),
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              maxLength: 40,
              decoration: InputDecoration(
                hintText: l10n.profileNameHint,
                counterText: '',
              ),
            ),
            const SizedBox(height: 20),
            _Label(l10n.profileSkinTypeLabel),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final type in AppPrefs.skinTypes)
                  ChoiceChip(
                    label: Text(AppPrefs.skinTypeLabel(type)),
                    selected: _skinType == type,
                    onSelected: (selected) =>
                        setState(() => _skinType = selected ? type : null),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            _Label(l10n.profileBirthYearLabel),
            DropdownButtonFormField<int?>(
              initialValue: _birthYear,
              isExpanded: true,
              decoration: const InputDecoration(),
              items: [
                DropdownMenuItem<int?>(
                  value: null,
                  child: Text(l10n.profileBirthYearNone),
                ),
                for (var year = thisYear - 13; year >= thisYear - 100; year--)
                  DropdownMenuItem<int?>(value: year, child: Text('$year')),
              ],
              onChanged: (year) => setState(() => _birthYear = year),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.profilePrivacyNote,
              style: const TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(l10n.profileSave),
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;

  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
      ),
    );
  }
}
