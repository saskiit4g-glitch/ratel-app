import 'package:flutter/material.dart';
import '../models/surah_info.dart';

const List<ReciterInfo> kReciters = [
  ReciterInfo(id: 'alafasy', name: 'مشاري العفاسي', ayahEdition: 'ar.alafasy', mp3QuranSearchName: 'مشاري العفاسي', styleLabel: 'مرتل', badgeColor: Color(0xFF075E54)),
  ReciterInfo(id: 'sudais', name: 'عبد الرحمن السديس', ayahEdition: 'ar.abdurrahmaansudais', mp3QuranSearchName: 'عبدالرحمن السديس', styleLabel: 'مرتل', badgeColor: Color(0xFF1B5E20)),
  ReciterInfo(id: 'shuraim', name: 'سعود الشريم', ayahEdition: 'ar.saoodshuraym', mp3QuranSearchName: 'سعود الشريم', styleLabel: 'مرتل', badgeColor: Color(0xFF004D40)),
  ReciterInfo(id: 'maher', name: 'ماهر المعيقلي', ayahEdition: 'ar.mahermuaiqly', mp3QuranSearchName: 'ماهر المعيقلي', styleLabel: 'مرتل', badgeColor: Color(0xFF2E7D32)),
  ReciterInfo(id: 'dosari', name: 'ياسر الدوسري', ayahEdition: null, mp3QuranSearchName: 'ياسر الدوسري', styleLabel: 'مرتل', badgeColor: Color(0xFF00695C)),
  ReciterInfo(id: 'minshawi', name: 'محمد صديق المنشاوي', ayahEdition: 'ar.minshawi', mp3QuranSearchName: 'محمد صديق المنشاوي', styleLabel: 'مرتل', badgeColor: Color(0xFF33691E)),
  ReciterInfo(id: 'husary', name: 'محمود خليل الحصري', ayahEdition: 'ar.husary', mp3QuranSearchName: 'محمود خليل الحصري', styleLabel: 'مرتل', badgeColor: Color(0xFF558B2F)),
  ReciterInfo(id: 'husary_muallim', name: 'الحصري (المعلم)', ayahEdition: 'ar.husarymujawwad', mp3QuranSearchName: 'محمود خليل الحصري', styleLabel: 'معلم', badgeColor: Color(0xFF1B5E20)),
  ReciterInfo(id: 'abdulbasit', name: 'عبد الباسط عبد الصمد', ayahEdition: 'ar.abdulbasitmurattal', mp3QuranSearchName: 'عبدالباسط عبدالصمد', styleLabel: 'مرتل', badgeColor: Color(0xFF00796B)),
  ReciterInfo(id: 'shatri', name: 'أبو بكر الشاطري', ayahEdition: 'ar.shaatree', mp3QuranSearchName: 'أبو بكر الشاطري', styleLabel: 'مرتل', badgeColor: Color(0xFF00897B)),
  ReciterInfo(id: 'ghamdi', name: 'سعد الغامدي', ayahEdition: null, mp3QuranSearchName: 'سعد الغامدي', styleLabel: 'مرتل', badgeColor: Color(0xFF2E7D32)),
  ReciterInfo(id: 'ayyub', name: 'محمد أيوب', ayahEdition: 'ar.muhammadayyoub', mp3QuranSearchName: 'محمد أيوب', styleLabel: 'مرتل', badgeColor: Color(0xFF075E54)),
  ReciterInfo(id: 'qarafi', name: 'د. عبد الله القرافي', ayahEdition: null, mp3QuranSearchName: 'القرافي', styleLabel: 'مرتل', badgeColor: Color(0xFF33691E)),
  ReciterInfo(id: 'musa', name: 'عبد الله الموسى', ayahEdition: null, mp3QuranSearchName: 'عبدالله الموسى', styleLabel: 'مرتل', badgeColor: Color(0xFF00695C)),
  ReciterInfo(id: 'qazabri', name: 'عمر القزابري', ayahEdition: null, mp3QuranSearchName: 'عمر القزابري', styleLabel: 'مرتل', badgeColor: Color(0xFF558B2F)),
  ReciterInfo(id: 'nafis', name: 'أحمد النفيس', ayahEdition: null, mp3QuranSearchName: 'أحمد النفيس', styleLabel: 'مرتل', badgeColor: Color(0xFF1565C0)),
  ReciterInfo(id: 'teneiji', name: 'خليفة الطنيجي', ayahEdition: null, mp3QuranSearchName: 'خليفة الطنيجي', styleLabel: 'مرتل', badgeColor: Color(0xFF4527A0)),
  ReciterInfo(id: 'salimi', name: 'منصور السالمي', ayahEdition: null, mp3QuranSearchName: 'منصور السالمي', styleLabel: 'مرتل', badgeColor: Color(0xFF00838F)),
];
