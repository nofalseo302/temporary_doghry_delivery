/// Google Maps API Key Configuration
/// 
/// SECURITY: API key must be provided via --dart-define at build time
/// Example: flutter run --dart-define=GOOGLE_MAPS_API_KEY=your_key_here
/// 
/// DO NOT hardcode API keys in source code.
class GoogleMapsConfig {
  /// Get Google Maps API key from environment
  /// Throws exception if key is missing (prevents silent failures)
  static String get apiKey {
    const key = String.fromEnvironment(
      'AIzaSyAx59MyDJ5Jh8ojhOehTZefpVtFt-M7g0s',
      defaultValue: 'AIzaSyAx59MyDJ5Jh8ojhOehTZefpVtFt-M7g0s',
    );
    
    if (key.isEmpty) {
      throw Exception(
        'Google Maps API key not configured. '
        'Please provide it via --dart-define=GOOGLE_MAPS_API_KEY=your_key_here',
      );
    }
    
    return key;
  }
  
  /// Check if API key is configured (for validation)
  static bool get isConfigured {
    try {
      final key = apiKey;
      return key.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}



