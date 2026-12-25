import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Satu sumber kebenaran untuk ikon kategori aktivitas & badge di seluruh app.
class AppIconRegistry {
  AppIconRegistry._();

  static const Map<String, FaIconData> categoryIcons = {
    'label_outline': FontAwesomeIcons.tag,
    'work': FontAwesomeIcons.briefcase,
    'menu_book': FontAwesomeIcons.bookOpen,
    'fitness_center': FontAwesomeIcons.dumbbell,
    'palette': FontAwesomeIcons.paintbrush,
    'sports_esports': FontAwesomeIcons.gamepad,
    'phone_android': FontAwesomeIcons.mobileScreen,
    'music_note': FontAwesomeIcons.music,
    'school': FontAwesomeIcons.graduationCap,
    'local_cafe': FontAwesomeIcons.mugHot,
    'directions_walk': FontAwesomeIcons.personWalking,
    'code': FontAwesomeIcons.code,
  };

  static const List<(String key, FaIconData icon)> categoryIconEntries = [
    ('label_outline', FontAwesomeIcons.tag),
    ('work', FontAwesomeIcons.briefcase),
    ('menu_book', FontAwesomeIcons.bookOpen),
    ('fitness_center', FontAwesomeIcons.dumbbell),
    ('palette', FontAwesomeIcons.paintbrush),
    ('sports_esports', FontAwesomeIcons.gamepad),
    ('phone_android', FontAwesomeIcons.mobileScreen),
    ('music_note', FontAwesomeIcons.music),
    ('school', FontAwesomeIcons.graduationCap),
    ('local_cafe', FontAwesomeIcons.mugHot),
    ('directions_walk', FontAwesomeIcons.personWalking),
    ('code', FontAwesomeIcons.code),
  ];

  static const Map<String, FaIconData> badgeIcons = {
    'local_fire_department': FontAwesomeIcons.fire,
    'emoji_events': FontAwesomeIcons.trophy,
    'military_tech': FontAwesomeIcons.medal,
    'redeem': FontAwesomeIcons.gift,
    'bolt': FontAwesomeIcons.bolt,
    'repeat': FontAwesomeIcons.repeat,
    'heart': FontAwesomeIcons.solidHeart,
    'star': FontAwesomeIcons.solidStar,
    'crown': FontAwesomeIcons.crown,
    'compass': FontAwesomeIcons.compass,
    'coins': FontAwesomeIcons.coins,
  };

  static FaIconData iconForCategory(String? key, {String? fallbackName}) {
    if (key != null && categoryIcons.containsKey(key)) {
      return categoryIcons[key]!;
    }
    return switch ((fallbackName ?? '').toLowerCase()) {
      'work' || 'kerja' => FontAwesomeIcons.briefcase,
      'study' || 'belajar' => FontAwesomeIcons.bookOpen,
      'health' || 'kesehatan' => FontAwesomeIcons.dumbbell,
      'hobby' || 'hobi' => FontAwesomeIcons.paintbrush,
      'fun' || 'hiburan' => FontAwesomeIcons.gamepad,
      'doomscroll' => FontAwesomeIcons.mobileScreen,
      _ => FontAwesomeIcons.tag,
    };
  }

  static FaIconData iconForBadge(String? key) {
    if (key != null && badgeIcons.containsKey(key)) {
      return badgeIcons[key]!;
    }
    return FontAwesomeIcons.solidStar;
  }
}
