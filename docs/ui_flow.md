# Messwala UI Flow

This document describes the first UI module before implementation.

## First Module

```text
WelcomeScreen
  -> SignInScreen
  -> SignUpScreen
  -> BusinessChoiceScreen
      -> AddMessStartScreen
      -> JoinMessStartScreen
```

## Welcome Screen

Purpose:

- Introduce Messwala.
- Let the user continue to sign in or sign up.
- Let the user choose language before login.

Initial language:

- English by default.
- Do not auto-detect phone language for now.

Supported languages:

- English
- Hindi
- Marathi

## Authentication Screens

Sign in:

- Existing user enters email and password.
- Successful sign in goes to `BusinessChoiceScreen` unless the backend later tells us the user already has a saved business role or joined mess.

Sign up:

- New user enters required registration details.
- Successful sign up goes to `BusinessChoiceScreen`.

## Business Choice Screen

Purpose:

- Ask the user what they want to do next.

Options:

- Join a Mess
- Add a Mess

Recommended name:

- `BusinessChoiceScreen`

Reason:

- The screen is not the business itself. It lets the user choose a business path.

## Add Mess Flow

Purpose:

- Used by a mess owner or manager who wants to register their mess on Messwala.

Initial placeholder screen:

- `AddMessStartScreen`

Future fields may include:

- Mess name
- Owner details
- Address
- Contact number
- Food type
- Timings
- Monthly package information
- Flexible package information
- Rules and terms

## Join Mess Flow

Purpose:

- Used by a customer/member who wants to join an existing mess.

Initial placeholder screen:

- `JoinMessStartScreen`

Future options may include:

- Search by mess name
- Search by location
- Join using mess code
- View mess details
- Choose monthly or flexible plan
- Submit joining request

