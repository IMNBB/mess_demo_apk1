import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';

/// Turns any error from the API layer into the text a screen shows. Connectivity and
/// session errors use the translated strings; every other server error shows the
/// server's own `message`.
String apiErrorText(Object error, AppLocalizations localizations) {
  if (error is NetworkException) {
    return localizations.text('auth.serverUnreachable');
  }
  if (error is SessionExpiredException) {
    return localizations.text('auth.sessionExpired');
  }
  if (error is ApiException) {
    // A 422 with several errors: one readable line each.
    if (error.errorMessages.length > 1) {
      return error.errorMessages.join('\n');
    }
    return error.message;
  }
  return error.toString().replaceFirst('Exception: ', '');
}
