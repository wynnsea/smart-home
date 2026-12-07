# Tugas: Bangun UI Aplikasi Smart Home (Flutter) — FOKUS UI SAJA

Kamu bekerja di project Flutter `smart_home` (direktori ini). Project masih template kosong.
Tugasmu adalah membuat **tampilan (UI) 3 layar** aplikasi smart home sesuai spesifikasi desain di bawah,
dengan **data dummy**, memakai **struktur Clean Architecture + BLoC** dan **animasi** yang halus.
Fokus pada UI: tidak ada backend, API, autentikasi sungguhan, atau database — data dummy disajikan
lewat datasource lokal.

**Hapus seluruh template bawaan Flutter.** `lib/main.dart` (MyApp, MyHomePage, counter, komentar
template) dan `test/widget_test.dart` (test counter) harus diganti total. Ganti juga `description` di
`pubspec.yaml` menjadi `"Aplikasi kontrol rumah pintar."` dan judul app menjadi `Smart Home`.

> Jika ada file gambar referensi (mis. `design/referensi.jpg`), baca juga dengan `@design/referensi.jpg`.
> Spesifikasi di dokumen ini tetap menjadi acuan utama.

---

## 1. Aturan teknis (WAJIB)

- Flutter SDK `^3.14`, Flutter 3.50.
- **Import Material lewat `package:material_ui/material_ui.dart`**, BUKAN `package:flutter/material.dart`
  (paket `material_ui` sudah ada di `pubspec.yaml`). `package:flutter/services.dart` boleh dipakai.
- Dependency yang dipakai (pasang dengan `flutter pub add`):
  `flutter_bloc`, `equatable`, `get_it`, dan opsional `google_fonts` (font Poppins).
  Jangan menambah paket lain. Jika `google_fonts` gagal dipasang, pakai font default.
- Gunakan API terbaru: `color.withValues(alpha: x)` (bukan `withOpacity`), `separatorBuilder: (_, _)`.
- Tanpa gambar dari internet. Foto gedung di layar 1 diganti **placeholder ilustrasi**
  (gradient abu-abu + ikon `Icons.apartment_rounded` besar), dibuat sebagai widget terpisah
  agar mudah diganti `Image.asset` nanti.
- Ikon pakai Material Icons bawaan (varian `_rounded` / `_outlined`).
- Semua teks UI dalam **Bahasa Indonesia**.
- State data (perangkat, ruangan, energi, toggle, suhu) dikelola **BLoC**. `setState` lokal hanya
  untuk state tampilan murni (mis. indeks bottom nav, AnimationController).
- Kode rapi: `dart format`, dan `flutter analyze` harus **0 issue**.

## 2. Struktur folder (Clean Architecture, per fitur)

```
lib/
├── main.dart                         # hanya: initDependencies() + runApp(SmartHomeApp())
├── app.dart                          # SmartHomeApp: MultiBlocProvider + MaterialApp
├── core/
│   ├── di/injection.dart             # registrasi get_it (datasource, repository, usecase, bloc)
│   ├── theme/app_colors.dart         # token warna
│   ├── theme/app_theme.dart          # ThemeData, text style, radius
│   ├── usecase/usecase.dart          # abstract UseCase<T, Params> + NoParams
│   ├── utils/date_format.dart        # format tanggal Indonesia (tanpa paket intl)
│   ├── animation/                    # helper animasi reusable (lihat bagian 8)
│   │   ├── fade_slide_in.dart
│   │   └── pressable_scale.dart
│   └── widgets/
│       ├── app_switch.dart
│       ├── app_bottom_nav.dart
│       └── main_shell.dart           # Scaffold + IndexedStack + bottom nav
└── features/
    ├── onboarding/
    │   └── presentation/pages/onboarding_page.dart
    ├── home/
    │   ├── domain/
    │   │   ├── entities/  device.dart, room.dart, energy_usage.dart, user_profile.dart
    │   │   ├── repositories/home_repository.dart        # abstract
    │   │   └── usecases/  get_rooms.dart, get_energy_usage.dart,
    │   │                  get_user_profile.dart, toggle_device.dart
    │   ├── data/
    │   │   ├── models/    device_model.dart (fromJson/toJson, extends Device)
    │   │   ├── datasources/home_local_datasource.dart   # data dummy in-memory
    │   │   └── repositories/home_repository_impl.dart
    │   └── presentation/
    │       ├── bloc/      home_bloc.dart, home_event.dart, home_state.dart
    │       ├── pages/     home_page.dart
    │       └── widgets/   energy_card.dart, room_tabs.dart, device_card.dart, home_header.dart
    └── device_control/
        ├── domain/
        │   ├── entities/  ac_state.dart (isOn, suhu, mode: otomatis/ayun)
        │   ├── repositories/device_control_repository.dart
        │   └── usecases/  get_ac_state.dart, set_temperature.dart, set_ac_mode.dart, set_ac_power.dart
        ├── data/
        │   ├── datasources/device_control_local_datasource.dart
        │   └── repositories/device_control_repository_impl.dart
        └── presentation/
            ├── bloc/      ac_bloc.dart, ac_event.dart, ac_state.dart (part files)
            ├── pages/     device_detail_page.dart
            └── widgets/   temperature_panel.dart, temperature_slider.dart,
                           mode_buttons.dart, device_list_tile.dart
```

