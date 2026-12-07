import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/reciters_data.dart';
import '../services/app_settings_service.dart';
import '../services/notification_service.dart';
import 'city_selection_screen.dart';
import 'package:just_audio/just_audio.dart';

class SettingsScreen extends StatefulWidget {
  final String selectedReciterId;
  final ValueChanged<String> onReciterChanged;

  const SettingsScreen({
    super.key,
    required this.selectedReciterId,
    required this.onReciterChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AudioPlayer _adhanPreviewPlayer = AudioPlayer();
  bool _adhanEnabled = true;
  bool _randomAdhkarEnabled = true;

  @override
  void dispose() {
    _adhanPreviewPlayer.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _adhanEnabled = prefs.getBool('adhan_enabled') ?? true;
        _randomAdhkarEnabled = prefs.getBool('random_adhkar') ?? true;
      });
    }
  }

  Future<void> _updateNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('adhan_enabled', _adhanEnabled);
    await prefs.setBool('random_adhkar', _randomAdhkarEnabled);
    await NotificationService.scheduleDailyPrayersAndAdhkar(
      adhanEnabled: _adhanEnabled,
      randomAdhkarEnabled: _randomAdhkarEnabled,
    );
  }

  String _fmt(DateTime dt) {
    final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final m = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'م' : 'ص';
    return '$h:$m $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF075E54),
        foregroundColor: Colors.white,
        title: const Text('الأذان والإعدادات', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ValueListenableBuilder(
        valueListenable: AppSettingsService.cityNotifier,
        builder: (_, city, __) {
          final prayers = NotificationService.getTodayPrayerTimes();
          return ListView(
            padding: const EdgeInsets.all(14),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text('مواقيت الصلاة • ${city.name}', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Color(0xFF075E54))),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const CitySelectionScreen(isFirstLaunch: false)));
                            },
                            icon: const Icon(Icons.location_on),
                            label: const Text('تغيير المدينة', style: TextStyle(fontSize: 16)),
                          ),
                        ],
                      ),
                      const Divider(),
                      _prayerRow('الفجر', _fmt(prayers.fajr)),
                      _prayerRow('الظهر', _fmt(prayers.dhuhr)),
                      _prayerRow('العصر', _fmt(prayers.asr)),
                      _prayerRow('المغرب', _fmt(prayers.maghrib)),
                      _prayerRow('العشاء', _fmt(prayers.isha)),
                      const SizedBox(height: 10),
                      ValueListenableBuilder<String>(
                        valueListenable: AppSettingsService.adhanVoiceNotifier,
                        builder: (_, voice, __) => DropdownButtonFormField<String>(
                          value: voice,
                          decoration: const InputDecoration(
                            labelText: 'صوت المؤذن المفضل',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'adhan_makkah', child: Text('أذان الحرم المكي')),
                            DropdownMenuItem(value: 'adhan_madinah', child: Text('أذان المسجد النبوي (المدينة)')),
                            DropdownMenuItem(value: 'adhan_kuwait', child: Text('أذان مشاري العفاسي / الكويت')),
                          ],
                          onChanged: (v) async {
                            if (v != null) {
                              await AppSettingsService.setAdhanVoice(v);
                              await _updateNotifications();
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final v = AppSettingsService.adhanVoiceNotifier.value;
                            final url = v == 'adhan_madinah'
                                ? 'https://www.islamcan.com/audio/adhan/azan2.mp3'
                                : (v == 'adhan_kuwait'
                                    ? 'https://www.islamcan.com/audio/adhan/azan1.mp3'
                                    : 'https://www.islamcan.com/audio/adhan/azan5.mp3');
                            try {
                              await _adhanPreviewPlayer.setUrl(url);
                              await _adhanPreviewPlayer.play();
                            } catch (_) {}
                          },
                          icon: const Icon(Icons.volume_up),
                          label: const Text('استماع لصوت الأذان المختار الآن'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366), foregroundColor: Colors.white),
                          onPressed: () async {
                            await NotificationService.sendTestAdhanNotification();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('سيصل إشعار أذان تجريبي خلال 5 ثوانٍ')),
                              );
                            }
                          },
                          icon: const Icon(Icons.notifications_active),
                          label: const Text('تجربة صوت وإشعار الأذان الآن (بعد 5 ثوانٍ)'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                title: const Text('تفعيل أذان الحرم المكي تلقائياً', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                subtitle: const Text('تنبيه بالصوت عند كل صلاة'),
                value: _adhanEnabled,
                activeColor: const Color(0xFF25D366),
                onChanged: (v) {
                  setState(() => _adhanEnabled = v);
                  _updateNotifications();
                },
              ),
              SwitchListTile(
                title: const Text('الأذكار الصوتية الساعية', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                subtitle: const Text('تذكير متجدد كل ساعة'),
                value: _randomAdhkarEnabled,
                activeColor: const Color(0xFF25D366),
                onChanged: (v) {
                  setState(() => _randomAdhkarEnabled = v);
                  _updateNotifications();
                },
              ),
              ValueListenableBuilder<bool>(
                valueListenable: AppSettingsService.darkModeNotifier,
                builder: (_, isDark, __) => SwitchListTile(
                  title: const Text('الوضع الداكن (مثل واتساب)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  value: isDark,
                  activeColor: const Color(0xFF25D366),
                  onChanged: (v) => AppSettingsService.setDarkMode(v),
                ),
              ),
              ValueListenableBuilder<Locale?>(
                valueListenable: AppSettingsService.localeNotifier,
                builder: (_, loc, __) => ListTile(
                  leading: const Icon(Icons.language),
                  title: const Text('لغة التطبيق (App Language)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  trailing: DropdownButton<String>(
                    value: loc?.languageCode ?? 'auto',
                    items: const [
                      DropdownMenuItem(value: 'auto', child: Text('تلقائي (حسب الجهاز)')),
                      DropdownMenuItem(value: 'ar', child: Text('العربية')),
                      DropdownMenuItem(value: 'en', child: Text('English')),
                    ],
                    onChanged: (v) => AppSettingsService.setLanguage(v == 'auto' ? null : v),
                  ),
                ),
              ),
              const Divider(),
              ValueListenableBuilder<double>(
                valueListenable: AppSettingsService.fontSizeNotifier,
                builder: (_, fontSize, __) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('حجم خط الآيات: ${fontSize.toInt()}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Slider(
                      min: 18,
                      max: 36,
                      divisions: 6,
                      value: fontSize,
                      activeColor: const Color(0xFF25D366),
                      onChanged: (v) => AppSettingsService.setFontSize(v),
                    ),
                  ],
                ),
              ),
              const Divider(),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('القارئ الافتراضي:', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Color(0xFF075E54))),
              ),
              for (final r in kReciters)
                RadioListTile<String>(
                  title: Text('${r.name} (${r.styleLabel})', style: const TextStyle(fontSize: 18)),
                  value: r.id,
                  groupValue: widget.selectedReciterId,
                  activeColor: const Color(0xFF25D366),
                  onChanged: (val) {
                    if (val != null) widget.onReciterChanged(val);
                  },
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _prayerRow(String name, String time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          Text(time, style: const TextStyle(fontSize: 17, color: Color(0xFF075E54))),
        ],
      ),
    );
  }
}
