import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/surah_info.dart';

class AyahAudio {
  final int numberInSurah;
  final String text;
  final String? audioUrl;

  AyahAudio({
    required this.numberInSurah,
    required this.text,
    required this.audioUrl,
  });

  Map<String, dynamic> toJson() => {
        'numberInSurah': numberInSurah,
        'text': text,
        'audioUrl': audioUrl,
      };

  factory AyahAudio.fromJson(Map<String, dynamic> j) => AyahAudio(
        numberInSurah: j['numberInSurah'] as int,
        text: j['text'] as String,
        audioUrl: j['audioUrl'] as String?,
      );
}

class QuranApiService {
  static String _forceHttps(String url) {
    if (url.startsWith('http://')) {
      return url.replaceFirst('http://', 'https://');
    }
    return url;
  }

  static Future<List<AyahAudio>> fetchSurahAyahs(
    int surahNumber,
    ReciterInfo reciter,
  ) async {
    final edition = reciter.ayahEdition ?? 'quran-uthmani';
    final cacheKey = 'surah_${surahNumber}_$edition';
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(cacheKey);
    if (cached != null) {
      final list = jsonDecode(cached) as List<dynamic>;
      return list.map((e) => AyahAudio.fromJson(e as Map<String, dynamic>)).toList();
    }

    final uri = Uri.parse('https://api.alquran.cloud/v1/surah/$surahNumber/$edition');
    final response = await http.get(uri).timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw Exception('تعذر تحميل السورة، تأكد من اتصال الإنترنت');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final ayahs = (data['data']['ayahs'] as List<dynamic>);
    final result = ayahs.map((a) {
      final rawAudio = a['audio'] as String?;
      return AyahAudio(
        numberInSurah: a['numberInSurah'] as int,
        text: a['text'] as String,
        audioUrl: (reciter.supportsAyahByAyah && rawAudio != null) ? _forceHttps(rawAudio) : null,
      );
    }).toList();

    await prefs.setString(
      cacheKey,
      jsonEncode(result.map((e) => e.toJson()).toList()),
    );
    return result;
  }

  static Future<String> resolveFullSurahAudioUrl(
    int surahNumber,
    ReciterInfo reciter,
  ) async {
    final padded = surahNumber.toString().padLeft(3, '0');
    try {
      final prefs = await SharedPreferences.getInstance();
      String? body = prefs.getString('mp3quran_reciters_cache');
      final cacheTime = prefs.getInt('mp3quran_reciters_cache_time') ?? 0;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final expired = (nowMs - cacheTime) > const Duration(days: 7).inMilliseconds;

      if (body == null || expired) {
        final uri = Uri.parse('https://mp3quran.net/api/v3/reciters?language=ar');
        final response = await http.get(uri).timeout(const Duration(seconds: 8));
        if (response.statusCode == 200) {
          body = response.body;
          await prefs.setString('mp3quran_reciters_cache', body);
          await prefs.setInt('mp3quran_reciters_cache_time', nowMs);
        }
      }

      if (body != null) {
        final json = jsonDecode(body) as Map<String, dynamic>;
        final reciters = json['reciters'] as List<dynamic>? ?? [];
        for (final r in reciters) {
          final name = (r['name'] ?? '').toString();
          if (name.contains(reciter.mp3QuranSearchName)) {
            final moshafList = r['moshaf'] as List<dynamic>?;
            final moshaf = (moshafList != null && moshafList.isNotEmpty) ? moshafList.first : null;
            if (moshaf != null && moshaf['server'] != null) {
              var server = _forceHttps(moshaf['server'].toString());
              if (!server.endsWith('/')) server = '$server/';
              return '$server$padded.mp3';
            }
          }
        }
      }
    } catch (_) {}

    final fallbackEdition = reciter.ayahEdition ?? 'ar.alafasy';
    return 'https://cdn.islamic.network/quran/audio-surah/128/$fallbackEdition/$surahNumber.mp3';
  }

  static Future<File> _localAudioFile(int surahNumber, ReciterInfo reciter) async {
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}/audio/${reciter.id}');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    return File('${folder.path}/$surahNumber.mp3');
  }

  static Future<String?> getLocalAudioPathIfExists(int surahNumber, ReciterInfo reciter) async {
    final file = await _localAudioFile(surahNumber, reciter);
    if (await file.exists() && await file.length() > 1000) {
      return file.path;
    }
    return null;
  }

  static Future<File> downloadSurahOffline(int surahNumber, ReciterInfo reciter) async {
    final url = await resolveFullSurahAudioUrl(surahNumber, reciter);
    final res = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 60));
    if (res.statusCode != 200 || res.bodyBytes.length < 1000) {
      throw Exception('تعذر تنزيل السورة');
    }
    final file = await _localAudioFile(surahNumber, reciter);
    await file.writeAsBytes(res.bodyBytes);
    return file;
  }
}