Aturan lapisan:
- **domain** murni Dart: tanpa import Flutter/`material_ui`. Entity pakai `Equatable`.
  Ikon jangan disimpan di entity — simpan `enum DeviceType { lampu, tv, ac, speaker, kulkas, ... }`
  lalu petakan ke `IconData` di layer presentation.
- **data** mengimplementasikan repository domain; datasource mengembalikan model dari data dummy
  (format seperti JSON) dengan `Future.delayed` 300 ms untuk simulasi I/O.
- **presentation** hanya bicara ke BLoC; BLoC hanya memanggil usecase.
- BLoC: event & state pakai `sealed class` / `final class` + `Equatable`, state punya `copyWith`
  dan `status` (`initial, loading, loaded, failure`).
- Toggle perangkat memakai **update optimistis**: state langsung berubah, lalu usecase dipanggil.

## 3. Design system

Gaya: **minimalis monokrom** (putih, abu-abu muda, hitam) dengan **satu aksen hijau mint** untuk angka energi.
Sudut sangat membulat, tanpa shadow tebal, banyak ruang kosong.

### Warna (`AppColors`)
| Token | Hex | Pemakaian |
|---|---|---|
| `background` | `#F4F4F4` | latar scaffold |
| `surface` | `#FFFFFF` | kartu putih, bottom nav |
| `card` | `#EDEDED` | kartu perangkat nonaktif, panel kontrol AC |
| `dark` | `#111111` | kartu aktif, kartu energi, tombol, switch ON |
| `textPrimary` | `#111111` | judul |
| `textSecondary` | `#8E8E93` | subjudul / keterangan |
| `iconBg` | `#E3E3E3` | lingkaran latar ikon pada kartu terang |
| `accent` | `#5FE3B0` | angka energi "145.8" |
| `switchOff` | `#D9D9D9` | track switch OFF |

### Tipografi
Font **Poppins** (via `google_fonts`) atau default. Ukuran acuan:
- Judul besar onboarding: 26, w600, tengah.
- Nama pengguna "Halo David": 18, w700.
- Angka energi: 34, w600, warna `accent`.
- Suhu "24°": 52, w500.
- Judul kartu: 15, w600. Subjudul: 12, `textSecondary`.

### Bentuk
- Radius kartu: **24**. Radius tombol pill: **30**. Ikon dalam lingkaran: diameter 40.
- Padding halaman horizontal: 20. Jarak antar kartu: 12–14.

## 4. Layar 1 — Onboarding (`OnboardingPage`)

Latar putih. Susunan vertikal:
1. **Gambar gedung** (placeholder) memenuhi ~55% tinggi layar, sudut bawah membulat 28,
   dengan margin 12 di atas/kiri/kanan (seperti kartu foto).
2. Judul tengah: **"Kendalikan Rumah\nDengan Mudah"** (2 baris).
3. Subjudul tengah abu-abu: "Atur perangkat rumah Anda kapan saja, di mana saja."
4. Teks kecil abu-abu: "Tempelkan jari untuk membuka".
5. **Tombol sidik jari** bulat diameter 64: lingkaran hitam berisi `Icons.fingerprint_rounded` putih,
   dibungkus ring abu-abu tipis (lingkaran luar 80, border `#E3E3E3`).
   - Saat ditekan: animasi skala kecil (0.92) + tampilkan `CircularProgressIndicator` putih singkat (~700 ms),
     lalu `pushReplacement` ke `HomePage` dengan transisi fade.

## 5. Layar 2 — Beranda (`HomePage`)

