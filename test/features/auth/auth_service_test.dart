import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sync_wallet/features/auth/services/auth_service.dart';
import 'package:sync_wallet/features/auth/services/user_service.dart';
import 'package:sync_wallet/features/auth/models/user_model.dart'; // Import UserModel

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUserCredential extends Mock implements UserCredential {}

class MockUser extends Mock implements User {}

class MockUserService extends Mock implements UserService {}

void main() {
  late MockFirebaseAuth mockAuth;
  late MockUserService mockUserService;
  late AuthService authService;

  setUp(() {
    mockAuth = MockFirebaseAuth();
    mockUserService = MockUserService();
    authService = AuthService(
      firebaseAuth: mockAuth,
      userService: mockUserService,
    );
    registerFallbackValue(
      UserModel(uid: '1', email: 'a', displayName: 'b', studentNumber: 'c'),
    ); // Register fallback
  });

  group('AuthService', () {
    test('signIn should throw exception for invalid email domain', () async {
      expect(
        () => authService.signIn('test@gmail.com', 'password'),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Invalid email domain'),
          ),
        ),
      );
    });

    test('signIn should call firebase auth signIn with valid email', () async {
      final email = 'student@ogr.sdu.edu.tr';
      final password = 'password123';

      when(
        () => mockAuth.signInWithEmailAndPassword(
          email: email,
          password: password,
        ),
      ).thenAnswer((_) async => MockUserCredential());

      await authService.signIn(email, password);

      verify(
        () => mockAuth.signInWithEmailAndPassword(
          email: email,
          password: password,
        ),
      ).called(1);
    });

    test('signUp should create user and save to firestore', () async {
      final email = 'student@ogr.sdu.edu.tr';
      final password = 'password123';
      final name = 'Student Name';
      final studentNo = '123456';
      final mockCredential = MockUserCredential();
      final mockUser = MockUser();

      when(() => mockCredential.user).thenReturn(mockUser);
      when(() => mockUser.uid).thenReturn('uid123');
      when(
        () => mockAuth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        ),
      ).thenAnswer((_) async => mockCredential);
      when(() => mockUserService.createUser(any())).thenAnswer((_) async {});

      await authService.signUp(
        email: email,
        password: password,
        name: name,
        studentNumber: studentNo,
      );

      verify(
        () => mockAuth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        ),
      ).called(1);
      verify(() => mockUserService.createUser(any())).called(1);
    });
  });
}
