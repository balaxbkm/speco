import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Loaded before the first frame and supplied in `main`.
final prefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override prefsProvider in main'),
);
