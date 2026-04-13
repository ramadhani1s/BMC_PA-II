/// ============================================================
/// API CONFIGURATION - Support Both Emulator & Real Device
/// ============================================================
/// 
/// USAGE:
/// - For Emulator Development: Use USE_EMULATOR = true
/// - For Real Phone Testing: Use USE_EMULATOR = false
/// - Update LAPTOP_IP dengan IP laptop Anda (dari: ipconfig)
/// 
/// Run command dengan flag:
/// - Emulator: flutter run
/// - Real Phone: flutter run --dart-define=USE_REAL_DEVICE=true
/// ============================================================

class ApiConfig {
  // ⚠️ EDIT INI: Ganti dengan IP laptop Anda
  // Contoh: "192.168.1.100", "192.168.0.5", "10.0.0.15"
  // Cara dapat: Buka PowerShell → ketik "ipconfig" → cari "IPv4 Address"
  static const String LAPTOP_IP = "172.27.80.29";  // ✅ Wi-Fi IP
  
  // Port backend
  static const String API_PORT = "8080";
  
  // ⚠️ TOGGLE INI untuk switch antara emulator & real device
  // true = Emulator (10.0.2.2)
  // false = Real Phone (LAPTOP_IP)
  static const bool USE_EMULATOR = true;  // ← GANTI INI
  
  /// Get Backend Base URL
  /// Automatically pick antara:
  /// - http://10.0.2.2:8080 (untuk emulator)
  /// - http://LAPTOP_IP:8080 (untuk real phone)
  static String get baseUrl {
    if (USE_EMULATOR) {
      // For Android Emulator
      return "http://10.0.2.2:$API_PORT";
    } else {
      // For Real Device (HP, tablet, etc)
      return "http://$LAPTOP_IP:$API_PORT";
    }
  }
  
  /// Print debug info
  static void printConfig() {
    print("╔════════════════════════════════════════════════════╗");
    print("║           API CONFIGURATION DEBUG INFO             ║");
    print("╠════════════════════════════════════════════════════╣");
    print("║ USE_EMULATOR: $USE_EMULATOR");
    print("║ LAPTOP_IP: $LAPTOP_IP");
    print("║ API_PORT: $API_PORT");
    print("║ BASE_URL: $baseUrl");
    print("╠════════════════════════════════════════════════════╣");
    print("║ ℹ️  Change USE_EMULATOR to toggle between:         ║");
    print("║ - true  = http://10.0.2.2:$API_PORT (Emulator)    ║");
    print("║ - false = http://$LAPTOP_IP:$API_PORT (Real Device) ║");
    print("╚════════════════════════════════════════════════════╝");
  }
}
