import 'package:adhan/adhan.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../data/adhkar_data.dart';
import 'app_settings_service.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      tz.initializeTimeZones();
      final city = AppSettingsService.cityNotifier.value;
      tz.setLocalLocation(tz.getLocation(city.timezone));

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const settings = InitializationSettings(android: androidInit);
      await _plugin.initialize(settings);
      await requestPermissions();
    } catch (_) {}
  }

  static Future<bool> requestPermissions() async {
    try {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final notifOk = await androidPlugin?.requestNotificationsPermission() ?? true;
      await androidPlugin?.requestExactAlarmsPermission();
      return notifOk;
    } catch (_) {
      return false;
    }
  }

  static CalculationParameters _paramsForMethod(String method) {
    switch (method) {
      case 'kuwait':
        return CalculationMethod.kuwait.getParameters();
      case 'qatar':
        return CalculationMethod.qatar.getParameters();
      case 'dubai':
        return CalculationMethod.dubai.getParameters();
      case 'egyptian':
        return CalculationMethod.egyptian.getParameters();
      case 'turkey':
        return CalculationMethod.turkey.getParameters();
      case 'singapore':
        return CalculationMethod.singapore.getParameters();
      case 'north_america':
        return CalculationMethod.north_america.getParameters();
      case 'muslim_world_league':
        return CalculationMethod.muslim_world_league.getParameters();
      default:
        return CalculationMethod.umm_al_qura.getParameters();
    }
  }

  static PrayerTimes getPrayerTimesForDate(DateTime date) {
    final city = AppSettingsService.cityNotifier.value;
    final coords = Coordinates(city.lat, city.lng);
    final params = _paramsForMethod(city.method);
    return PrayerTimes(coords, DateComponents.from(date), params);
  }

  static PrayerTimes getTodayPrayerTimes() {
    return getPrayerTimesForDate(DateTime.now());
  }

  static Future<void> sendTestAdhanNotification() async {
    await requestPermissions();
    final voice = AppSettingsService.adhanVoiceNotifier.value;
    final now = DateTime.now().add(const Duration(seconds: 5));
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'adhan_channel_$voice',
        'تنبيهات الأذان',
        importance: Importance.max,
        priority: Priority.high,
        sound: RawResourceAndroidNotificationSound(voice),
        playSound: true,
      ),
    );
    await _plugin.zonedSchedule(
      999,
      'تجربة الأذان • رتّل',
      'الإشعار والأذان يعملان بنجاح على جهازك',
      tz.TZDateTime.from(now, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> rescheduleFromPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final adhanEnabled = prefs.getBool('adhan_enabled') ?? true;
    final randomAdhkarEnabled = prefs.getBool('random_adhkar') ?? true;
    await scheduleDailyPrayersAndAdhkar(
      adhanEnabled: adhanEnabled,
      randomAdhkarEnabled: randomAdhkarEnabled,
    );
  }

  static Future<void> scheduleDailyPrayersAndAdhkar({
    required bool adhanEnabled,
    required bool randomAdhkarEnabled,
  }) async {
    try {
      final city = AppSettingsService.cityNotifier.value;
      final voice = AppSettingsService.adhanVoiceNotifier.value;
      tz.setLocalLocation(tz.getLocation(city.timezone));
      await _plugin.cancelAll();

      if (adhanEnabled) {
        final now = DateTime.now();
        for (int dayOffset = 0; dayOffset < 7; dayOffset++) {
          final targetDate = now.add(Duration(days: dayOffset));
          final prayers = getPrayerTimesForDate(targetDate);
          final list = <int, MapEntry<String, DateTime>>{
            1: MapEntry('الفجر', prayers.fajr),
            2: MapEntry('الظهر', prayers.dhuhr),
            3: MapEntry('العصر', prayers.asr),
            4: MapEntry('المغرب', prayers.maghrib),
            5: MapEntry('العشاء', prayers.isha),
          };

          for (final entry in list.entries) {
            final time = entry.value.value;
            if (time.isAfter(now)) {
              final notifId = dayOffset * 10 + entry.key;
              final details = NotificationDetails(
                android: AndroidNotificationDetails(
                  'adhan_channel_$voice',
                  'تنبيهات الأذان',
                  importance: Importance.max,
                  priority: Priority.high,
                  sound: RawResourceAndroidNotificationSound(voice),
                  playSound: true,
                ),
              );
              try {
                await _plugin.zonedSchedule(
                  notifId,
                  'أذان ${entry.value.key} • ${city.name}',
                  'حان الآن موعد صلاة ${entry.value.key}',
                  tz.TZDateTime.from(time, tz.local),
                  details,
                  androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
                  uiLocalNotificationDateInterpretation:
                      UILocalNotificationDateInterpretation.absoluteTime,
                );
              } catch (_) {
                await _plugin.zonedSchedule(
                  notifId,
                  'أذان ${entry.value.key} • ${city.name}',
                  'حان الآن موعد صلاة ${entry.value.key}',
                  tz.TZDateTime.from(time, tz.local),
                  details,
                  androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
                  uiLocalNotificationDateInterpretation:
                      UILocalNotificationDateInterpretation.absoluteTime,
                );
              }
            }
          }
        }
      }

      if (randomAdhkarEnabled) {
        final now = DateTime.now();
        for (int h = 1; h <= 24; h++) {
          final dhikr = kRandomAdhkar[h % kRandomAdhkar.length];
          final scheduledTime = now.add(Duration(hours: h));
          await _plugin.zonedSchedule(
            200 + h,
            'اذكر الله يذكرك',
            dhikr,
            tz.TZDateTime.from(scheduledTime, tz.local),
            const NotificationDetails(
              android: AndroidNotificationDetails(
                'adhkar_channel',
                'الأذكار التلقائية',
                importance: Importance.defaultImportance,
                priority: Priority.defaultPriority,
              ),
            ),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
          );
        }
      }
    } catch (_) {}
  }
}
