import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sync_wallet/features/auth/services/auth_service.dart';
import 'package:sync_wallet/features/auth/services/user_service.dart';
import 'package:sync_wallet/features/auth/models/user_model.dart';
// AppStrings import removed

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
    // Updated fallback value to support new UserModel fields (username instead of studentNumber)
    registerFallbackValue(
      UserModel(uid: '1', email: 'a', displayName: 'b', username: 'c'),
    );
  });

  group('AuthService', () {
    // signIn test updated: It no longer throws exception for email domain
    test('signIn should call firebase auth signIn with valid email', () async {
      final email = 'test@gmail.com'; // Any email is now valid
      final password = 'password123';

      when(
        () => mockAuth.signInWithEmailAndPassword(
          email: email,
          password: password,
        ),
      ).thenAnswer((_) async => MockUserCredential());

      // Mock getUser to prevent null exception during sync logic, or let it run
      when(() => mockUserService.getUser(any())).thenAnswer((_) async => null);
      when(() => mockUserService.createUser(any())).thenAnswer((_) async {});

      // Must mock User since credential.user is accessed
      final mockCredential = MockUserCredential();
      final mockUser = MockUser();
      when(
        () => mockAuth.signInWithEmailAndPassword(
          email: email,
          password: password,
        ),
      ).thenAnswer((_) async => mockCredential);
      when(() => mockCredential.user).thenReturn(mockUser);
      when(() => mockUser.uid).thenReturn('uid123');
      when(() => mockUser.displayName).thenReturn('Test User');

      await authService.signIn(email, password);

      verify(
        () => mockAuth.signInWithEmailAndPassword(
          email: email,
          password: password,
        ),
      ).called(1);
    });

    test(
      'signUp should create user and save to firestore with username',
      () async {
        final email = 'test@example.com';
        final password = 'password123';
        final name = 'Test User';
        final username = 'testuser';
        final mockCredential = MockUserCredential();
        final mockUser = MockUser();

        when(
          () => mockUserService.isUsernameTaken(username),
        ).thenAnswer((_) async => false);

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
          username: username,
        );

        verify(
          () => mockAuth.createUserWithEmailAndPassword(
            email: email,
            password: password,
          ),
        ).called(1);
        verify(() => mockUserService.createUser(any())).called(1);
      },
    );

    test('signUp should throw error if username is taken', () async {
      final email = 'test@example.com';
      final password = 'password123';
      final name = 'Test User';
      final username = 'takenuser';

      when(
        () => mockUserService.isUsernameTaken(username),
      ).thenAnswer((_) async => true);

      expect(
        () => authService.signUp(
          email: email,
          password: password,
          name: name,
          username: username,
        ),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Username is already taken'),
          ),
        ),
      );

      verifyNever(
        () => mockAuth.createUserWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      );
    });
  });
}
