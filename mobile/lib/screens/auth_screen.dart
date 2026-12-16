import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_scope.dart';
import '../services/account_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

/// Đăng nhập hoặc tạo tài khoản để sao lưu lịch sử.
class AuthScreen extends StatefulWidget {
  /// true: mở ở chế độ tạo tài khoản.
  final bool register;

  const AuthScreen({super.key, this.register = false});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  late bool _register = widget.register;
  bool _busy = false;
  bool _showPassword = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final account = AppScope.of(context).account;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_register) {
        await account.register(
          email: _email.text.trim(),
          password: _password.text,
          name: _name.text.trim(),
        );
      } else {
        await account.login(
          email: _email.text.trim(),
          password: _password.text,
        );
      }
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _register
                ? 'Đã tạo tài khoản. Lịch sử của bạn sẽ được sao lưu.'
                : 'Đã đăng nhập. Lịch sử của bạn sẽ được đồng bộ.',
          ),
        ),
      );
    } on AccountException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_register ? 'Tạo tài khoản' : 'Đăng nhập')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Tài khoản giúp sao lưu kết quả phân tích và xem lại trên máy '
              'khác. Ảnh khuôn mặt không được tải lên, chỉ lưu trên máy này.',
              style: TextStyle(color: AppColors.muted, height: 1.45),
            ),
            const SizedBox(height: 20),
            if (_register) ...[
              TextFormField(
                controller: _name,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Tên (không bắt buộc)',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (v) {
                final email = v?.trim() ?? '';
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                  return 'Nhập email hợp lệ, ví dụ ten@gmail.com';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              obscureText: !_showPassword,
              textInputAction: TextInputAction.done,
              autofillHints: [
                _register ? AutofillHints.newPassword : AutofillHints.password,
              ],
              onFieldSubmitted: (_) => _busy ? null : _submit(),
              decoration: InputDecoration(
                labelText: 'Mật khẩu',
                helperText: _register ? 'Ít nhất 8 ký tự' : null,
                suffixIcon: IconButton(
                  tooltip: _showPassword ? 'Ẩn mật khẩu' : 'Hiện mật khẩu',
                  icon: Icon(
                    _showPassword ? LucideIcons.eyeOff : LucideIcons.eye,
                  ),
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                ),
              ),
              validator: (v) {
                final p = v ?? '';
                if (p.isEmpty) return 'Nhập mật khẩu';
                if (_register && p.length < 8) {
                  return 'Mật khẩu cần ít nhất 8 ký tự';
                }
                return null;
              },
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Text(
                _error!,
                style: const TextStyle(
                  color: AppColors.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_register ? 'Tạo tài khoản' : 'Đăng nhập'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _busy
                  ? null
                  : () => setState(() {
                      _register = !_register;
                      _error = null;
                    }),
              child: Text(
                _register
                    ? 'Đã có tài khoản? Đăng nhập'
                    : 'Chưa có tài khoản? Tạo tài khoản',
              ),
            ),
            if (!_register)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  'Quên mật khẩu? Liên hệ bộ phận hỗ trợ của iClever để được '
                  'cấp lại.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Thẻ tài khoản ở đầu tab Tài khoản.
class AccountSyncCard extends StatelessWidget {
  const AccountSyncCard({super.key});

  @override
  Widget build(BuildContext context) {
    final account = AppScope.of(context).account;
    return ListenableBuilder(
      listenable: account,
      builder: (context, _) {
        final user = account.user;
        if (!account.isSignedIn || user == null) {
          return WhiteCard(
            padding: const EdgeInsets.all(14),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AuthScreen()),
            ),
            child: const Row(
              children: [
                IconBadge(icon: LucideIcons.cloud),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sao lưu lịch sử',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: AppColors.text,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Đăng nhập để giữ kết quả khi đổi máy',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(LucideIcons.chevronRight, color: AppColors.faint),
              ],
            ),
          );
        }

        final last = account.lastSyncAt;
        final status = account.isSyncing
            ? 'Đang đồng bộ...'
            : account.syncError ??
                  (last == null
                      ? 'Chưa đồng bộ'
                      : 'Đồng bộ lúc ${DateFormat('HH:mm, dd/MM', 'vi').format(last)}');
        return WhiteCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const IconBadge(icon: LucideIcons.cloud),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          status,
                          style: TextStyle(
                            color: account.syncError != null
                                ? AppColors.danger
                                : AppColors.muted,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Đồng bộ ngay',
                    onPressed: account.isSyncing
                        ? null
                        : () => account.sync().catchError((_) {}),
                    icon: const Icon(LucideIcons.refreshCw),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 4,
                children: [
                  TextButton(
                    onPressed: () => _changePassword(context, account),
                    child: const Text('Đổi mật khẩu'),
                  ),
                  TextButton(
                    onPressed: () => _logout(context, account),
                    child: const Text('Đăng xuất'),
                  ),
                  TextButton(
                    onPressed: () => _deleteAccount(context, account),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.danger,
                    ),
                    child: const Text('Xoá tài khoản'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _logout(BuildContext context, AccountService account) async {
    final messenger = ScaffoldMessenger.of(context);
    await account.logout();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Đã đăng xuất. Lịch sử vẫn còn trên máy này.'),
      ),
    );
  }

  Future<void> _changePassword(
    BuildContext context,
    AccountService account,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final done = await showDialog<bool>(
      context: context,
      builder: (_) => _PasswordDialog(
        title: 'Đổi mật khẩu',
        fields: const ['Mật khẩu hiện tại', 'Mật khẩu mới (ít nhất 8 ký tự)'],
        confirmLabel: 'Đổi mật khẩu',
        action: (v) => account.changePassword(current: v[0], next: v[1]),
      ),
    );
    if (done == true) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Đã đổi mật khẩu. Các máy khác đã được đăng xuất.'),
        ),
      );
    }
  }

  Future<void> _deleteAccount(
    BuildContext context,
    AccountService account,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final done = await showDialog<bool>(
      context: context,
      builder: (_) => _PasswordDialog(
        title: 'Xoá tài khoản?',
        message:
            'Tài khoản và toàn bộ lịch sử đã sao lưu trên máy chủ sẽ bị xoá '
            'vĩnh viễn. Lịch sử trên máy này vẫn giữ nguyên.',
        fields: const ['Nhập mật khẩu để xác nhận'],
        confirmLabel: 'Xoá tài khoản',
        destructive: true,
        action: (v) => account.deleteAccount(password: v[0]),
      ),
    );
    if (done == true) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Đã xoá tài khoản và dữ liệu sao lưu.')),
      );
    }
  }
}

