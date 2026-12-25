// Bobot kategori default (referensi awal & onboarding)
const Map<String, double> categoryWeights = {
  'Work': 1.3,
  'Study': 1.2,
  'Health': 1.1,
  'Hobby': 0.8,
  'Fun': 0.5,
  'Doomscroll': 1.0,
};

// Aturan poin
const double maxPointsPerDay = 1000.0;
const double diminishingReturnFactor = 0.8;
const int cooldownMinutes = 30;

// Batas target harian (diselaraskan dengan maxPointsPerDay)
const double minDailyPointTarget = 50.0;
const double maxDailyPointTarget = maxPointsPerDay;

// Batas budget bulanan default
const double defaultMonthlyBudget = 10000.0;

// Pesan motivasi setelah mencatat aktivitas (100% Bahasa Indonesia)
const List<String> motivationMessages = [
  'Mantap! Kamu makin dekat ke reward impianmu (+{points} pts).',
  'Kerja keras terbayar! +{points} poin berhasil ditambahkan.',
  'Momentum terjaga. Terus lanjutkan progresmu!',
  'Konsistensi adalah kunci. Pertahankan ritmemu!',
  'Setiap langkah kecil membawa hasil besar (+{points} pts).',
];

// Preset bawaan untuk onboarding
const List<Map<String, dynamic>> presetActivities = [
  {'title': 'Sesi Belajar', 'category': 'Study', 'durationMinutes': 30},
  {'title': 'Kerja Fokus', 'category': 'Work', 'durationMinutes': 60},
  {'title': 'Latihan / Gym', 'category': 'Health', 'durationMinutes': 45},
  {'title': 'Membaca Buku', 'category': 'Hobby', 'durationMinutes': 30},
  {'title': 'Lari Pagi', 'category': 'Health', 'durationMinutes': 30},
];
