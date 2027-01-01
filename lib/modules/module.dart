import 'package:material_ui/material_ui.dart';

import '../content/bilingual.dart';
import '../ui/icons.dart';

/// Extras the user can switch on. The enum name is written to storage.
enum Module {
  steps(
    AppIcons.footprints,
    Color(0xFF14A38B),
    Bi('Steps', 'Adımlar'),
    Bi(
      'Steps and distance through the day, counted by your phone.',
      'Gün içindeki adımların ve mesafen, telefonunun sayacıyla.',
    ),
  ),
  move(
    AppIcons.personStanding,
    Color(0xFFE56A45),
    Bi('Movement break', 'Hareket molası'),
    Bi(
      'Reminds you to get up, with a two-minute stretch.',
      'Kalkman gerektiğini hatırlatır, iki dakikalık esneme sunar.',
    ),
  ),
  eyes(
    AppIcons.eye,
    Color(0xFF2F9BDB),
    Bi('Eye break', 'Göz molası'),
    Bi(
      'The 20-20-20 rule for days in front of a screen.',
      'Ekran başında geçen günler için 20-20-20 kuralı.',
    ),
  ),
  breath(
    AppIcons.wind,
    Color(0xFF11A0B4),
    Bi('Breathing', 'Nefes'),
    Bi(
      'Guided breathing for one, three or five minutes.',
      'Bir, üç ya da beş dakikalık yönlendirmeli nefes.',
    ),
    plus: true,
  ),
  weight(
    AppIcons.scale,
    Color(0xFF3B7FD9),
    Bi('Weight', 'Kilo takibi'),
    Bi(
      'See the trend and keep your water goal in step.',
      'Değişimi gör, su hedefin kilona göre güncel kalsın.',
    ),
    plus: true,
  ),
  vitamins(
    AppIcons.pill,
    Color(0xFFD9549B),
    Bi('Vitamins', 'Vitaminler'),
    Bi(
      'A daily checklist with a reminder for each one.',
      'Her biri için hatırlatması olan günlük kontrol listesi.',
    ),
    plus: true,
  ),
  fasting(
    AppIcons.timer,
    Color(0xFFD08A1D),
    Bi('Intermittent fasting', 'Aralıklı oruç'),
    Bi(
      'No food for a set number of hours. Water is always fine.',
      'Belli saatlerde yemek yemezsin. Su içmek hep serbest.',
    ),
    plus: true,
  );

  const Module(
    this.icon,
    this.color,
    this.title,
    this.tagline, {
    this.plus = false,
  });

  final IconData icon;
  final Color color;
  final Bi title;
  final Bi tagline;

  /// The free version has a part of it, the subscription all of it.
  final bool plus;
}
