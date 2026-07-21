/// Central configuration — change BASE_URL to your server IP when testing on a device.
class AppConfig {
  AppConfig._();

  // ── For Android Emulator, use 10.0.2.2 to hit localhost
  // ── For a real device with USB (adb reverse tcp:8000 tcp:8000), use 127.0.0.1
  // ── For a real device over WiFi (no USB), use your machine's LAN IP: 10.89.39.14
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
