import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/localization/app_language.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';

class LanguageSelector extends ConsumerWidget {
  const LanguageSelector({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(999),
      ),
      child: DropdownButton<AppLanguage>(
        value: selectedLanguage,
        underline: const SizedBox.shrink(),
        borderRadius: BorderRadius.circular(AppRadius.chip),
        icon: const Padding(
          padding: EdgeInsets.only(left: 4),
          child: Icon(Icons.language_rounded, color: AppColors.primary, size: 20),
        ),
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        items: AppLanguage.values.map((language) {
          return DropdownMenuItem<AppLanguage>(
            value: language,
            child: Text(language.label),
          );
        }).toList(),
        onChanged: (language) {
          if (language == null) {
            return;
          }
          // Riverpod concept: ref.read(...notifier).state
          // We update provider state from the dropdown. Only widgets watching
          // selectedLanguageProvider rebuild, so this stays lighter than setState
          // on the whole app or passing callbacks through many widgets.
          ref.read(selectedLanguageProvider.notifier).state = language;
        },
        hint: Text(label),
      ),
    );
  }
}
