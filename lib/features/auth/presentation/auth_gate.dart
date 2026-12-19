import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../core/widgets/state_views.dart';
import '../../shell/app_shell.dart';
import 'auth_entry_page.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateChangesProvider);
    return authState.when(
      loading: () =>
          const Scaffold(body: AppLoading(message: AppStrings.checkingSession)),
      error: (e, _) => const Scaffold(
        body: AppError(
          message: 'Status masuk gagal diperiksa. Buka ulang aplikasi untuk mencoba lagi.',
        ),
      ),
      data: (state) {
        final session =
            state.session ??
            ref.read(supabaseClientProvider).auth.currentSession;
        return session == null ? const AuthEntryPage() : const AppShell();
      },
    );
  }
}
