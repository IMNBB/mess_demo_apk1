enum AppLanguage {
  english('en', 'English'),
  hindi('hi', 'Hindi'),
  marathi('mr', 'Marathi');

  const AppLanguage(this.code, this.label);

  final String code;
  final String label;
}
