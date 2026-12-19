import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/progress_ring.dart';
import '../../profile/presentation/profile_page.dart';

class TodayPage extends ConsumerWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateLabel = DateFormat('EEE, d MMM, y', 'id').format(DateTime.now());
    final userId = ref.watch(currentUserIdProvider);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  dateLabel,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              const ProgressRing(value: 0),
              IconButton(
                onPressed: () {
                  if (userId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Sesi belum siap. Coba beberapa detik lagi.',
                        ),
                      ),
                    );
                    return;
                  }
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProfilePage(userId: userId),
                    ),
                  );
                },
                icon: const Icon(Icons.person_outline),
                tooltip: 'Profil',
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Belum selesai', style: Theme.of(context).textTheme.titleMedium),
          const EmptyState(
            icon: Icons.check_box_outlined,
            title: 'Belum ada tugas untuk hari ini',
            description: 'Tugas berjatuh tempo hari ini muncul di sini. Tambah tugas pertama lewat tombol tambah di kanan bawah.',
          ),
          const SizedBox(height: 8),
          Text(
            'Selesai hari ini',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const EmptyState(
            icon: Icons.task_alt_outlined,
            title: 'Belum ada yang diselesaikan',
            description:
                'Tugas yang Anda centang hari ini akan tercatat di bagian ini.',
          ),
        ],
      ),
    );
  }
}
