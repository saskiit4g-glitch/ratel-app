import '../models/surah_info.dart';

const List<CityInfo> kSaudiCities = [
  // السعودية
  CityInfo(id: 'makkah', name: 'مكة المكرمة - السعودية', lat: 21.4225, lng: 39.8262, timezone: 'Asia/Riyadh', method: 'umm_al_qura'),
  CityInfo(id: 'madinah', name: 'المدينة المنورة - السعودية', lat: 24.4672, lng: 39.6111, timezone: 'Asia/Riyadh', method: 'umm_al_qura'),
  CityInfo(id: 'jeddah', name: 'جدة - السعودية', lat: 21.4858, lng: 39.1925, timezone: 'Asia/Riyadh', method: 'umm_al_qura'),
  CityInfo(id: 'riyadh', name: 'الرياض - السعودية', lat: 24.7136, lng: 46.6753, timezone: 'Asia/Riyadh', method: 'umm_al_qura'),
  CityInfo(id: 'dammam', name: 'الدمام - السعودية', lat: 26.4207, lng: 50.0888, timezone: 'Asia/Riyadh', method: 'umm_al_qura'),
  CityInfo(id: 'taif', name: 'الطائف - السعودية', lat: 21.2703, lng: 40.4158, timezone: 'Asia/Riyadh', method: 'umm_al_qura'),
  CityInfo(id: 'abha', name: 'أبها - السعودية', lat: 18.2164, lng: 42.5053, timezone: 'Asia/Riyadh', method: 'umm_al_qura'),
  CityInfo(id: 'tabuk', name: 'تبوك - السعودية', lat: 28.3835, lng: 36.5662, timezone: 'Asia/Riyadh', method: 'umm_al_qura'),
  // الخليج
  CityInfo(id: 'kuwait', name: 'مدينة الكويت - الكويت', lat: 29.3759, lng: 47.9774, timezone: 'Asia/Kuwait', method: 'kuwait'),
  CityInfo(id: 'doha', name: 'الدوحة - قطر', lat: 25.2854, lng: 51.5310, timezone: 'Asia/Qatar', method: 'qatar'),
  CityInfo(id: 'dubai', name: 'دبي - الإمارات', lat: 25.2048, lng: 55.2708, timezone: 'Asia/Dubai', method: 'dubai'),
  CityInfo(id: 'abudhabi', name: 'أبوظبي - الإمارات', lat: 24.4539, lng: 54.3773, timezone: 'Asia/Dubai', method: 'dubai'),
  CityInfo(id: 'manama', name: 'المنامة - البحرين', lat: 26.2285, lng: 50.5860, timezone: 'Asia/Bahrain', method: 'umm_al_qura'),
  CityInfo(id: 'muscat', name: 'مسقط - عُمان', lat: 23.5880, lng: 58.3829, timezone: 'Asia/Muscat', method: 'umm_al_qura'),
  // العالم العربي
  CityInfo(id: 'cairo', name: 'القاهرة - مصر', lat: 30.0444, lng: 31.2357, timezone: 'Africa/Cairo', method: 'egyptian'),
  CityInfo(id: 'amman', name: 'عمّان - الأردن', lat: 31.9454, lng: 35.9284, timezone: 'Asia/Amman', method: 'muslim_world_league'),
  CityInfo(id: 'quds', name: 'القدس - فلسطين', lat: 31.7683, lng: 35.2137, timezone: 'Asia/Jerusalem', method: 'muslim_world_league'),
  CityInfo(id: 'baghdad', name: 'بغداد - العراق', lat: 33.3152, lng: 44.3661, timezone: 'Asia/Baghdad', method: 'muslim_world_league'),
  CityInfo(id: 'rabat', name: 'الرباط - المغرب', lat: 34.0209, lng: -6.8416, timezone: 'Africa/Casablanca', method: 'muslim_world_league'),
  CityInfo(id: 'tunis', name: 'تونس - تونس', lat: 36.8065, lng: 10.1815, timezone: 'Africa/Tunis', method: 'muslim_world_league'),
  // آسيا
  CityInfo(id: 'istanbul', name: 'إسطنبول - تركيا', lat: 41.0082, lng: 28.9784, timezone: 'Europe/Istanbul', method: 'turkey'),
  CityInfo(id: 'kualalumpur', name: 'كوالالمبور - ماليزيا', lat: 3.1390, lng: 101.6869, timezone: 'Asia/Kuala_Lumpur', method: 'singapore'),
  CityInfo(id: 'jakarta', name: 'جاكرتا - إندونيسيا', lat: -6.2088, lng: 106.8456, timezone: 'Asia/Jakarta', method: 'singapore'),
  CityInfo(id: 'tokyo', name: 'طوكيو - اليابان', lat: 35.6762, lng: 139.6503, timezone: 'Asia/Tokyo', method: 'muslim_world_league'),
  // أوروبا
  CityInfo(id: 'london', name: 'لندن - بريطانيا', lat: 51.5072, lng: -0.1276, timezone: 'Europe/London', method: 'muslim_world_league'),
  CityInfo(id: 'paris', name: 'باريس - فرنسا', lat: 48.8566, lng: 2.3522, timezone: 'Europe/Paris', method: 'muslim_world_league'),
  CityInfo(id: 'berlin', name: 'برلين - ألمانيا', lat: 52.5200, lng: 13.4050, timezone: 'Europe/Berlin', method: 'muslim_world_league'),
  CityInfo(id: 'madrid', name: 'مدريد - إسبانيا', lat: 40.4168, lng: -3.7038, timezone: 'Europe/Madrid', method: 'muslim_world_league'),
  // أمريكا وأستراليا
  CityInfo(id: 'newyork', name: 'نيويورك - أمريكا', lat: 40.7128, lng: -74.0060, timezone: 'America/New_York', method: 'north_america'),
  CityInfo(id: 'washington', name: 'واشنطن - أمريكا', lat: 38.9072, lng: -77.0369, timezone: 'America/New_York', method: 'north_america'),
  CityInfo(id: 'chicago', name: 'شيكاغو - أمريكا', lat: 41.8781, lng: -87.6298, timezone: 'America/Chicago', method: 'north_america'),
  CityInfo(id: 'toronto', name: 'تورونتو - كندا', lat: 43.6532, lng: -79.3832, timezone: 'America/Toronto', method: 'north_america'),
  CityInfo(id: 'sydney', name: 'سيدني - أستراليا', lat: -33.8688, lng: 151.2093, timezone: 'Australia/Sydney', method: 'muslim_world_league'),
];
