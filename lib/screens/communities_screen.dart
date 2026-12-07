import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

class CommunitiesScreen extends StatefulWidget {
  const CommunitiesScreen({super.key});

  @override
  State<CommunitiesScreen> createState() => _CommunitiesScreenState();
}

class _CommunitiesScreenState extends State<CommunitiesScreen> {
  final List<Map<String, String>> _circles = [
    {'name': 'حلقة الوالدة والعائلة (سورة التين والملك)', 'teacher': 'المعلم: سامي', 'link': 'https://meet.jit.si/rattel-family-circle'},
    {'name': 'حلقة تصحيح الفاتحة والقاعدة النورانية', 'teacher': 'حلقة مفتوحة', 'link': 'https://meet.jit.si/rattel-fatiha-nooraniah'},
  ];

  void _createNewCircle() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إنشاء حلقة تحفيظ جديدة'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'اكتب اسم الحلقة أو السورة...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366), foregroundColor: Colors.white),
            onPressed: () {
              final title = controller.text.trim().isEmpty ? 'حلقة تحفيظ رتّل' : controller.text.trim();
              final code = 1000 + Random().nextInt(8999);
              setState(() {
                _circles.insert(0, {
                  'name': title,
                  'teacher': 'أنت (المعلم / المشرف)',
                  'link': 'https://meet.jit.si/rattel-halaqa-$code',
                });
              });
              Navigator.pop(ctx);
            },
            child: const Text('إنشاء الحلقة'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Card(
          color: const Color(0xFF075E54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: const CircleAvatar(
              radius: 26,
              backgroundColor: Color(0xFF25D366),
              child: Icon(Icons.group_add, color: Colors.white, size: 28),
            ),
            title: const Text(
              'إنشاء حلقة تحفيظ جديدة (معلم / عائلة)',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            subtitle: const Text(
              'أنشئ غرفة صوتية فورية وشارك رابطها عبر الواتساب',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            onTap: _createNewCircle,
          ),
        ),
        const SizedBox(height: 14),
        const Text('الحلقات المتاحة:', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        for (final c in _circles)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c['name']!, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(c['teacher']!, style: const TextStyle(color: Colors.grey, fontSize: 15)),
                  const SizedBox(height: 6),
                  SelectableText(c['link']!, style: const TextStyle(color: Colors.blue, fontSize: 14)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366), foregroundColor: Colors.white),
                          onPressed: () => Share.share('انضم إلى حلقة التحفيظ في تطبيق رتّل:\n${c['name']}\n${c['link']}'),
                          icon: const Icon(Icons.share),
                          label: const Text('مشاركة الرابط'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: c['link']!));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('تم نسخ رابط الحلقة، افتحه في المتصفح للانضمام')),
                          );
                        },
                        icon: const Icon(Icons.copy),
                        label: const Text('نسخ'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
