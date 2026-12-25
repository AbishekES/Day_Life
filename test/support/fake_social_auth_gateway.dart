import 'dart:async';

import 'package:daylife/state/social_auth_gateway.dart';

/// Configurable in-memory [SocialAuthGateway] for provider/widget tests.
class FakeSocialAuthGateway implements SocialAuthGateway {
  Set<SocialProvider> nativeProviders = {
    SocialProvider.google,
    SocialProvider.apple,
  };

  SocialCredential? googleCredential = const SocialCredential(
    idToken: 'google-id-token',
    accessToken: 'google-access-token',
  );
  SocialCredential? appleCredential = const SocialCredential(
    idToken: 'apple-id-token',
  );

  Object? googleError;
  Object? appleError;

  Completer<void>? googleGate;
  Completer<void>? appleGate;

  int googleCalls = 0;
  int appleCalls = 0;

  @override
  bool supportsNative(SocialProvider provider) =>
      nativeProviders.contains(provider);

  @override
  Future<SocialCredential?> signInWithGoogle() async {
    googleCalls++;
    if (googleGate != null) await googleGate!.future;
    if (googleError != null) throw googleError!;
    return googleCredential;
  }

  @override
  Future<SocialCredential?> signInWithApple() async {
    appleCalls++;
    if (appleGate != null) await appleGate!.future;
    if (appleError != null) throw appleError!;
    return appleCredential;
  }
}
