import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/hive_service.dart';

/// Provides the current theme mode (dark/light).
final isDarkModeProvider = StateNotifierProvider<ThemeNotifier, bool>((ref) {
  return ThemeNotifier();
});

class ThemeNotifier extends StateNotifier<bool> {
  ThemeNotifier() : super(HiveService.isDarkMode);

  void toggle() {
    state = !state;
    HiveService.setDarkMode(state);
  }

  void setDarkMode(bool value) {
    state = value;
    HiveService.setDarkMode(value);
  }
}
