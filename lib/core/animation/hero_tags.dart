/// Daftar tag shared element di satu tempat agar tidak ada tag kembar
/// antar fitur.
abstract final class HeroTags {
  /// Logo: layar sambutan → header beranda.
  static const Object appLogo = 'app-logo';

  /// Bilah navigasi bawah: `MainShell` ⇄ halaman detail perangkat.
  static const Object bottomNav = 'app-bottom-nav';

  /// Ikon perangkat: kartu beranda ⇄ panel halaman detail.
  static String deviceIcon(String deviceId) => 'device-icon-$deviceId';

  /// Nama perangkat: kartu beranda ⇄ panel halaman detail.
  static String deviceTitle(String deviceId) => 'device-title-$deviceId';
}
