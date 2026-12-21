import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_scope.dart';
import '../l10n/l10n.dart';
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
    final l10n = context.l10n;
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
            _register ? l10n.authRegisteredSnack : l10n.authSignedInSnack,
          ),
        ),
      );
    } on AccountException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _google() async {
    final l10n = context.l10n;
    final account = AppScope.of(context).account;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (!await account.signInWithGoogle()) return;
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.authGoogleSignedInSnack)),
      );
    } on AccountException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canUseGoogle = AppScope.of(context).account.canUseGoogle;
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(_register ? l10n.authCreateAccount : l10n.authSignIn),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l10n.authIntro,
              style: const TextStyle(color: AppColors.muted, height: 1.45),
            ),
            const SizedBox(height: 20),
            if (canUseGoogle) ...[
              OutlinedButton.icon(
                onPressed: _busy ? null : _google,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.text,
                  side: const BorderSide(color: AppColors.line, width: 1.5),
                ),
                icon: const GoogleLogo(size: 20),
                label: Text(l10n.authContinueWithGoogle),
              ),
              const SizedBox(height: 20),
              const _OrDivider(),
              const SizedBox(height: 20),
            ],
            if (_register) ...[
              TextFormField(
                controller: _name,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                maxLength: 100,
                decoration: InputDecoration(
                  labelText: l10n.authNameLabel,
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
              decoration: InputDecoration(labelText: l10n.authEmailLabel),
              validator: (v) {
                final email = v?.trim() ?? '';
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                  return l10n.authEmailInvalid;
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
                labelText: l10n.authPasswordLabel,
                helperText: _register ? l10n.authPasswordHelper : null,
                suffixIcon: IconButton(
                  tooltip: _showPassword
                      ? l10n.authHidePassword
                      : l10n.authShowPassword,
                  icon: Icon(
                    _showPassword ? LucideIcons.eyeOff : LucideIcons.eye,
                  ),
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                ),
              ),
              validator: (v) {
                final p = v ?? '';
                if (p.isEmpty) return l10n.authPasswordEmpty;
                if (_register && p.length < 8) {
                  return l10n.authPasswordTooShort;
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
                  : Text(_register ? l10n.authCreateAccount : l10n.authSignIn),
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
                _register ? l10n.authSwitchToSignIn : l10n.authSwitchToRegister,
              ),
            ),
            if (!_register)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l10n.authForgotPassword,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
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
    final l10n = context.l10n;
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
            child: Row(
              children: [
                const IconBadge(icon: LucideIcons.cloud),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.authBackupTitle,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        l10n.authBackupSubtitle,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(LucideIcons.chevronRight, color: AppColors.faint),
              ],
            ),
          );
        }

        final last = account.lastSyncAt;
        final status = account.isSyncing
            ? l10n.authSyncing
            : account.syncError ??
                  (last == null
                      ? l10n.authNotSynced
                      : l10n.authSyncedAt(
                          DateFormat(
                            AppLang.isEn ? 'HH:mm, MMM d' : 'HH:mm, dd/MM',
                            AppLang.code,
                          ).format(last),
                        ));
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
                            fontWeight: FontWeight.w600,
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
                    tooltip: l10n.authSyncNow,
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
                    child: Text(
                      user.hasPassword
                          ? l10n.authChangePassword
                          : l10n.authSetPassword,
                    ),
                  ),
                  TextButton(
                    onPressed: () => _logout(context, account),
                    child: Text(l10n.authSignOut),
                  ),
                  TextButton(
                    onPressed: () => _deleteAccount(context, account),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.danger,
                    ),
                    child: Text(l10n.authDeleteAccount),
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
    final l10n = context.l10n;
    await account.logout();
    messenger.showSnackBar(SnackBar(content: Text(l10n.authSignedOutSnack)));
  }

  Future<void> _changePassword(
    BuildContext context,
    AccountService account,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final hasPassword = account.user?.hasPassword ?? true;
    final l10n = context.l10n;
    final done = await showDialog<bool>(
      context: context,
      builder: (_) => hasPassword
          ? _PasswordDialog(
              title: l10n.authChangePassword,
              fields: [l10n.authCurrentPassword, l10n.authNewPassword],
              confirmLabel: l10n.authChangePassword,
              action: (v) => account.changePassword(current: v[0], next: v[1]),
            )
          : _PasswordDialog(
              title: l10n.authSetPassword,
              message: l10n.authSetPasswordMessage,
              fields: [l10n.authNewPassword],
              confirmLabel: l10n.authSetPassword,
              action: (v) => account.changePassword(next: v[0]),
            ),
    );
    if (done == true) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            hasPassword
                ? l10n.authPasswordChangedSnack
                : l10n.authPasswordSetSnack,
          ),
        ),
      );
    }
  }

  Future<void> _deleteAccount(
    BuildContext context,
    AccountService account,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final hasPassword = account.user?.hasPassword ?? true;
    final l10n = context.l10n;
    final done = await showDialog<bool>(
      context: context,
      builder: (_) => _PasswordDialog(
        title: l10n.authDeleteTitle,
        message: l10n.authDeleteMessage,
        fields: hasPassword ? [l10n.authDeleteConfirmField] : const [],
        confirmLabel: l10n.authDeleteAccount,
        destructive: true,
        action: (v) => hasPassword
            ? account.deleteAccount(password: v[0])
            : account.deleteAccount(),
      ),
    );
    if (done == true) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.authDeletedSnack)));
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
      setState(() => _error = context.l10n.authFillAllFields);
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
          child: Text(context.l10n.authCancel),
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

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            context.l10n.authOrUseEmail,
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

/// Logo chữ G bốn màu của Google, vẽ bằng code (không cần tệp ảnh).
class GoogleLogo extends StatelessWidget {
  final double size;

  const GoogleLogo({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: const CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  static const _blue = Color(0xFF4285F4);
  static const _green = Color(0xFF34A853);
  static const _yellow = Color(0xFFFBBC05);
  static const _red = Color(0xFFEA4335);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final stroke = s * 0.2;
    final center = Offset(s / 2, s / 2);
    final rect = Rect.fromCircle(center: center, radius: (s - stroke) / 2);
    double rad(double deg) => deg * math.pi / 180;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    // Góc tính theo chiều kim đồng hồ từ hướng 3 giờ; chừa khe ở góc trên phải.
    void arc(Color color, double from, double to) => canvas.drawArc(
      rect,
      rad(from),
      rad(to - from),
      false,
      paint..color = color,
    );
    arc(_blue, 0, 45);
    arc(_green, 45, 135);
    arc(_yellow, 135, 210);
    arc(_red, 210, 318);
    // Thanh ngang của chữ G.
    canvas.drawRect(
      Rect.fromLTRB(
        s / 2,
        s / 2 - stroke / 2,
        s - stroke * 0.05,
        s / 2 + stroke / 2,
      ),
      Paint()..color = _blue,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
