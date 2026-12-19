import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/l10n/app_strings.dart';
import '../data/auth_repository.dart';

enum AuthMode { login, register, forgot }

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key, required this.mode});
  final AuthMode mode;

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late AuthMode _mode = widget.mode;
  bool _submitting = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) {
      return 'Email wajib diisi.';
    }
    if (!v.contains('@') || !v.contains('.')) {
      return 'Format email belum benar.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (_mode == AuthMode.forgot) {
      return null;
    }
    final v = value ?? '';
    if (v.isEmpty) {
      return 'Password wajib diisi.';
    }
    if (_mode == AuthMode.register && v.length < 8) {
      return 'Password minimal 8 karakter.';
    }
    return null;
  }

  String _translateAuth(String message) {
    final m = message.toLowerCase();
    if (m.contains('invalid login credentials')) {
      return 'Email atau password salah.';
    }
    if (m.contains('already registered')) {
      return 'Email ini sudah terdaftar. Silakan masuk.';
    }
    if (m.contains('rate limit')) {
      return 'Terlalu banyak percobaan. Tunggu beberapa menit lalu coba lagi.';
    }
    return message;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
      _info = null;
    });
    final repo = ref.read(authRepositoryProvider);
    try {
      switch (_mode) {
        case AuthMode.login:
          await repo.signIn(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
          if (mounted) {
            Navigator.of(context).pop();
          }
        case AuthMode.register:
          await repo.signUp(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
          if (mounted) {
            Navigator.of(context).pop();
          }
        case AuthMode.forgot:
          await repo.resetPassword(_emailController.text.trim());
          setState(
            () => _info = 'Tautan reset password terkirim ke email Anda. Buka inbox lalu ikuti petunjuknya.',
          );
      }
    } on AuthException catch (e) {
      setState(() => _error = _translateAuth(e.message));
    } catch (_) {
      setState(
        () => _error = 'Koneksi gagal. Periksa jaringan Anda lalu coba lagi.',
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  String get _title => switch (_mode) {
    AuthMode.login => AppStrings.loginLabel,
    AuthMode.register => AppStrings.registerLabel,
    AuthMode.forgot => 'Lupa password',
  };

  String get _subtitle => switch (_mode) {
    AuthMode.login => AppStrings.loginSub,
    AuthMode.register => AppStrings.registerSub,
    AuthMode.forgot => 'Kami kirim tautan reset ke email Anda.',
  };

  String get _submitLabel => switch (_mode) {
    AuthMode.login => AppStrings.loginLabel,
    AuthMode.register => AppStrings.registerLabel,
    AuthMode.forgot => 'Kirim tautan reset',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(_title, style: theme.textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(_subtitle, style: theme.textTheme.bodySmall),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    hintText: 'email@example.com',
                  ),
                  validator: _validateEmail,
                ),
                if (_mode != AuthMode.forgot) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    autofillHints: const [AutofillHints.password],
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      hintText: 'Minimal 8 karakter',
                    ),
                    validator: _validatePassword,
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 18,
                        color: theme.colorScheme.error,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _error!,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ),
                    ],
                  ),
                ],
                if (_info != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.check_circle_outline, size: 18),
                      const SizedBox(width: 6),
                      Expanded(child: Text(_info!)),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_submitLabel),
                ),
                const SizedBox(height: 8),
                if (_mode == AuthMode.login)
                  TextButton(
                    onPressed: _submitting
                        ? null
                        : () => setState(() => _mode = AuthMode.forgot),
                    child: const Text('Lupa password?'),
                  ),
                if (_mode == AuthMode.forgot)
                  TextButton(
                    onPressed: _submitting
                        ? null
                        : () => setState(() => _mode = AuthMode.login),
                    child: const Text('Kembali ke masuk'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
