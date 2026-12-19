import 'package:flutter/material.dart';

import '../../../core/widgets/empty_state.dart';

class ListsPage extends StatelessWidget {
  const ListsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Text('Lists', style: Theme.of(context).textTheme.headlineMedium),
          Text(
            'Kategori mengelompokkan catatan Anda',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const EmptyState(
            icon: Icons.label_outline,
            title: 'Belum ada kategori',
            description: 'Buat kategori pertama, misalnya Kerja atau Pribadi, lewat tombol tambah di kanan bawah.',
          ),
        ],
      ),
    );
  }
}
