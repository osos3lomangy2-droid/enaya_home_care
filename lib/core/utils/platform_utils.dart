import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

/// Utility class for platform capability detection
class AppPlatformUtils {
  /// Checks whether Google Maps native SDK / Web plugin is supported on the current running platform.
  /// Supported: Android, iOS, and Web.
  /// Not supported (needs canvas fallback): Windows desktop, macOS desktop, Linux desktop, and Widget Tests.
  static bool get isGoogleMapsSupported {
    if (const bool.fromEnvironment('FLUTTER_TEST')) return false;
    if (kIsWeb) return true;
    return Platform.isAndroid || Platform.isIOS;
  }
}
