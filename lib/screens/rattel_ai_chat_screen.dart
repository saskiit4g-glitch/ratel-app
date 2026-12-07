import 'package:flutter/material.dart';
import '../data/reciters_data.dart';
import '../models/surah_info.dart';
import '../services/app_settings_service.dart';
import '../services/rattel_assistant_service.dart';
import 'surah_chat_screen.dart';

class RattelAiChatScreen extends StatefulWidget {
  const RattelAiChatScreen({super.key});

  @override
  State<RattelAiChatScreen> createState() => _RattelAiChatScreenState();
}

class _RattelAiChatScreenState extends State<RattelAiChatScreen> {
  final TextEditingController _controller = TextEditingController();
  late final List<Map<String, dynamic>> _messages;

  final List<String> _suggestions = [
    'متى أذان المغرب اليوم؟',
    'ما أدعية العمرة؟',
    'سورة التين',
    'سيد الاستغفار',
    'قصة نبي الله يوسف',
    'أحكام التجويد والقلقلة',
  ];

  @override
  void initState() {
    super.initState();
    final last = AppSettingsService.lastActivityNotifier.value;
    final greeting = last != null
        ? 'أهلاً بك في مساعد رتّل! تذكير لطيف: آخر ما توقفت عنده كان ($last). تحب نكمل أم تسألني عن شيء؟'
        : 'أهلاً بك في مساعد رتّل الذكي! يعمل بدون إنترنت ويجيبك من القرآن والسيرة والمكتبة ومواقيت الصلاة.';
    _messages = [
      {'isUser': false, 'text': greeting, 'surah': null},
    ];
  }

  void _send(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _controller.clear();
    final reply = RattelAssistantService.answer(trimmed);
    setState(() {
      _messages.add({'isUser': true, 'text': trimmed, 'surah': null});
      _messages.add({'isUser': false, 'text': reply.text, 'surah': reply.linkedSurah});
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1F2C34) : const Color(0xFF075E54),
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            CircleAvatar(
              backgroundColor: Color(0xFF6C63FF),
              child: Icon(Icons.auto_awesome, color: Colors.white),
            ),
            SizedBox(width: 10),
            Text('مساعد رتّل الذكي', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            height: 54,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: _suggestions.length,
              itemBuilder: (context, idx) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ActionChip(
                  label: Text(_suggestions[idx]),
                  onPressed: () => _send(_suggestions[idx]),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, idx) {
                final m = _messages[idx];
                final isUser = m['isUser'] as bool;
                final surah = m['surah'] as SurahInfo?;
                return Align(
                  alignment: isUser ? Alignment.centerLeft : Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isUser
                          ? const Color(0xFF25D366)
                          : (isDark ? const Color(0xFF1F2C34) : Colors.grey.shade200),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m['text'] as String,
                          style: TextStyle(
                            fontSize: 17,
                            height: 1.6,
                            color: isUser ? Colors.white : (isDark ? Colors.white : Colors.black87),
                          ),
                        ),
                        if (surah != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF075E54), foregroundColor: Colors.white),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => SurahChatScreen(surah: surah, initialReciter: kReciters.first),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.menu_book),
                              label: Text('فتح سورة ${surah.name}'),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'اسأل مساعد رتّل (بدون إنترنت)...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                    onSubmitted: _send,
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  mini: true,
                  backgroundColor: const Color(0xFF25D366),
                  onPressed: () => _send(_controller.text),
                  child: const Icon(Icons.send, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
