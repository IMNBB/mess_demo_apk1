# Screen Design Rules

Before coding any screen, write a short screen plan. The goal is to decide state, reusable widgets, and file boundaries before implementation.

## Screen Planning Template

```text
Screen:

Purpose:

Navigation:

Stateful parts:

Stateless parts:

Reusable widgets:

Screen-specific widgets:

Models needed:

Validation needed:

Localization keys:

Notes:
```

## Stateful vs Stateless Rule

Use `StatelessWidget` when:

- The widget only displays data from props/providers.
- The widget does not own input, animation, selected tab, loading, or temporary UI state.
- The state is handled by Riverpod or another controller.

Use `ConsumerWidget` or `ConsumerStatefulWidget` with Riverpod when:

- The widget needs to watch providers.
- The widget needs app state such as language, auth status, selected mess, loading, or errors.
- The widget needs local lifecycle work plus provider access.

Use `StatefulWidget` only when:

- The state is truly local to that widget.
- The state does not need to be shared.
- Examples: animation controller, text field focus handling, local obscure password toggle if not managed by a controller.

## Reusable Widget Rule

Create a shared reusable widget when:

- The same UI pattern appears on two or more screens.
- The style must stay consistent across the app.
- The component has a clear job.

Examples:

- `PrimaryButton`
- `SecondaryButton`
- `AppTextField`
- `PasswordField`
- `LanguageSelector`
- `BusinessChoiceCard`
- `LoadingView`
- `ErrorView`
- `EmptyView`

## Screen-Specific Widget Rule

Create a screen-specific widget when:

- It belongs only to one feature.
- It is large enough to make the screen file noisy.
- It represents a meaningful part of the screen.

Example for welcome:

```text
welcome_screen.dart
welcome_header.dart
welcome_actions.dart
language_selector.dart
```

## Performance Rules

- Keep rebuild areas small.
- Keep large screens split into smaller widgets.
- Do not make the full screen stateful if only one component changes.
- Prefer provider-based state for business state.
- Use `const` constructors wherever possible.
- Avoid heavy work inside `build`.
- Keep image sizes optimized.

## Implementation Rule

Do not start coding a screen until its screen plan is written or discussed.

