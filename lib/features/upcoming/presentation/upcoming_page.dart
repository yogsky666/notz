import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/widgets/empty_state.dart';

class UpcomingPage extends StatelessWidget {
  const UpcomingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Upcoming',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              IconButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text(AppStrings.filterSoon)),
                ),
                icon: const Icon(Icons.filter_alt_outlined),
                tooltip: 'Filter tanggal',
              ),
            ],
          ),
          Text('7 hari ke depan', style: Theme.of(context).textTheme.bodySmall),
          const EmptyState(
            icon: Icons.event_outlined,
            title: 'Tidak ada tugas dalam 7 hari ke depan',
            description: 'Tambah tugas lewat tombol tambah, atau buka filter untuk melihat rentang tanggal lain.',
          ),
        ],
      ),
    );
  }
}
