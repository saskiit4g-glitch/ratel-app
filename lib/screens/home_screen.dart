import 'package:flutter/material.dart';
import '../data/reciters_data.dart';
import '../data/surahs_data.dart';
import '../models/surah_info.dart';
import '../services/app_settings_service.dart';
import '../widgets/surah_avatar.dart';
import 'communities_screen.dart';
import 'library_screen.dart';
import 'settings_screen.dart';
import 'statuses_screen.dart';
import 'surah_chat_screen.dart';
import 'talqeen_call_screen.dart';
import 'rattel_ai_chat_screen.dart';
import '../services/quran_api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  String _selectedReciterId = kReciters.first.id;
  String _searchQuery = '';

  ReciterInfo get _currentReciter =>
      kReciters.firstWhere((r) => r.id == _selectedReciterId, orElse: () => kReciters.first);

  void _showSurahQuickPopup(SurahInfo surah) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SurahAvatar(surah: surah, radius: 44),
              const SizedBox(height: 12),
              Text('سورة ${surah.name}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(
                'عدد الآيات: ${surah.ayahCount} • ${surah.hint}\nسورة عظيمة من كتاب الله تحمل معاني الإيمان والتدبر.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    iconSize: 32,
                    color: const Color(0xFF075E54),
                    tooltip: 'فتح المحادثة',
                    icon: const Icon(Icons.chat),
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SurahChatScreen(surah: surah, initialReciter: _currentReciter),
                        ),
                      );
                    },
                  ),
                  IconButton(
                    iconSize: 32,
                    color: const Color(0xFF25D366),
                    tooltip: 'مكالمة التلقين',
                    icon: const Icon(Icons.call),
                    onPressed: () async {
                      Navigator.pop(ctx);
                      if (!_currentReciter.supportsAyahByAyah) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('اختر العفاسي أو السديس أو المنشاوي للتلقين')),
                        );
                        return;
                      }
                      try {
                        final ayahs = await QuranApiService.fetchSurahAyahs(surah.number, _currentReciter);
                        if (mounted && ayahs.isNotEmpty) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TalqeenCallScreen(surah: surah, reciter: _currentReciter, ayahs: ayahs),
                            ),
                          );
                        }
                      } catch (_) {}
                    },
                  ),
                  IconButton(
                    iconSize: 32,
                    color: Colors.amber.shade800,
                    tooltip: 'معلومات السورة',
                    icon: const Icon(Icons.info_outline),
                    onPressed: () {
                      Navigator.pop(ctx);
                      showDialog(
                        context: context,
                        builder: (c2) => AlertDialog(
                          title: Text('تفسير ومعنى سورة ${surah.name}'),
                          content: Text(
                            'رقم السورة: ${surah.number}\nعدد الآيات: ${surah.ayahCount}\nالمقصد العام: ${surah.hint}\n\nنزلت هدايةً ورحمةً للعالمين، ويستحب تلاوتها بتدبر وخشوع.',
                            style: const TextStyle(fontSize: 17, height: 1.6),
                          ),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(c2), child: const Text('إغلاق')),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final filteredSurahs = kSurahs.where((s) {
      if (_searchQuery.isEmpty) return true;
      return s.name.contains(_searchQuery) || s.number.toString() == _searchQuery;
    }).toList();

    final pages = [
      Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'ابحث برقم السورة أو اسمها...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                filled: true,
                fillColor: isDark ? const Color(0xFF1F2C34) : Colors.grey.shade100,
              ),
              onChanged: (v) => setState(() => _searchQuery = v.trim()),
            ),
          ),
          Expanded(
            child: ValueListenableBuilder<Map<String, dynamic>?>(
              valueListenable: AppSettingsService.lastReadNotifier,
              builder: (_, lastRead, __) {
                final hasPinned = lastRead != null && _searchQuery.isEmpty;
                final totalCount = filteredSurahs.length + (hasPinned ? 1 : 0);

                return ListView.separated(
                  itemCount: totalCount,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    if (hasPinned && index == 0) {
                      final lastNum = lastRead['surah'] as int;
                      final lastAyah = lastRead['ayah'] as int;
                      final surah = kSurahs.firstWhere((s) => s.number == lastNum, orElse: () => kSurahs.first);
                      return ListTile(
                        tileColor: isDark ? const Color(0xFF182229) : const Color(0xFFE8F5E9),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        leading: const CircleAvatar(
                          radius: 26,
                          backgroundColor: Color(0xFF25D366),
                          child: Icon(Icons.push_pin, color: Colors.white, size: 28),
                        ),
                        title: const Text('كمّل من وين وقفت', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        subtitle: Text('سورة ${surah.name} • آية $lastAyah', style: const TextStyle(fontSize: 15)),
                        trailing: const Icon(Icons.play_arrow, color: Color(0xFF25D366), size: 32),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SurahChatScreen(surah: surah, initialReciter: _currentReciter, initialAyah: lastAyah),
                            ),
                          );
                        },
                      );
                    }

                    final surah = filteredSurahs[hasPinned ? index - 1 : index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      leading: GestureDetector(
                        onTap: () => _showSurahQuickPopup(surah),
                        child: SurahAvatar(surah: surah, radius: 26),
                      ),
                      title: Text('${surah.number}. سورة ${surah.name}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      subtitle: Text('عدد الآيات: ${surah.ayahCount} • ${surah.hint}', style: TextStyle(fontSize: 15, color: isDark ? Colors.white60 : Colors.black54)),
                      trailing: const Icon(Icons.volume_up, color: Color(0xFF25D366), size: 28),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SurahChatScreen(surah: surah, initialReciter: _currentReciter),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      const StatusesScreen(),
      const CommunitiesScreen(),
      const LibraryScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1F2C34) : const Color(0xFF075E54),
        foregroundColor: Colors.white,
        title: Text(isEn ? 'Rattel' : 'رتّل', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
        actions: [
          IconButton(
            tooltip: 'الأذان والإعدادات',
            icon: const Icon(Icons.mosque, size: 26),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(
                    selectedReciterId: _selectedReciterId,
                    onReciterChanged: (id) => setState(() => _selectedReciterId = id),
                  ),
                ),
              );
            },
          ),
          ValueListenableBuilder<bool>(
            valueListenable: AppSettingsService.darkModeNotifier,
            builder: (_, dark, __) => IconButton(
              icon: Icon(dark ? Icons.light_mode : Icons.dark_mode),
              onPressed: () => AppSettingsService.setDarkMode(!dark),
            ),
          ),
        ],
      ),
      body: pages[_currentIndex],
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              backgroundColor: const Color(0xFF6C63FF),
              tooltip: 'مساعد رتّل الذكي',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RattelAiChatScreen()),
                );
              },
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 30),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (idx) => setState(() => _currentIndex = idx),
        type: BottomNavigationBarType.fixed,
        backgroundColor: isDark ? const Color(0xFF1F2C34) : Colors.white,
        selectedItemColor: const Color(0xFF25D366),
        unselectedItemColor: isDark ? Colors.white60 : Colors.black54,
        selectedFontSize: 15,
        unselectedFontSize: 14,
        items: const [
          BottomNavigationBarItem(icon: const Icon(Icons.chat, size: 28), label: isEn ? 'Chats' : 'الدردشات'),
          BottomNavigationBarItem(icon: const Icon(Icons.amp_stories, size: 28), label: isEn ? 'Updates' : 'التحديثات'),
          BottomNavigationBarItem(icon: const Icon(Icons.groups, size: 28), label: isEn ? 'Communities' : 'المجتمعات'),
          BottomNavigationBarItem(icon: const Icon(Icons.menu_book, size: 28), label: isEn ? 'Library' : 'المكتبة'),
        ],
      ),
    );
  }
}
