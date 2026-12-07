import 'package:flutter/material.dart';
import '../models/surah_info.dart';

class SurahAvatar extends StatelessWidget {
  final SurahInfo surah;
  final double radius;

  const SurahAvatar({
    super.key,
    required this.surah,
    this.radius = 26,
  });

  @override
  Widget build(BuildContext context) {
    final size = radius * 2;
    return ClipOval(
      child: Image.asset(
        surah.assetImagePath,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return CircleAvatar(
            radius: radius,
            backgroundColor: surah.color,
            child: Icon(
              surah.icon,
              color: Colors.white,
              size: radius * 1.05,
            ),
          );
        },
      ),
    );
  }
}