/// Hộp thoại nhập mật khẩu, tự hiện lỗi từ máy chủ.
class _PasswordDialog extends StatefulWidget {
  final String title;
  final String? message;
  final List<String> fields;
  final String confirmLabel;
  final bool destructive;
  final Future<void> Function(List<String> values) action;

  const _PasswordDialog({
    required this.title,
    this.message,
    required this.fields,
    required this.confirmLabel,
    this.destructive = false,
    required this.action,
  });

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  late final _controllers = [
    for (final _ in widget.fields) TextEditingController(),
  ];
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _confirm() async {
    final values = _controllers.map((c) => c.text).toList();
    if (values.any((v) => v.isEmpty)) {
      setState(() => _error = 'Vui lòng nhập đủ thông tin.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.action(values);
      if (mounted) Navigator.pop(context, true);
    } on AccountException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.message != null) ...[
              Text(widget.message!),
              const SizedBox(height: 12),
            ],
            for (var i = 0; i < widget.fields.length; i++)
              TextField(
                controller: _controllers[i],
                obscureText: true,
                decoration: InputDecoration(labelText: widget.fields[i]),
              ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: const TextStyle(color: AppColors.danger)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context, false),
          child: const Text('Huỷ'),
        ),
        TextButton(
          onPressed: _busy ? null : _confirm,
          style: widget.destructive
              ? TextButton.styleFrom(foregroundColor: AppColors.danger)
              : null,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
