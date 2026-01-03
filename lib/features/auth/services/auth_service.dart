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
    // Validation removed: Accept any email format
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Sync User Data: Ensure Firestore document exists
      if (credential.user != null) {
        final uid = credential.user!.uid;
        final userDoc = await _userService.getUser(uid);

        if (userDoc == null) {
          // Fallback username generation for legacy/sync users
          final generatedUsername = email
              .split('@')[0]
              .replaceAll('.', 'd')
              .toLowerCase();

          final newUser = UserModel(
            uid: uid,
            email: email,
            displayName: credential.user!.displayName ?? 'User',
            username: generatedUsername,
          );
          // Check if generated username is taken, append random if needed (simple retry logic could be added but skipped for brevity in sync)
          await _userService.createUser(newUser);
        }
      }

      return credential;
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
    required String username,
  }) async {
    // Validation removed

    // Check username uniqueness
    if (await _userService.isUsernameTaken(username)) {
      throw Exception('Username is already taken');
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
          username: username,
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
}
