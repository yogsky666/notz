import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/supabase/supabase_providers.dart';
import '../done/presentation/done_page.dart';
import '../lists/presentation/list_form_sheet.dart';
import '../notes/presentation/note_form_sheet.dart';
import '../lists/presentation/lists_page.dart';
import '../today/presentation/today_page.dart';
import '../upcoming/presentation/upcoming_page.dart';
import '../../core/notifications/notification_service.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _index = 0;

  bool _remindersPrompted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _prepareReminders());
  }

  Future<void> _prepareReminders() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) {
      return;
    }
    final service = ref.read(notificationServiceProvider);
    await service.syncForUser(userId);
    if (!mounted || _remindersPrompted) {
      return;
    }
    final exact = await service.canScheduleExact();
    if (exact || !mounted) {
      return;
    }
    _remindersPrompted = true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(AppStrings.reminderExactPermission),
        action: SnackBarAction(
          label: AppStrings.allowLabel,
          onPressed: () async {
            await service.requestExact();
            await service.syncForUser(userId);
          },
        ),
      ),
    );
  }

  void _onFab() {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sesi belum siap. Coba beberapa detik lagi.'),
        ),
      );
      return;
    }
    if (_index == 2) {
      showListFormSheet(context, userId: userId);
      return;
    }
    showNoteFormSheet(context, userId: userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [TodayPage(), UpcomingPage(), ListsPage(), DonePage()],
      ),
      floatingActionButton: _index == 3
          ? null
          : FloatingActionButton(
              onPressed: _onFab,
              tooltip: _index == 2 ? 'Buat kategori' : 'Buat catatan',
              child: const Icon(Icons.add),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today),
            label: AppStrings.navToday,
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: AppStrings.navUpcoming,
          ),
          NavigationDestination(
            icon: Icon(Icons.view_list_outlined),
            selectedIcon: Icon(Icons.view_list),
            label: AppStrings.navLists,
          ),
          NavigationDestination(
            icon: Icon(Icons.check_circle_outlined),
            selectedIcon: Icon(Icons.check_circle),
            label: AppStrings.navDone,
          ),
        ],
      ),
    );
  }
}
