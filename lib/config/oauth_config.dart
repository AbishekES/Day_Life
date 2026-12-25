/// Build-time configuration for Google / Apple social sign-in.
///
/// Pass values with `--dart-define`:
/// ```
/// flutter build apk --release \
///   --dart-define=GOOGLE_SERVER_CLIENT_ID=<web-client-id>.apps.googleusercontent.com
/// ```
///
/// * [googleServerClientId] — the *Web application* OAuth client ID from
///   Google Cloud. Required on Android so Google returns an ID token.
/// * [googleIosClientId] — the *iOS* OAuth client ID. Required on iOS/macOS.
/// * [oauthRedirectUrl] — deep link Supabase redirects to after the browser
///   OAuth fallback (used for Apple on Android and Google on web/desktop).
///   Must also be listed under Authentication → URL Configuration → Redirect
///   URLs in the Supabase dashboard.
class OAuthConfig {
  OAuthConfig._();

  static const String googleServerClientId =
      String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');
  static const String googleIosClientId =
      String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');
  static const String oauthRedirectUrl = String.fromEnvironment(
    'OAUTH_REDIRECT_URL',
    defaultValue: 'com.daylife.app://login-callback',
  );
}
