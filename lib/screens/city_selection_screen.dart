import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../data/cities_data.dart';
import '../models/surah_info.dart';
import '../services/app_settings_service.dart';
import '../services/notification_service.dart';
import 'home_screen.dart';

class CitySelectionScreen extends StatefulWidget {
  final bool isFirstLaunch;

  const CitySelectionScreen({
    super.key,
    this.isFirstLaunch = true,
  });

  @override
  State<CitySelectionScreen> createState() => _CitySelectionScreenState();
}

class _CitySelectionScreenState extends State<CitySelectionScreen> {
  bool _locating = false;
  String _query = '';

  Future<void> _selectCity(CityInfo city) async {
    await AppSettingsService.saveCity(city);
    await NotificationService.rescheduleFromPreferences();
    if (!mounted) return;
    if (widget.isFirstLaunch) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _detectMyLocation() async {
    setState(() => _locating = true);
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('اختر مدينتك من القائمة بالأسفل')),
          );
        }
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 8),
        ),
      );
      await _selectCity(
        CityInfo(
          id: 'gps',
          name: 'موقعي الحالي',
          lat: pos.latitude,
          lng: pos.longitude,
          timezone: 'Asia/Riyadh',
          method: 'muslim_world_league',
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر تحديد الموقع، اختر مدينتك من القائمة')),
        );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = kSaudiCities.where((c) {
      if (_query.isEmpty) return true;
      return c.name.contains(_query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF075E54),
        foregroundColor: Colors.white,
        title: const Text('اختر مدينتك ودولتك للأذان', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _locating ? null : _detectMyLocation,
                icon: _locating
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.my_location, size: 28),
                label: Text(
                  _locating ? 'جاري تحديد الموقع...' : 'حدد موقعي تلقائياً',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'ابحث عن مدينتك أو دولتك (مكة، الكويت، لندن، نيويورك...)',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final city = filtered[index];
                return SizedBox(
                  height: 58,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDCF8C6),
                      foregroundColor: const Color(0xFF075E54),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () => _selectCity(city),
                    child: Text(city.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