### Header
- Kiri: avatar bulat 44 (lingkaran abu dengan inisial "D" atau ikon orang), di sebelahnya
  **"Halo David"** (bold) dan tanggal di bawahnya "Kamis, 21 Juli 2022" (abu-abu, 12).
- Kanan: `IconButton` `Icons.settings_rounded`.

### Kartu Energi (`EnergyCard`, `features/home/presentation/widgets/`) — latar hitam, radius 24, padding 20
- Kiri atas: tanggal kecil putih "21 Juli 2022".
- "Pemakaian Energi" (putih, w600).
- **"145.8"** (warna `accent`, 34) + satuan kecil "kWh" putih di sebelah kanan bawah.
- "15% lebih rendah dari kemarin" (putih 60% opacity, 11).
- Kanan atas: ikon besar garis-garis petir (pakai `Icons.bolt_rounded` ukuran ~56, putih,
  boleh ditambah 3 garis horizontal pendek di kirinya agar mirip ilustrasi "kecepatan").
- Kanan bawah: tombol pill **putih** "Lihat Detail" (teks hitam, 12, w600).

### Tab ruangan
Baris teks: **Ruang Tamu** | Kamar Tidur | Dapur | Kamar Mandi (bisa scroll horizontal).
Tab aktif: hitam bold. Tidak aktif: `textSecondary`. Mengetuk tab mengganti daftar perangkat di grid.

### Grid perangkat (`DeviceCard`) — 2 kolom, rasio ~0.95, spacing 14
Setiap kartu (radius 24, padding 16):
- Kiri atas: ikon dalam lingkaran 40.
- Kanan atas (opsional): ikon bintang favorit.
- Nama perangkat (15, w600, maks 2 baris) + jumlah ("4 lampu", "2 perangkat").
- Bawah: label "Nyala"/"Mati" di kiri, `AppSwitch` di kanan.

**Dua gaya kartu bergantung status:**
| | Aktif (ON) | Nonaktif (OFF) |
|---|---|---|
| Latar kartu | `dark` | `card` |
| Teks | putih | hitam / abu |
| Lingkaran ikon | putih 15% | `iconBg` |
| Switch | track putih, knob hitam | track `switchOff`, knob putih |

Animasikan perpindahan warna dengan `AnimatedContainer` (200 ms). Ketuk switch → toggle status.
Ketuk kartu → buka `DeviceDetailPage` (untuk AC) atau tetap toggle untuk perangkat lain.

### Bottom navigation (`AppBottomNav`)
Latar putih, tinggi ~70, 4 ikon tanpa label:
`home_rounded`, `bar_chart_rounded`, `notifications_none_rounded`, `tune_rounded`.
Aktif: hitam. Tidak aktif: `textSecondary`. Tab selain Beranda cukup halaman placeholder
sederhana (judul + ikon besar + "Segera hadir").

## 6. Layar 3 — Detail Perangkat AC (`DeviceDetailPage`)

### AppBar
Tombol kembali `arrow_back_ios_new_rounded` (kiri), judul tengah **"Pendingin Ruangan"**,
ikon `settings_rounded` (kanan). Latar transparan.

### Panel kontrol (latar `card`, radius 24, padding 20)
- Baris atas: lingkaran ikon AC (`Icons.ac_unit_rounded`) + teks "Pendingin Ruangan" (w600) + `AppSwitch` di kanan.
- Tengah: angka suhu besar **"24°"** dan label "Suhu" di bawahnya.
- **Slider** suhu 16–32 (label "16" kiri, "32" kanan, kecil abu-abu). Track aktif hitam, track
  nonaktif abu, thumb putih dengan border/bayangan halus. Menggeser slider mengubah angka suhu.
- Dua tombol pill hitam berdampingan: **"Otomatis"** dan **"Ayun"** (teks putih).
  Mode terpilih: hitam; tidak terpilih: putih dengan border hitam (toggle).
- Saat switch AC OFF: panel menjadi redup (opacity 0.5) dan slider/tombol nonaktif.

### Daftar perangkat lain (`DeviceListTile`)
Di bawah panel, list tanpa kartu (latar transparan), tiap baris:
- Lingkaran hitam 44 berisi ikon putih.
- Nama (w600) + status kecil abu ("Aktif selama 5 jam" / "Offline").
- `AppSwitch` di kanan. Perangkat offline: switch OFF.

