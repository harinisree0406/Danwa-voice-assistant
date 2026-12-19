class AppConfig {
  // Android emulator → 10.0.2.2 reaches your laptop.
  // Real phone → use your laptop's Wi-Fi IP, e.g. http://192.168.1.5:8000/api/voice
  static const String baseUrl = 'http://127.0.0.1:8000/api/voice';

  // Fixed Chennai location for now. We'll use the phone's GPS later.
  static const double lat = 13.0827;
  static const double lng = 80.2707;
}