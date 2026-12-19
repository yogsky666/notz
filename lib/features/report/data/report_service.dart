import 'dart:io';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'csv_download.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../../../core/utils/dates.dart';
import '../../notes/data/note_filter.dart';
import '../../notes/data/note_model.dart';

class ReportService {
  ReportService(this._client);
  final SupabaseClient _client;

  Future<List<Note>> fetchRows(String userId, FilterSpec filter) async {
    var query = _client
        .from('notes')
        .select('*, lists(title, color_key)')
        .eq('user_id', userId);
    if (filter.from != null) {
      query = query.gte('due_date', dateKey(filter.from!));
    }
    if (filter.to != null) {
      query = query.lte('due_date', dateKey(filter.to!));
    }
    final rows = await query
        .order('due_date')
        .order('due_time', nullsFirst: true);
    return rows.map(Note.fromMap).where(filter.matches).toList();
  }

  String buildCsv(List<Note> notes) {
    final buffer = StringBuffer('\uFEFF');
    buffer.writeln(
      [
        'tanggal',
        'waktu',
        'judul',
        'kategori',
        'status',
        'waktu_selesai',
        'catatan',
      ].map(_escape).join(','),
    );
    for (final note in notes) {
      final row = [
        dateKey(note.dueDate),
        note.dueTime == null ? '' : formatTimeOfDay(note.dueTime!),
        note.title,
        note.listTitle ?? '',
        note.isDone ? 'Selesai' : 'Tidak Selesai',
        note.completedAt == null ? '' : _formatTimestamp(note.completedAt!),
        note.detail,
      ];
      buffer.writeln(row.map(_escape).join(','));
    }
    return buffer.toString();
  }

  String _formatTimestamp(DateTime value) {
    final local = value.toLocal();
    final time =
        '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
    return '${dateKey(local)} $time';
  }

  String _escape(String value) {
    final needsQuote =
        value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuote) {
      return value;
    }
    return '"${value.replaceAll('"', '""')}"';
  }

  String fileName(FilterSpec filter) {
    final from = filter.from == null ? 'semua' : dateKey(filter.from!);
    final to = filter.to == null ? 'semua' : dateKey(filter.to!);
    final status = switch (filter.status) {
      StatusFilter.semua => 'semua-status',
      StatusFilter.selesai => 'selesai',
      StatusFilter.tidakSelesai => 'tidak-selesai',
    };
    return 'notz-report_${from}_sampai_${to}_$status.csv';
  }

  Future<File> exportFile(List<Note> notes, FilterSpec filter) async {
    final csv = buildCsv(notes);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${fileName(filter)}');
    await file.writeAsString(csv, flush: true);
    return file;
  }

  Future<void> exportAndDeliver(List<Note> notes, FilterSpec filter) async {
    final csv = buildCsv(notes);
    final name = fileName(filter);
    if (kIsWeb) {
      downloadCsvBytes(name, utf8.encode(csv));
      return;
    }
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$name');
    await file.writeAsString(csv, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'Report Notz',
        text: 'Report catatan Notz.',
      ),
    );
  }
}

final reportServiceProvider = Provider<ReportService>(
  (ref) => ReportService(ref.watch(supabaseClientProvider)),
);
