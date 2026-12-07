import 'package:flutter/material.dart';

class SurahInfo {
  final int number;
  final String name;
  final int ayahCount;
  final IconData icon;
  final Color color;
  final String hint;

  const SurahInfo({
    required this.number,
    required this.name,
    required this.ayahCount,
    required this.icon,
    required this.color,
    required this.hint,
  });

  String get assetImagePath {
    final padded = number.toString().padLeft(3, '0');
    return 'assets/surahs/$padded.webp';
  }
}

class ReciterInfo {
  final String id;
  final String name;
  final String? ayahEdition;
  final String mp3QuranSearchName;
  final String styleLabel;
  final Color badgeColor;

  const ReciterInfo({
    required this.id,
    required this.name,
    required this.ayahEdition,
    required this.mp3QuranSearchName,
    required this.styleLabel,
    required this.badgeColor,
  });

  bool get supportsAyahByAyah => ayahEdition != null;
}

class CityInfo {
  final String id;
  final String name;
  final double lat;
  final double lng;
  final String timezone;
  final String method;

  const CityInfo({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.timezone,
    this.method = 'umm_al_qura',
  });
}
