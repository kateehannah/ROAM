import 'package:supabase_flutter/supabase_flutter.dart';

/// Holds compile-time Supabase configuration injected via `--dart-define`.
class SupabaseConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;

  static bool _initialized = false;
  static bool get isInitialized => _initialized;

  /// Initializes Supabase when `SUPABASE_URL` and `SUPABASE_ANON_KEY` are set.
  static Future<void> initialize() async {
    if (!isConfigured || _initialized) return;

    await Supabase.initialize(
      url: url,
      publishableKey: anonKey,
    );
    _initialized = true;
  }
}
