import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:campusconnect/services/database_service.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  GoogleSignIn? _googleSignIn;

  GoogleSignIn _getGoogleSignIn() {
    if (_googleSignIn != null) return _googleSignIn!;

    const webClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
    if (kIsWeb && webClientId.isNotEmpty) {
      _googleSignIn = GoogleSignIn(clientId: webClientId);
    } else {
      _googleSignIn = GoogleSignIn();
    }
    return _googleSignIn!;
  }

  String _authErrorMessage(FirebaseAuthException error, {required bool isSignUp}) {
    switch (error.code) {
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'email-already-in-use':
        return 'This email is already in use. Try logging in instead.';
      case 'weak-password':
        return 'Your password is too weak. Use at least 6 characters.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'operation-not-allowed':
        return isSignUp
            ? 'Email/password sign up is disabled in Firebase. Enable it in Firebase Console > Authentication > Sign-in method.'
            : 'Email/password sign in is disabled in Firebase. Enable it in Firebase Console > Authentication > Sign-in method.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection and try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      default:
        return error.message ?? 'Authentication failed. Please try again.';
    }
  }

  // Auth change user stream
  Stream<User?> get user {
    return _auth.authStateChanges();
  }

  // Sign in with email and password
  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    try {
      final normalizedEmail = email.trim().toLowerCase();
      UserCredential result = await _auth.signInWithEmailAndPassword(email: normalizedEmail, password: password);
      
      // Ensure user document exists
      if (result.user != null) {
        await DatabaseService(uid: result.user!.uid).createUserIfNotExists(
          result.user!.displayName ?? 'Student',
          result.user!.email ?? email,
        );
      }
      
      debugPrint('AuthService: Sign in successful for ${result.user?.email}');
      return result.user;
    } on FirebaseAuthException catch (error) {
      debugPrint('AuthService: Sign in error [${error.code}]: ${error.message}');
      throw Exception(_authErrorMessage(error, isSignUp: false));
    } catch (error) {
      debugPrint('AuthService: Sign in unexpected error: $error');
      throw Exception('Authentication failed. Please try again.');
    }
  }

  // Register with email and password + extra fields
  Future<User?> registerWithEmailAndPassword(String email, String password, String name, String school, String department) async {
    try {
      final normalizedEmail = email.trim().toLowerCase();
      final normalizedName = name.trim();
      final normalizedSchool = school.trim();
      final normalizedDepartment = department.trim();

      UserCredential result = await _auth.createUserWithEmailAndPassword(email: normalizedEmail, password: password);
      User? user = result.user;
      
      // Create a new document for the user with the uid
      if (user != null) {
        await DatabaseService(uid: user.uid).updateUserData(
          normalizedName,
          normalizedSchool,
          normalizedDepartment,
          normalizedEmail,
        );
        debugPrint('AuthService: User registered and document created for ${user.email}');
      }
      
      return user;
    } on FirebaseAuthException catch (error) {
      debugPrint('AuthService: Registration error [${error.code}]: ${error.message}');
      throw Exception(_authErrorMessage(error, isSignUp: true));
    } catch (error) {
      debugPrint('AuthService: Registration unexpected error: $error');
      throw Exception('Could not create account. Please try again.');
    }
  }

  // Sign in with Google
  Future<User?> signInWithGoogle() async {
    try {
      final googleSignIn = _getGoogleSignIn();
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        debugPrint('AuthService: Google sign in cancelled');
        return null;
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Create a new credential
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Once signed in, return the UserCredential
      UserCredential result = await _auth.signInWithCredential(credential);
      User? user = result.user;

      if (user != null) {
        // Use createUserIfNotExists to handle both new and existing users
        await DatabaseService(uid: user.uid).createUserIfNotExists(
          user.displayName ?? 'Student',
          user.email ?? '',
        );
        debugPrint('AuthService: Google sign in successful for ${user.email}');
      }
      
      return user;
    } on FirebaseAuthException catch (error) {
      debugPrint('AuthService: Google sign in error [${error.code}]: ${error.message}');
      throw Exception(_authErrorMessage(error, isSignUp: false));
    } catch (error) {
      if (kIsWeb && error.toString().contains('ClientID not set')) {
        throw Exception(
          'Google Sign-In is not configured for web. Add a google-signin client ID meta tag in web/index.html or pass --dart-define=GOOGLE_WEB_CLIENT_ID=... when running.',
        );
      }
      debugPrint('AuthService: Google sign in error: $error');
      throw Exception('Google Sign In failed. Please try again.');
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      final normalizedEmail = email.trim().toLowerCase();
      await _auth.sendPasswordResetEmail(email: normalizedEmail);
      debugPrint('AuthService: Password reset email sent to $normalizedEmail');
    } on FirebaseAuthException catch (error) {
      debugPrint('AuthService: Password reset error [${error.code}]: ${error.message}');
      throw Exception(_authErrorMessage(error, isSignUp: false));
    } catch (error) {
      debugPrint('AuthService: Password reset unexpected error: $error');
      throw Exception('Could not send reset email. Please try again.');
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      if (_googleSignIn != null) {
        await _googleSignIn!.signOut();
      }
      await _auth.signOut();
      debugPrint('AuthService: Sign out successful');
    } catch (error) {
      debugPrint('AuthService: Sign out error: $error');
    }
  }
}
