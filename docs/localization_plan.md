# Localization Plan

Messwala should support users who prefer English, Hindi, or Marathi.

## Supported Languages

```text
English: en
Hindi: hi
Marathi: mr
```

## Default Language

- English is the default language.
- Do not auto-detect the phone language for now.

## Where Language Can Change

Before login:

- Welcome screen should allow language selection.
- This helps new users understand sign in and sign up choices.

During forms:

- Certain important forms should allow temporary language support for that screen.
- Example: a mess owner filling `AddMessStartScreen` can switch the form language while completing the mess registration flow.

After login:

- Settings should allow changing the global app language.
- The selected language should apply across the whole application after it is saved.

## Temporary Screen Language vs Global Language

Temporary screen language:

- Used only for the current screen or current form flow.
- Does not permanently change the app language.
- Useful while a user is filling a form and needs help in Hindi or Marathi.

Global language:

- Saved in local storage.
- Applies to the whole app.
- Managed from settings after login.

## Translation Files

```text
assets/translations/en.json
assets/translations/hi.json
assets/translations/mr.json
```

## Translation Key Style

Use structured keys:

```text
welcome.title
welcome.subtitle
welcome.signIn
welcome.signUp
auth.email
auth.password
businessChoice.title
businessChoice.joinMess
businessChoice.addMess
addMess.title
joinMess.title
```

## Hardcoding Rule

Avoid hardcoded user-facing text inside widgets. Use translation keys for labels, buttons, errors, hints, and screen titles.

Temporary developer comments and internal constants do not need localization.