Data: Lampu Pintar (aktif 5 jam, ON), Smart TV (aktif 2 jam, ON), HK Studio (offline, OFF).

Bottom nav yang sama seperti Beranda tetap tampil di bawah.

## 7. Komponen `AppSwitch`

Switch kustom gaya pill (bukan `Switch` bawaan): ukuran 48×28, knob bulat 22, `AnimatedAlign` 200 ms.
Parameter: `value`, `onChanged`, `inverted` (untuk dipakai di atas kartu hitam:
track putih + knob hitam). Gaya normal: ON = track hitam knob putih; OFF = track `switchOff` knob putih.
Bungkus dengan `Semantics(toggled: value)` agar aksesibel.

## 8. Animasi (WAJIB, tapi halus — durasi 200–600 ms, kurva `easeOutCubic`)

Buat helper reusable di `core/animation/`:
- `FadeSlideIn(child, delay, offsetY = 24)` — fade + geser dari bawah, dipakai untuk efek masuk bertahap.
- `PressableScale(child, onTap)` — mengecil ke 0.96 saat ditekan, kembali saat dilepas (`AnimatedScale`).

Daftar animasi per layar:

**Onboarding**
- Gambar gedung: fade-in + zoom pelan dari skala 1.08 ke 1.0 (800 ms).
- Judul, subjudul, teks petunjuk, tombol sidik jari muncul **bertahap (staggered)** pakai `FadeSlideIn`
  dengan delay 150, 250, 350, 450 ms.
- Tombol sidik jari: ring luar **berdenyut** terus-menerus (skala 1.0 → 1.15 + opacity 0.6 → 0,
  `AnimationController` repeat 1.6 s). Saat ditekan: `PressableScale`, ikon berganti ke loading
  dengan `AnimatedSwitcher`, lalu transisi ke Beranda pakai **fade + slide up** (`PageRouteBuilder`, 500 ms).

**Beranda**
- Header, kartu energi, tab, dan kartu grid masuk **staggered** (`FadeSlideIn`, kartu grid delay 60 ms × indeks).
- Angka energi **menghitung naik** dari 0 ke 145.8 (`TweenAnimationBuilder<double>`, 1 s).
- Ikon petir di kartu energi berkedip lembut (opacity 0.6 ↔ 1.0, repeat reverse 1.2 s).
- Tab ruangan: **indikator pill/garis bawah bergeser** ke tab aktif (`AnimatedPositioned` atau
  `AnimatedAlign`), warna teks transisi via `AnimatedDefaultTextStyle`.
- Ganti ruangan: grid berganti dengan `AnimatedSwitcher` (fade + slide horizontal sesuai arah tab).
- Kartu perangkat: warna latar/teks/ikon berubah dengan `AnimatedContainer` + `AnimatedDefaultTextStyle`
  (250 ms) saat ON/OFF; ikon berganti pakai `AnimatedSwitcher` (scale). Seluruh kartu pakai `PressableScale`.
- Kartu AC → Detail: **`Hero`** pada lingkaran ikon AC (tag unik `device-icon-<id>`, hanya satu
  kemunculan per route).

**Detail AC**
- Panel kontrol & daftar perangkat masuk staggered.
- Angka suhu: transisi angka saat slider digeser (`AnimatedSwitcher` dengan slide vertikal ke atas/bawah
  sesuai arah perubahan).
- Saat AC OFF: panel memudar (`AnimatedOpacity` ke 0.45) dan ikon AC berhenti; saat ON ikon
  `ac_unit_rounded` berputar pelan (`RotationTransition`, 6 s per putaran).
- Tombol mode Otomatis/Ayun: transisi warna hitam ↔ putih dengan `AnimatedContainer`.

**Komponen umum**
- `AppSwitch`: knob `AnimatedAlign` + track `AnimatedContainer` (200 ms), sedikit "squash" knob
  (lebar 22 → 26 saat ditekan).
- Bottom nav: ikon aktif membesar 1.0 → 1.15 + titik indikator kecil di bawah ikon muncul dengan
  `AnimatedScale`/`AnimatedOpacity`. Pindah tab memakai `IndexedStack` (tanpa animasi layar penuh).
- Hormati aksesibilitas: jika `MediaQuery.disableAnimationsOf(context)` true, animasi berulang
  (denyut, kedip, rotasi) dimatikan.

## 9. Data dummy (`features/home/data/datasources/home_local_datasource.dart`)

Entity (domain, immutable):

