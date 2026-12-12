import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuth {
  final GoogleSignIn _googleSignIn;

  GoogleAuth({required this._googleSignIn});

  Future<OAuthCredential?> signInWithGoogle() async {
      await _googleSignIn.initialize(
        serverClientId: GoogleConfig.serverClientId,
      );

      final account =
          await _googleSignIn.attemptLightweightAuthentication() ??
          await _googleSignIn.authenticate();

      final googleAuth = account.authentication;

      final clientAuth = await _googleSignIn.authorizationClient
          .authorizationForScopes(['email', 'profile']);

      return GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: clientAuth?.accessToken,
      );
    }
}

abstract final class GoogleConfig {
  static const serverClientId =
      '1005372731712-6jg9il9ed1jcd5d6dhg17ojeq5cfqb6r.apps.googleusercontent.com';
}
