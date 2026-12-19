import 'package:flutter/material.dart';

/// Token warna Notz. Pasangan teks/latar kategori diverifikasi dengan rumus
/// kontras WCAG untuk teks normal (syarat 4.5:1): violet 6.02, merah 5.92,
/// biru 6.16, kuning 4.84, hijau 4.79, pink 5.53.
class AppColors {
  const AppColors._();

  static const Color bg = Color(0xFFF4F4F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF1A1C1E);
  static const Color inkSoft = Color(0xFF5F6368);
  static const Color primary = Color(0xFF15803D);
  static const Color fab = Color(0xFF4ADE80);
  static const Color ringTrack = Color(0xFFDCFCE7);
  static const Color hairline = Color(0xFFE4E4E0);

  static const List<CategoryColor> categoryPalette = [
    CategoryColor('Violet', Color(0xFFF3E8FF), Color(0xFF6D28D9)),
    CategoryColor('Merah', Color(0xFFFEF2F2), Color(0xFFB91C1C)),
    CategoryColor('Biru', Color(0xFFEFF6FF), Color(0xFF1D4ED8)),
    CategoryColor('Kuning', Color(0xFFFFFBEB), Color(0xFFB45309)),
    CategoryColor('Hijau', Color(0xFFF0FDF4), Color(0xFF15803D)),
    CategoryColor('Pink', Color(0xFFFDF2F8), Color(0xFFBE185D)),
  ];

  static CategoryColor byKey(String key) {
    for (final color in categoryPalette) {
      if (color.name.toLowerCase() == key) {
        return color;
      }
    }
    return categoryPalette.first;
  }
}

class CategoryColor {
  const CategoryColor(this.name, this.background, this.text);
  final String name;
  final Color background;
  final Color text;
}