```dart
enum DeviceType { lampu, tv, ac, speaker, kulkas, riceCooker, kipas, tirai, pengharum, waterHeater }

class Device extends Equatable {
  const Device({required this.id, required this.nama, required this.jumlah,
                required this.type, required this.isOn, this.favorit = false});
  final String id;
  final String nama;
  final String jumlah;      // "4 lampu", "2 perangkat"
  final DeviceType type;
  final bool isOn;
  final bool favorit;
  Device copyWith({bool? isOn});
  @override
  List<Object?> get props => [id, isOn];
}

class Room extends Equatable { final String id; final String nama; final List<Device> devices; }
```

Data dummy per ruangan (ditulis sebagai `List<Map<String, dynamic>>` lalu di-parse `DeviceModel.fromJson`):
- **Ruang Tamu**: Lampu (4 lampu, ON, favorit, `lightbulb_outline_rounded`),
  Smart TV (2 perangkat, OFF, `tv_rounded`), Pendingin Ruangan (1 perangkat, ON, `ac_unit_rounded`),
  HK Studio (2 perangkat, OFF, `speaker_rounded`).
- **Kamar Tidur**: Lampu Tidur (2 lampu, OFF), AC Kamar (1 perangkat, ON), Pengharum Ruangan (1 perangkat, OFF), Tirai Otomatis (2 perangkat, ON).
- **Dapur**: Lampu Dapur (3 lampu, ON), Kulkas (1 perangkat, ON), Rice Cooker (1 perangkat, OFF), Exhaust Fan (1 perangkat, OFF).
- **Kamar Mandi**: Lampu (1 lampu, OFF), Water Heater (1 perangkat, ON).

Energi: tanggal hari ini (format Indonesia, buat helper sendiri tanpa paket `intl`), nilai `145.8 kWh`, "15% lebih rendah dari kemarin".

## 10. Kriteria selesai

- [ ] Tidak ada sisa template Flutter (counter, `MyHomePage`, komentar bawaan).
- [ ] Struktur folder sesuai bagian 2; layer domain tidak meng-import Flutter.
- [ ] Semua animasi di bagian 8 terimplementasi; semua `AnimationController` di-`dispose`.
- [ ] App dibuka di Onboarding → tombol sidik jari → Beranda → kartu AC → Detail AC → kembali.
- [ ] Toggle switch, tab ruangan, slider suhu, tombol mode, dan bottom nav semuanya bereaksi.
- [ ] **Tidak ada RenderFlex overflow** di layar lebar 360 dp dan 412 dp, termasuk saat
      text scale 1.3. Gunakan `Expanded`/`Flexible`, `maxLines` + `TextOverflow.ellipsis`,
      dan hindari tinggi tetap pada kartu yang berisi teks (pakai `ConstrainedBox(minHeight:)`).
- [ ] Efek sentuh (ripple) terlihat: kartu yang bisa diketuk memakai `Material` + `InkWell`,
      bukan `Container` berwarna yang membungkus `InkWell`/`ListTile`.
- [ ] `flutter analyze` → **No issues found**.
- [ ] Perbarui `test/widget_test.dart` (hapus test counter bawaan) dengan minimal:
      onboarding tampil → tap sidik jari → "Halo David" tampil; toggle switch mengubah label "Mati" → "Nyala".
      Karena ada animasi berulang (denyut/kedip/rotasi), jangan pakai `pumpAndSettle()` tanpa batas —
      pakai `pump(const Duration(seconds: 2))`, atau bungkus app dengan
      `MediaQuery(data: MediaQueryData(disableAnimations: true))` di test.
      Tambahkan juga unit test untuk minimal satu BLoC (event toggle mengubah state).
      Set ukuran layar test ke ukuran HP (`tester.view.physicalSize = Size(1170, 2532)`,
      `devicePixelRatio = 3`) dan jalankan `flutter test` sampai lulus.

## 11. Yang TIDAK perlu dikerjakan
Backend/API, login sungguhan, penyimpanan permanen (SQLite/Hive), lokalisasi multi-bahasa,
dark mode, animasi berat (Rive/Lottie) atau paket animasi pihak ketiga.

Kerjakan bertahap: (1) hapus template & setup core/DI/theme, (2) layer domain+data, (3) BLoC,
(4) UI per layar, (5) animasi, (6) test + `flutter analyze`. Setelah selesai, berikan ringkasan singkat:
daftar file yang dibuat dan cara menjalankan (`flutter run`).
