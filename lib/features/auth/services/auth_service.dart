import 'package:firebase_auth/firebase_auth.dart';
import 'package:sync_wallet/features/auth/models/user_model.dart';
import 'package:sync_wallet/features/auth/services/user_service.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth;
  final UserService _userService;

  AuthService({FirebaseAuth? firebaseAuth, UserService? userService})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
      _userService = userService ?? UserService();

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  Future<UserCredential> signIn(String email, String password) async {
    if (!_isValidEmail(email)) {
      throw Exception('Invalid email domain. Must be @ogr.sdu.edu.tr');
    }
    try {
      return await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Login failed');
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String name,
    required String studentNumber,
  }) async {
    if (!_isValidEmail(email)) {
      throw Exception('Invalid email domain. Must be @ogr.sdu.edu.tr');
    }
    if (studentNumber.trim().isEmpty) {
      throw Exception('Student number cannot be empty');
    }

    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        final newUser = UserModel(
          uid: credential.user!.uid,
          email: email,
          displayName: name,
          studentNumber: studentNumber,
        );
        await _userService.createUser(newUser);
      }

      return credential;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Registration failed');
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  bool _isValidEmail(String email) {
    return email.trim().endsWith('@ogr.sdu.edu.tr');
  }
}
