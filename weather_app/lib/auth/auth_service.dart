// lib/auth/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart'; // Make sure this is imported
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static Future<UserCredential?> signInWithGoogle() async {
    // This try-catch block is our error detector.
    try {
      // 1. Trigger the Google authentication flow.
      final GoogleSignInAccount? gUser = await GoogleSignIn().signIn();

      // 2. Check if the user cancelled the flow.
      if (gUser == null) {
        debugPrint('Google Sign-In was cancelled by the user.');
        return null; // The user closed the pop-up.
      }

      // 3. Obtain the auth details from the request.
      final GoogleSignInAuthentication gAuth = await gUser.authentication;

      // 4. Create a new credential for Firebase.
      final credential = GoogleAuthProvider.credential(
        accessToken: gAuth.accessToken,
        idToken: gAuth.idToken,
      );

      debugPrint('Google Sign-In successful, now signing into Firebase...');
      // 5. Sign in to Firebase with the credential.
      return await FirebaseAuth.instance.signInWithCredential(credential);
    } catch (e) {
      // THIS WILL NOW CATCH THE ERROR AND PRINT IT!
      debugPrint('Error during Google Sign-In: $e');
      // For example, you might see "PlatformException(sign_in_failed, ...)"
      // Or an error about your configuration.
      return null;
    }
  }

  static Future<void> signOut() async {
    await GoogleSignIn().signOut();
    await FirebaseAuth.instance.signOut();
  }
}
