import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:campusconnect/services/database_service.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Auth change user stream
  Stream<User?> get user {
    return _auth.authStateChanges();
  }

  // Sign in with email and password
  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(email: email, password: password);
      
      // Ensure user document exists
      if (result.user != null) {
        await DatabaseService(uid: result.user!.uid).createUserIfNotExists(
          result.user!.displayName ?? 'Student',
          result.user!.email ?? email,
        );
      }
      
      debugPrint('AuthService: Sign in successful for ${result.user?.email}');
      return result.user;
    } catch (error) {
      debugPrint('AuthService: Sign in error: $error');
      return null;
    }
  }

  // Register with email and password + extra fields
  Future<User?> registerWithEmailAndPassword(String email, String password, String name, String school, String department) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      User? user = result.user;
      
      // Create a new document for the user with the uid
      if (user != null) {
        await DatabaseService(uid: user.uid).updateUserData(name, school, department, email);
        debugPrint('AuthService: User registered and document created for ${user.email}');
      }
      
      return user;
    } catch (error) {
      debugPrint('AuthService: Registration error: $error');
      return null;
    }
  }

  // Sign in with Google
  Future<User?> signInWithGoogle() async {
    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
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
    } catch (error) {
      debugPrint('AuthService: Google sign in error: $error');
      return null;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
      debugPrint('AuthService: Sign out successful');
    } catch (error) {
      debugPrint('AuthService: Sign out error: $error');
    }
  }
}
