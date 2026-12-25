# EarnJoy

> **"Kamu layak mendapat hadiah terbaik — cukup raih dengan usahamu sendiri."**

EarnJoy adalah aplikasi Flutter *offline-first* yang menerapkan **ekonomi pribadi berbasis gamifikasi**: catat aktivitas, kumpulkan poin & XP, jalankan rutinitas, selesaikan misi, pantau keseimbangan diri, dan tukar poin dengan *self-reward*.

---

## Arsitektur (Feature-First + Repository + AppCoordinator)

```text
Feature UI (Screens & Modular Widgets)
   └── Feature Providers (ChangeNotifier murni — tanpa ProxyProvider berantai)
          └── AppCoordinator (Domain Event Hub & Orchestrator lintas-fitur)
                 ├── Domain Services (Pure Dart)
                 │      └── Repository Interfaces & ObjectBox Implementations
                 │             └── ObjectBoxDatabase (Atomic Transactions + Seeding)
                 └── SupabaseService (Cloud Sync opsional via CloudSyncGateway)
```

```text
lib/
├── main.dart                     # Bootstrap database, services, coordinator
├── app/                          # EarnJoyApp, AppCoordinator, RootRouter, MainShell, global feedback
├── core/                         # Theme modular, konstanta/strings ID, AppIconRegistry, DateUtils, IdGenerator, Shared UI Kit
├── data/
│   ├── models/                   # @Entity ObjectBox (100% backward-compatible schema)
│   ├── local/                    # ObjectBoxDatabase, TransactionRunner, 10 domain repositories
│   └── remote/                   # CloudSyncGateway & SupabaseService (UUID v4 persisten)
├── domain/services/              # 11 service murni (PointEngine, Activity, Reward, Quest, Badge, Burnout, Season, Event, Notification, Sync, WidgetSync)
└── features/
    ├── onboarding/               # 5 langkah + tombol kembali + auto-create Dream Reward di Wishlist
    ├── home/                     # Beranda, HeroBalanceCard (AnimatedCounter), UnifiedLogSheet (Cepat + Manual), Undo aktivitas
    ├── routines/                 # Habit Stacks, timer langkah + konfirmasi keluar, Custom Routine Builder
    ├── seasons/                  # Season Pass aktif, XP musim nyata, 5 milestone bonus otomatis
    ├── rewards/                  # Wishlist, Katalog, Tambah/Ubah/Arsip/Pulihkan, validasi budget & limit bulanan, confetti
    ├── insights/                 # Heatmap 365h, Tren Poin O(N), Distribusi Kategori, Jam Produktif, Skor Kelelahan, Hari Istirahat
    ├── profile/                  # Ringkasan mingguan, 14 Badge, Edit/Proteksi Kategori, Notifikasi Pintar, Cloud Sync, Ekspor & Reset Data
    └── social/                   # Mode lokal/offline jujur: partner, duel mingguan (+ input skor teman & riwayat), tantangan tim
```

---

## Sistem Poin

- Formula aktivitas positif:
  ```text
  poin = durasiMenit × bobotKategori × bonusStreak × adjustmentFactor × levelMultiplier × eventMultiplier × diminishingReturn
  ```
- **Bonus streak**: `1 + (streakDays × 0.05)`
- **Batas poin harian (`maxPointsPerDay`)**: **`1.000 pts/hari`** (selaras dengan slider Target Harian `50–1.000 pts`)
- **Diminishing return**: `0.8^jumlahLogKategoriHariIni`
- **Aktivitas negatif** (mis. *Doomscroll*): mengurangi saldo poin (`>= 0`), **tidak** diblokir batas harian, **tidak** mengurangi XP, dan **tidak** menambah streak.

---

## Konfigurasi Opsional Cloud Sync (Supabase)

Aplikasi berjalan penuh secara offline. Untuk mengaktifkan sinkronisasi cloud:

1. Jalankan SQL schema pada `docs/supabase_schema.sql` di proyek Supabase.
2. Jalankan aplikasi dengan `--dart-define`:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

---

## Perintah Pengembangan

```bash
# Analisis statis
flutter analyze

# Jalankan seluruh unit & widget test
flutter test --reporter expanded

# Build debug APK
flutter build apk --debug

# (Hanya jika mengubah @Entity di lib/data/models/)
flutter pub run build_runner build --delete-conflicting-outputs
```

---

## Lisensi

Private — all rights reserved.
