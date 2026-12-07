import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class StatusesScreen extends StatefulWidget {
  const StatusesScreen({super.key});

  @override
  State<StatusesScreen> createState() => _StatusesScreenState();
}

class _StatusesScreenState extends State<StatusesScreen> {
  final List<Map<String, dynamic>> _allStatuses = [
    {'title': 'دعاء الصباح المبارك', 'text': 'اللهم إنا نسألك خير هذا اليوم فتحه ونصره ونوره وبركته وهداه.', 'colors': [Color(0xFF075E54), Color(0xFF128C7E)], 'icon': Icons.wb_sunny},
    {'title': 'سيد الاستغفار', 'text': 'اللهم أنت ربي لا إله إلا أنت خلقتني وأنا عبدك، وأنا على عهدك ووعدك ما استطعت، أعوذ بك من شر ما صنعت.', 'colors': [Color(0xFF1B5E20), Color(0xFF388E3C)], 'icon': Icons.verified},
    {'title': 'صدقة جارية عن الوالدين', 'text': 'رَبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا، اللهم اغفر لوالدينا وأطل أعمارهم في طاعتك.', 'colors': [Color(0xFF1565C0), Color(0xFF0288D1)], 'icon': Icons.favorite},
    {'title': 'سورة التين والزيتون', 'text': 'وَالتِّينِ وَالزَّيْتُونِ ۞ وَطُورِ سِينِينَ ۞ وَهَٰذَا الْبَلَدِ الْأَمِينِ ۞ لَقَدْ خَلَقْنَا الْإِنسَانَ فِي أَحْسَنِ تَقْوِيمٍ.', 'colors': [Color(0xFF33691E), Color(0xFF689F38)], 'icon': Icons.eco},
    {'title': 'تفريج الهموم', 'text': 'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ.', 'colors': [Color(0xFF4527A0), Color(0xFF7B1FA2)], 'icon': Icons.auto_awesome},
    {'title': 'دعاء العفو والعافية', 'text': 'اللهم إني أسألك العفو والعافية في الدنيا والآخرة، اللهم استر عوراتي وآمن روعاتي.', 'colors': [Color(0xFF00695C), Color(0xFF00897B)], 'icon': Icons.shield},
    {'title': 'الصلاة على النبي ﷺ', 'text': 'اللهم صل وسلم وبارك على نبينا محمد وعلى آله وصحبه أجمعين.', 'colors': [Color(0xFF6A1B9A), Color(0xFFAD1457)], 'icon': Icons.mosque},
    {'title': 'الرزق الحلال', 'text': 'اللهم اكفني بحلالك عن حرامك، وأغنني بفضلك عمن سواك.', 'colors': [Color(0xFFBF360C), Color(0xFFE65100)], 'icon': Icons.spa},
    {'title': 'ثبات القلب', 'text': 'يا مقلب القلوب ثبت قلبي على دينك، اللهم أعنا على ذكرك وشكرك وحسن عبادتك.', 'colors': [Color(0xFF283593), Color(0xFF3949AB)], 'icon': Icons.light_mode},
    {'title': 'حفظ القرآن والأهل', 'text': 'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا.', 'colors': [Color(0xFF004D40), Color(0xFF00796B)], 'icon': Icons.family_restroom},
  ];

  void _refreshCards() {
    setState(() {
      _allStatuses.shuffle();
    });
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => _refreshCards(),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _allStatuses.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _refreshCards,
                icon: const Icon(Icons.refresh, size: 26),
                label: const Text('تحديث وإظهار بطاقات جديدة في الأعلى', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              ),
            );
          }

          final item = _allStatuses[index - 1];
          final colors = item['colors'] as List<Color>;
          return Card(
            margin: const EdgeInsets.only(bottom: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 4,
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: colors,
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.white24,
                        child: Icon(item['icon'] as IconData, color: Colors.white, size: 26),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item['title'] as String,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    item['text'] as String,
                    style: const TextStyle(color: Colors.white, fontSize: 20, height: 1.7),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: colors.first,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                      onPressed: () => Share.share('${item['title']}\n\n${item['text']}\n\n— من تطبيق رتّل'),
                      icon: const Icon(Icons.share),
                      label: const Text('مشاركة للواتساب', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
