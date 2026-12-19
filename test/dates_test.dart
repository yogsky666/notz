import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notz/core/utils/dates.dart';

void main() {
  group('dateKey', () {
    test('menulis format tahun bulan tanggal dengan dua digit', () {
      expect(dateKey(DateTime(2026, 12, 9)), '2026-12-09');
      expect(dateKey(DateTime(2026, 1, 3)), '2026-01-03');
    });
  });

  group('dateOnly', () {
    test('membuang jam dan menit', () {
      expect(dateOnly(DateTime(2026, 12, 19, 15, 45)), DateTime(2026, 12, 19));
    });
  });

  group('formatTimeOfDay dan timeToDb', () {
    test('format layar memakai dua digit', () {
      expect(formatTimeOfDay(const TimeOfDay(hour: 7, minute: 5)), '07:05');
    });

    test('format database menambah detik', () {
      expect(timeToDb(const TimeOfDay(hour: 18, minute: 30)), '18:30:00');
    });
  });
}
