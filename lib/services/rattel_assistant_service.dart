import '../data/library_books_data.dart';
import '../data/surahs_data.dart';
import '../models/surah_info.dart';
import 'app_settings_service.dart';
import 'notification_service.dart';

class AssistantReply {
  final String text;
  final SurahInfo? linkedSurah;

  const AssistantReply({required this.text, this.linkedSurah});
}

class RattelAssistantService {
  static String _normalizeArabic(String input) {
    var s = input.replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '');
    s = s.replaceAll('أ', 'ا').replaceAll('إ', 'ا').replaceAll('آ', 'ا');
    s = s.replaceAll('ة', 'ه').replaceAll('ى', 'ي');
    return s.trim().toLowerCase();
  }

  static String _fmt(DateTime dt) {
    final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final m = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'مساءً' : 'صباحاً';
    return '$h:$m $period';
  }

  static AssistantReply answer(String query) {
    final q = _normalizeArabic(query);
    if (q.isEmpty) {
      return const AssistantReply(text: 'اكتب سؤالك عن القرآن أو الأذكار أو مواقيت الصلاة أو العمرة.');
    }

    // 1. مواقيت الصلاة والأذان
    if (q.contains('صلاه') || q.contains('اذان') || q.contains('مواقيت') ||
        q.contains('فجر') || q.contains('ظهر') || q.contains('عصر') ||
        q.contains('مغرب') || q.contains('عشاء')) {
      final city = AppSettingsService.cityNotifier.value;
      final p = NotificationService.getTodayPrayerTimes();
      return AssistantReply(
        text: 'مواقيت الصلاة اليوم في ${city.name}:\n'
            '• الفجر: ${_fmt(p.fajr)}\n'
            '• الظهر: ${_fmt(p.dhuhr)}\n'
            '• العصر: ${_fmt(p.asr)}\n'
            '• المغرب: ${_fmt(p.maghrib)}\n'
            '• العشاء: ${_fmt(p.isha)}',
      );
    }

    // 2. البحث في السور الـ 114
    for (final s in kSurahs) {
      final normName = _normalizeArabic(s.name);
      if (q.contains(normName) || q == '${s.number}') {
        return AssistantReply(
          text: 'سورة ${s.name} (رقم ${s.number}):\n'
              '• عدد الآيات: ${s.ayahCount} آية\n'
              '• المقصد والوصف: ${s.hint}\n\n'
              'يمكنك فتحها والاستماع لها أو بدء مكالمة التلقين من الزر بالأسفل.',
          linkedSurah: s,
        );
      }
    }

    // 3. البحث الذكي في المكتبة (12 كتاباً وقسماً)
    int bestScore = 0;
    BookSection? bestSection;
    LibraryBook? bestBook;
    final words = q.split(RegExp(r'\s+')).where((w) => w.length >= 2).toList();

    for (final book in kLibraryBooks) {
      final bText = _normalizeArabic('${book.title} ${book.subtitle}');
      for (final sec in book.sections) {
        final sText = _normalizeArabic('${sec.heading} ${sec.body}');
        int score = 0;
        for (final w in words) {
          if (bText.contains(w)) score += 3;
          if (_normalizeArabic(sec.heading).contains(w)) score += 4;
          if (sText.contains(w)) score += 2;
        }
        if (score > bestScore) {
          bestScore = score;
          bestSection = sec;
          bestBook = book;
        }
      }
    }

    if (bestSection != null && bestBook != null && bestScore > 0) {
      var reply = '${bestBook.title} — ${bestSection.heading}:\n\n${bestSection.body}';
      if (bestSection.israiliyyatNote != null) {
        reply += '\n\n${bestSection.israiliyyatNote}';
      }
      return AssistantReply(text: reply);
    }

    return const AssistantReply(
      text: 'لم أجد تطابقاً مباشراً في مكتبة التطبيق. جرّب سؤالي عن:\n'
          '• مواقيت الصلاة اليوم\n'
          '• أي سورة (مثل: سورة التين، الكهف، البقرة)\n'
          '• أدعية العمرة أو يوم عرفة أو سيد الاستغفار\n'
          '• السيرة النبوية أو قصص الأنبياء أو أحكام التجويد',
    );
  }
}
