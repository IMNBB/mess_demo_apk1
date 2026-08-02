# Messwala Flutter Project Structure

This document is the working structure plan for the Messwala Flutter UI. Update it before adding or changing major screens so the codebase stays easy to understand.

## Goals

- Keep features separated by business flow.
- Keep reusable UI in shared core widgets.
- Keep screen-specific widgets close to the screen they support.
- Keep app-wide setup such as theme, routing, environment, localization, and constants outside feature folders.
- Avoid placing all screens, widgets, services, and models in broad global folders.

## Proposed Structure

```text
lib/
  main.dart
  main_dev.dart
  main_prod.dart

  app/
    messwala_app.dart
    app_router.dart
    app_theme.dart
    app_colors.dart
    app_typography.dart
    app_spacing.dart

  core/
    constants/
      app_constants.dart
      asset_constants.dart
      route_constants.dart

    environment/
      app_environment.dart
      env_config.dart

    localization/
      app_localizations.dart
      localization_controller.dart
      supported_locales.dart

    network/
      api_client.dart
      api_endpoints.dart
      api_exception.dart

    storage/
      local_storage.dart
      secure_storage.dart
      storage_keys.dart

    utils/
      validators.dart
      formatters.dart
      responsive.dart

    widgets/
      buttons/
        primary_button.dart
        secondary_button.dart
      fields/
        app_text_field.dart
        password_field.dart
      layout/
        app_scaffold.dart
        app_safe_area.dart
      feedback/
        loading_view.dart
        error_view.dart
        empty_view.dart

  features/
    onboarding/
      presentation/
        screens/
          welcome_screen.dart
        widgets/
          welcome_header.dart
          welcome_actions.dart
          language_selector.dart
        state/
          welcome_state.dart

    auth/
      data/
        auth_repository.dart
        auth_remote_data_source.dart
      models/
        auth_user_model.dart
        sign_in_request_model.dart
        sign_up_request_model.dart
      presentation/
        screens/
          sign_in_screen.dart
          sign_up_screen.dart
        widgets/
          auth_header.dart
          auth_form.dart
          auth_footer_action.dart
        state/
          auth_controller.dart
          auth_state.dart

    business_choice/
      presentation/
        screens/
          business_choice_screen.dart
        widgets/
          business_choice_header.dart
          business_choice_card.dart
        state/
          business_choice_state.dart

    add_mess/
      models/
        add_mess_request_model.dart
        mess_address_model.dart
        mess_timing_model.dart
      presentation/
        screens/
          add_mess_start_screen.dart
        widgets/
        state/

    join_mess/
      models/
        mess_search_model.dart
        join_mess_request_model.dart
      presentation/
        screens/
          join_mess_start_screen.dart
        widgets/
        state/
```

## Asset Structure

```text
assets/
  translations/
    en.json
    hi.json
    mr.json

  images/
  icons/
```

## Naming Rules

- Screen files end with `_screen.dart`.
- Reusable component files end with the component name, such as `primary_button.dart`.
- State controllers end with `_controller.dart`.
- State value objects end with `_state.dart`.
- Request/response models should be explicit, such as `sign_up_request_model.dart`.

## When To Create A New File

Create a separate widget file when:

- A screen section has its own layout or responsibility.
- The widget is reused in more than one place.
- The widget is likely to change independently later.
- The screen file is becoming hard to scan.

Keep a widget inside the screen file when:

- It is tiny.
- It is only used once.
- It does not have its own meaningful responsibility.

