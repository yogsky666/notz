import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../features/notes/data/note_model.dart';
import '../supabase/supabase_providers.dart';
import '../utils/dates.dart';

class NotificationService {
  NotificationService(this._client);
  final SupabaseClient _client;

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static Future<void> init() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      ),
    );
    await _setupTimezone();
    await _requestPermissions();
    _ready = true;
  }

  static Future<void> _setupTimezone() async {
    tzdata.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
      return;
    } catch (e) {
      debugPrint(
        'Zona waktu perangkat tidak terbaca, memakai offset tetap: $e',
      );
    }
    try {
      tz.setLocalLocation(tz.getLocation(_fixedOffsetZoneName()));
    } catch (e) {
      debugPrint('Zona offset tetap tidak tersedia: $e');
    }
  }

  static String _fixedOffsetZoneName() {
    final hours = DateTime.now().timeZoneOffset.inHours;
    if (hours == 0) {
      return 'UTC';
    }
    return hours > 0 ? 'Etc/GMT-$hours' : 'Etc/GMT+${-hours}';
  }

  static Future<void> _requestPermissions() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      await android.requestNotificationsPermission();
      return;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);
  }

  Future<bool> canScheduleExact() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) {
      return true;
    }
    return (await android.canScheduleExactNotifications()) == true;
  }

  Future<void> requestExact() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.requestExactAlarmsPermission();
  }

  int _idFor(String noteId) =>
      int.parse(noteId.replaceAll('-', '').substring(0, 7), radix: 16);

  DateTime _when(Note note) {
    final base = dateOnly(note.dueDate);
    final time = note.dueTime;
    if (time == null) {
      return base.add(const Duration(hours: 8));
    }
    return base.add(Duration(hours: time.hour, minutes: time.minute));
  }

  Future<void> syncForUser(String userId) async {
    if (!_ready) {
      return;
    }
    await _plugin.cancelAll();
    final rows = await _client
        .from('notes')
        .select('*, lists(title, color_key)')
        .eq('user_id', userId)
        .filter('completed_at', 'is', null)
        .gte('due_date', dateKey(dateOnly(DateTime.now())));
    for (final row in rows) {
      await _schedule(Note.fromMap(row));
    }
  }

  Future<void> _schedule(Note note) async {
    final when = _when(note);
    if (!when.isAfter(DateTime.now())) {
      return;
    }
    final mode = await canScheduleExact()
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'notz_reminders',
        'Pengingat tugas',
        channelDescription: 'Notifikasi pengingat jadwal tugas Anda.',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    await _plugin.zonedSchedule(
      id: _idFor(note.id),
      title: 'Notz: ${note.title}',
      body: note.listTitle ?? 'Tugas terjadwal hari ini',
      scheduledDate: tz.TZDateTime.from(when, tz.local),
      notificationDetails: details,
      androidScheduleMode: mode,
    );
  }
}

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(ref.watch(supabaseClientProvider)),
);
