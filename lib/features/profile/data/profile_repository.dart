import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_providers.dart';

class Profile {
  const Profile({
    required this.id,
    required this.displayName,
    required this.phone,
    required this.occupation,
    required this.about,
    this.avatarPath,
  });

  final String id;
  final String displayName;
  final String phone;
  final String occupation;
  final String about;
  final String? avatarPath;

  factory Profile.fromMap(Map<String, dynamic> map) => Profile(
    id: map['id'] as String,
    displayName: (map['display_name'] as String?) ?? '',
    phone: (map['phone'] as String?) ?? '',
    occupation: (map['occupation'] as String?) ?? '',
    about: (map['about'] as String?) ?? '',
    avatarPath: map['avatar_path'] as String?,
  );
}

class ProfileRepository {
  ProfileRepository(this._client);
  final SupabaseClient _client;

  Future<Profile> fetchOrCreate(String userId) async {
    final existing = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (existing != null) return Profile.fromMap(existing);
    await _client.from('profiles').insert({'id': userId});
    final created = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();
    return Profile.fromMap(created);
  }

  Future<void> updateFields(String userId, Map<String, dynamic> fields) async {
    await _client.from('profiles').update(fields).eq('id', userId);
  }

  Future<String> uploadAvatar(String userId, XFile file) async {
    final bytes = await file.readAsBytes();
    final ext = file.name.contains('.')
        ? file.name.split('.').last.toLowerCase()
        : 'jpg';
    final contentType = switch (ext) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      'gif' => 'image/gif',
      _ => 'image/jpeg',
    };
    final path = '$userId/avatar.$ext';
    await _client.storage
        .from('avatars')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: contentType, upsert: true),
        );
    return path;
  }

  Future<String> signedUrl(String path) =>
      _client.storage.from('avatars').createSignedUrl(path, 3600);
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(supabaseClientProvider)),
);

final profileProvider = FutureProvider.family<Profile, String>(
  (ref, userId) => ref.watch(profileRepositoryProvider).fetchOrCreate(userId),
);

final avatarUrlProvider = FutureProvider.family<String?, String?>((
  ref,
  path,
) async {
  if (path == null) return null;
  return ref.watch(profileRepositoryProvider).signedUrl(path);
});
