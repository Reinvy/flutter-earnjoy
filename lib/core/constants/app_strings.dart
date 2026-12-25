/// Pemetaan tunggal kunci internal (ObjectBox) → label tampilan 100% Bahasa Indonesia.
class AppStrings {
  AppStrings._();

  static const String appName = 'EarnJoy';

  static String activityCategoryLabel(String key) {
    return switch (key.toLowerCase()) {
      'work' => 'Kerja',
      'study' => 'Belajar',
      'health' => 'Kesehatan',
      'hobby' => 'Hobi',
      'fun' => 'Hiburan',
      'doomscroll' => 'Doomscroll',
      'other' || 'lainnya' => 'Lainnya',
      _ => key,
    };
  }

  static String rewardCategoryLabel(String key) {
    return switch (key) {
      'food' => 'Makanan & Minuman',
      'entertainment' => 'Hiburan',
      'shopping' => 'Belanja',
      'experience' => 'Pengalaman',
      'self_growth' => 'Pengembangan Diri',
      'rest' => 'Istirahat',
      _ => 'Lainnya',
    };
  }

  static String recurrenceLabel(
    String type, {
    int? intervalDays,
    int? monthlyLimit,
  }) {
    return switch (type) {
      'recurring' => 'Tiap ${intervalDays ?? 7} hari',
      'limited' => 'Maks ${monthlyLimit ?? 1}x/bulan',
      _ => '1x Saja',
    };
  }

  static String rarityLabel(int rarity) {
    return switch (rarity) {
      1 => 'Umum',
      2 => 'Langka',
      3 => 'Epik',
      4 => 'Legendaris',
      _ => 'Umum',
    };
  }

  static String tierLabel(String tier) {
    return switch (tier) {
      'Novice' => 'Pemula',
      'Apprentice' => 'Pelajar',
      'Practitioner' => 'Praktisi',
      'Achiever' => 'Pencapai',
      'Expert' => 'Ahli',
      'Master' => 'Master',
      'Legend' => 'Legenda',
      _ => tier,
    };
  }

  static String burnoutStatusLabel(String statusName) {
    return switch (statusName) {
      'healthy' => 'Sehat',
      'attention' => 'Perhatian',
      'fatigue' => 'Lelah',
      'burnout' => 'Kelelahan Berat',
      _ => 'Sehat',
    };
  }

  static String goalLabel(String key) {
    return switch (key) {
      'Work' => 'Kerja',
      'Study' => 'Belajar',
      'Health' => 'Kesehatan',
      'Finance' => 'Keuangan',
      'Balance' => 'Keseimbangan',
      _ => key,
    };
  }

  static String goalDescription(String key) {
    return switch (key) {
      'Work' => 'Produktivitas & karier',
      'Study' => 'Belajar & akademik',
      'Health' => 'Kesehatan & olahraga',
      'Finance' => 'Kontrol pengeluaran',
      'Balance' => 'Membangun kebiasaan sehat',
      _ => '',
    };
  }
}
