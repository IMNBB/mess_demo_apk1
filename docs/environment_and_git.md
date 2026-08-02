# Environment, Profiling, And Git Safety

Messwala should be developed with separate development and production entry points.

## Entry Points

```text
lib/main_dev.dart
lib/main_prod.dart
```

Development run:

```bash
flutter run -t lib/main_dev.dart
```

Production build:

```bash
flutter build apk -t lib/main_prod.dart --release
```

## Environment Files

Recommended files:

```text
lib/core/environment/app_environment.dart
lib/core/environment/env_config.dart
```

Development can use:

- Development API base URL.
- Debug logs.
- Test-only flags.

Production can use:

- Production API base URL.
- Reduced logs.
- Secure release behavior.

## Profiling And Build Modes

Development:

- Used for fast coding and debugging.
- Debug tools enabled.

Profile:

- Used for performance testing.
- Closer to release behavior while still allowing profiling.

Release:

- Used for production distribution.
- Optimized build.

Useful commands:

```bash
flutter run --profile -t lib/main_prod.dart
flutter build apk --release -t lib/main_prod.dart
```

## GitIgnore Notes

Before GitHub integration, make sure sensitive and generated files are ignored.

Recommended ignore list:

```gitignore
.env
.env.*
*.keystore
*.jks
key.properties
android/key.properties
android/app/google-services.json
ios/Runner/GoogleService-Info.plist
.dart_tool/
build/
.idea/
.vscode/
*.iml
*.log
```

Note:

- Some teams commit Firebase config files intentionally.
- For Messwala, default to keeping credentials and signing files out of GitHub until we decide otherwise.

