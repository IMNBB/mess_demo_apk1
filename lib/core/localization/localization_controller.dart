import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/localization/app_language.dart';

// Riverpod concept: StateProvider
// Selected language is small app state used by many screens. Riverpod lets
// only the widgets reading this provider rebuild, instead of rebuilding a full
// screen with setState.
final selectedLanguageProvider = StateProvider<AppLanguage>((ref) {
  return AppLanguage.english;
});
