import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/data/auth_repository.dart';
import '../data/profile_repository.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key, required this.userId});
  final String userId;

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _occupation;
  late final TextEditingController _about;
  bool _editing = false;
  bool _saving = false;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    _phone = TextEditingController();
    _occupation = TextEditingController();
    _about = TextEditingController();
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _occupation.dispose();
    _about.dispose();
    super.dispose();
  }

  void _startEdit(Profile profile) {
    _name.text = profile.displayName;
    _phone.text = profile.phone;
    _occupation.text = profile.occupation;
    _about.text = profile.about;
    setState(() => _editing = true);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      await ref.read(profileRepositoryProvider).updateFields(widget.userId, {
        'display_name': _name.text.trim(),
        'phone': _phone.text.trim(),
        'occupation': _occupation.text.trim(),
        'about': _about.text.trim(),
      });
      ref.invalidate(profileProvider(widget.userId));
      setState(() => _editing = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text(AppStrings.profileSaved)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Gagal menyimpan profil. Periksa koneksi lalu coba lagi.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    if (file == null) return;
    setState(() => _uploading = true);
    try {
      final repo = ref.read(profileRepositoryProvider);
      final path = await repo.uploadAvatar(widget.userId, file);
      await repo.updateFields(widget.userId, {'avatar_path': path});
      ref.invalidate(profileProvider(widget.userId));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Gagal mengunggah foto. Periksa koneksi lalu coba lagi.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari Notz?'),
        content: const Text('Catatan Anda tetap aman di akun ini.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await ref.read(authRepositoryProvider).signOut();
    if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Widget _row(
    BuildContext context,
    String label,
    String? value, {
    String? note,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 2),
          Text(value ?? 'Belum diisi'),
          if (note != null)
            Text(note, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, Profile profile) {
    final email =
        ref.watch(supabaseClientProvider).auth.currentUser?.email ?? '';
    final avatarUrl = ref
        .watch(avatarUrlProvider(profile.avatarPath))
        .maybeWhen(data: (url) => url, orElse: () => null);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundImage: avatarUrl == null
                      ? null
                      : NetworkImage(avatarUrl),
                  child: avatarUrl == null
                      ? const Icon(Icons.person, size: 40)
                      : null,
                ),
                if (_uploading)
                  const Positioned.fill(
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: _uploading ? null : _pickAvatar,
              icon: const Icon(Icons.photo_camera_outlined, size: 18),
              label: const Text('Ganti foto'),
            ),
          ),
          const SizedBox(height: 16),
          if (!_editing) ...[
            _row(
              context,
              'Nama',
              profile.displayName.isEmpty ? null : profile.displayName,
            ),
            _row(
              context,
              'Email',
              email.isEmpty ? null : email,
              note:
                  'Email mengikuti akun masuk dan tidak dapat diubah di sini.',
            ),
            _row(
              context,
              'No. telp',
              profile.phone.isEmpty ? null : profile.phone,
            ),
            _row(
              context,
              'Pekerjaan',
              profile.occupation.isEmpty ? null : profile.occupation,
            ),
            _row(
              context,
              'About',
              profile.about.isEmpty ? null : profile.about,
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: () => _startEdit(profile),
              child: const Text('Ubah profil'),
            ),
          ] else ...[
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _name,
                    decoration: const InputDecoration(labelText: 'Nama'),
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? 'Nama wajib diisi.' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: email,
                    enabled: false,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      helperText: 'Email mengikuti akun masuk.',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'No. telp',
                      hintText: '08xxxxxxxxxx',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _occupation,
                    decoration: const InputDecoration(
                      labelText: 'Pekerjaan',
                      hintText: 'Misalnya teknisi lapangan',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _about,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'About',
                      hintText: 'Ceritakan singkat pekerjaan atau kebiasaan kerja Anda',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving
                        ? null
                        : () => setState(() => _editing = false),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Simpan'),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              showDialog<void>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Hapus akun'),
                  content: const Text(
                    'Untuk menghapus akun dan seluruh data Anda, silakan kirim email ke [yogaarbi0402@gmail.com] dengan subjek "Hapus Akun Notz". Kami akan memproses permintaan dalam 30 hari.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Tutup'),
                    ),
                  ],
                ),
              );
            },
            icon: const Icon(Icons.delete_outline, size: 18),
            label: const Text('Hapus akun'),
          ),
          const SizedBox(height: 24),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              showDialog<void>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Hapus akun'),
                  content: const Text(
                    'Untuk menghapus akun dan seluruh data Anda, silakan kirim email ke [EMAIL_ANDA] dengan subjek "Hapus Akun Notz". Kami akan memproses permintaan dalam 30 hari.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Tutup'),
                    ),
                  ],
                ),
              );
            },
            icon: const Icon(Icons.delete_outline, size: 18),
            label: const Text('Hapus akun'),
          ),
          OutlinedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout, size: 18),
            label: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider(widget.userId));
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: profileAsync.when(
        loading: () => const AppLoading(message: AppStrings.loadingProfile),
        error: (e, _) => AppError(
          message: 'Profil gagal dimuat. Detail teknis: $e',
          onRetry: () => ref.invalidate(profileProvider(widget.userId)),
        ),
        data: (profile) => _buildBody(context, profile),
      ),
    );
  }
}
