# State Management Decision

The user has experience with `setState` and wants to learn a stronger Flutter state-management approach.

## Recommendation

Use Riverpod from the beginning.

## Why Riverpod Fits Messwala

- It works well with feature-first architecture.
- It keeps screens mostly stateless.
- It makes auth, language, selected mess, package state, wallet state, and loading/error state easier to manage.
- It is easier to test than scattered `setState`.
- It avoids passing state through many widget constructors.

## Where `setState` Is Still Acceptable

Use `setState` for tiny local UI behavior only when the value does not matter outside that widget.

Examples:

- Password visibility toggle.
- Local animation state.
- Temporary expansion state.

Do not use `setState` for:

- Auth session.
- Selected language.
- API loading state.
- Joined mess data.
- Wallet or package data.
- Form submission state.

## Riverpod Learning Path

Start with:

- `ProviderScope`
- `Provider`
- `StateProvider`
- `NotifierProvider` or `AsyncNotifierProvider`
- `ConsumerWidget`
- `ConsumerStatefulWidget`

Then use:

- Repository providers.
- Controller providers.
- Async loading/error states.
- Provider overrides for testing.

## Learning Comments Rule

Because this project is also being used to learn Riverpod, add short learning comments when introducing Riverpod code.

Each important Riverpod usage should explain:

- What the Riverpod concept is called.
- Why it is used in this screen or feature.
- Why it is better than using `setState` for that specific case.

Example:

```dart
// Riverpod concept: StateProvider
// Used here because selected language is small state that can be read by
// multiple widgets without rebuilding the whole screen with setState.
final selectedLanguageProvider = StateProvider<Locale>((ref) {
  return const Locale('en');
});
```

Keep comments useful and short. Do not comment every line. Comment the Riverpod concept when it first appears or when it teaches a new pattern.

## Future Comparison With BLoC

BLoC is also strong, but for this project Riverpod is a better first production state-management step because it has less boilerplate and works cleanly with small feature modules.
