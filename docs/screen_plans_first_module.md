# Screen Plan: First UI Module

This plan covers the first Messwala UI module:

```text
WelcomeScreen
  -> SignInScreen
  -> SignUpScreen
  -> BusinessChoiceScreen
      -> AddMessStartScreen
      -> JoinMessStartScreen
```

## Audience Rule

The UI is designed for people who may not be highly educated or comfortable with complex apps.

Design decisions:

- Use simple words.
- Use large buttons.
- Use clear validation messages.
- Avoid fancy or confusing layouts.
- Keep every screen focused on one main action.
- Avoid too many choices at once.

## WelcomeScreen

Purpose:

- Welcome the user.
- Let user choose English, Hindi, or Marathi.
- Move to sign in or sign up.

Navigation:

- Sign in button opens `SignInScreen`.
- Create account button opens `SignUpScreen`.

Stateful parts:

- Selected language from Riverpod.

Stateless parts:

- Welcome header.
- Action buttons.

Reusable widgets:

- `PrimaryButton`
- `SecondaryButton`
- `LanguageSelector`
- `AppScaffold`

Screen-specific widgets:

- `WelcomeHeader`
- `WelcomeActions`

Validation needed:

- None.

## SignInScreen

Purpose:

- Existing user signs in with email and password.

Navigation:

- Successful local validation opens `BusinessChoiceScreen`.
- Create account link opens `SignUpScreen`.

Stateful parts:

- Form field controllers.
- Password visibility.
- Form validation.

Stateless parts:

- Auth header.
- Footer navigation.

Reusable widgets:

- `AppTextField`
- `PasswordField`
- `PrimaryButton`
- `AuthHeader`
- `AuthFooterAction`

Validation needed:

- Email is required.
- Email must have normal email format.
- Password is required.
- Password must be at least 8 characters.
- Password must include letters and numbers.

## SignUpScreen

Purpose:

- New user creates an account.

Navigation:

- Successful local validation opens `BusinessChoiceScreen`.
- Sign in link opens `SignInScreen`.

Stateful parts:

- Form field controllers.
- Password visibility.
- Form validation.

Stateless parts:

- Auth header.
- Footer navigation.

Reusable widgets:

- `AppTextField`
- `PasswordField`
- `PrimaryButton`
- `AuthHeader`
- `AuthFooterAction`

Validation needed:

- First name is required.
- First name must be at least 2 letters.
- First name can use letters and spaces only.
- Last name is required.
- Last name must be at least 2 letters.
- Last name can use letters and spaces only.
- Email is required.
- Email must have normal email format.
- Email local part must include at least one letter, so values like `123@gmail.com` are not accepted.
- Password is required.
- Password must be at least 8 characters.
- Password must include letters and numbers.

## BusinessChoiceScreen

Purpose:

- Ask whether the user wants to join a mess or add a mess.

Navigation:

- Join a Mess opens `JoinMessStartScreen`.
- Add a Mess opens `AddMessStartScreen`.

Stateful parts:

- None for first module.

Stateless parts:

- Header.
- Choice cards.

Reusable widgets:

- `AppScaffold`
- `BusinessChoiceCard`

Validation needed:

- None.

## AddMessStartScreen

Purpose:

- Placeholder start screen for owner/manager mess registration flow.
- Shows that the user is entering the Add Mess path.

Stateful parts:

- Temporary screen language can be added when the real form starts.

Stateless parts:

- Current placeholder content.

Validation needed:

- None in this placeholder.

## JoinMessStartScreen

Purpose:

- Placeholder start screen for customer joining flow.
- Shows that the user is entering the Join Mess path.

Stateful parts:

- None in this placeholder.

Stateless parts:

- Current placeholder content.

Validation needed:

- None in this placeholder.

## Demo App-Status Login Screens

Purpose:

- Test routing after login without API integration.
- Save dummy login/app-status output in `AppPreferences`.
- Verify owner and customer status screens before backend integration.

Demo credentials:

```text
owner.pending@messwala.com / Password123 -> MessReviewScreen
owner.verified@messwala.com / Password123 -> OwnerDashboardScreen
customer.pending@messwala.com / Password123 -> JoinRequestPendingScreen
customer.active@messwala.com / Password123 -> CustomerDashboardScreen
```

Stored local data:

```text
hasSignedUp
email
firstName
lastName
userId
userRole
nextScreen
messId
messName
messIsVerified
verificationStatus
activeMembershipCount
pendingRequestCount
packageType
```

Notes:

- These demo logins do not call any API.
- When API integration starts, `DemoLoginProfile` should be replaced by the real `/auth/app-status` response mapping.
