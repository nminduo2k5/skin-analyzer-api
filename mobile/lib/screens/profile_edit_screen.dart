import 'package:flutter/material.dart';

import '../app_scope.dart';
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
    setState(() => _saving = true);
    await prefs.saveProfile(
      name: _nameController.text,
      skinType: _skinType,
      birthYear: _birthYear,
    );
    messenger.showSnackBar(const SnackBar(content: Text('Đã lưu hồ sơ')));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final thisYear = DateTime.now().year;

    return Scaffold(
      appBar: AppBar(title: const Text('Thông tin cá nhân')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const _Label('Tên hiển thị'),
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              maxLength: 40,
              decoration: const InputDecoration(
                hintText: 'Ví dụ: Minh Anh',
                counterText: '',
              ),
            ),
            const SizedBox(height: 20),
            const _Label('Loại da'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final type in AppPrefs.skinTypes)
                  ChoiceChip(
                    label: Text(type),
                    selected: _skinType == type,
                    onSelected: (selected) =>
                        setState(() => _skinType = selected ? type : null),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            const _Label('Năm sinh'),
            DropdownButtonFormField<int?>(
              initialValue: _birthYear,
              isExpanded: true,
              decoration: const InputDecoration(),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('Không chọn'),
                ),
                for (var year = thisYear - 13; year >= thisYear - 100; year--)
                  DropdownMenuItem<int?>(value: year, child: Text('$year')),
              ],
              onChanged: (year) => setState(() => _birthYear = year),
            ),
            const SizedBox(height: 12),
            const Text(
              'Thông tin này chỉ được lưu trên máy của bạn và không được gửi '
              'đi đâu.',
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: const Text('Lưu'),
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
          fontWeight: FontWeight.w800,
          color: AppColors.text,
        ),
      ),
    );
  }
}
