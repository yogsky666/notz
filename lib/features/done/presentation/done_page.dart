import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/widgets/empty_state.dart';

class DonePage extends StatelessWidget {
  const DonePage({super.key});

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
                  'Done',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              TextButton.icon(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text(AppStrings.reportSoon)),
                ),
                icon: const Icon(Icons.summarize_outlined),
                label: const Text('Report'),
              ),
            ],
          ),
          Text(
            'Riwayat tugas selesai dan terlewat',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const EmptyState(
            icon: Icons.history,
            title: 'Riwayat masih kosong',
            description: 'Setelah ada tugas yang selesai atau terlewat, semuanya tercatat di sini beserta filter rentang tanggal dan status.',
          ),
        ],
      ),
    );
  }
}
