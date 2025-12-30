import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sync_wallet/features/auth/services/auth_service.dart';
import 'package:sync_wallet/features/auth/services/user_service.dart';
import 'package:sync_wallet/features/auth/views/login_view.dart';
import 'package:sync_wallet/features/home/views/home_view.dart';
import 'package:sync_wallet/features/personal/services/transaction_service.dart';
import 'package:sync_wallet/features/social/services/friend_service.dart';
import 'package:sync_wallet/features/social/services/shared_expense_service.dart';
// import 'package:sync_wallet/firebase_options.dart'; // Uncomment when configured

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Note: default_firebase_options.dart is likely missing, so we use a try-catch or explicit config check
  // For the prompt's sake, we assume user adds it or we use a placeholder init for now if needed.
  // Ideally: await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Falling back to basic init for now to allow compiling (will fail at runtime without config).
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase init failed (expected if config missing): $e');
  }

  runApp(const SyncWalletApp());
}

class SyncWalletApp extends StatelessWidget {
  const SyncWalletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<UserService>(create: (_) => UserService()),
        ProxyProvider<UserService, AuthService>(
          update: (_, userService, prev) =>
              AuthService(userService: userService),
        ),
        Provider<TransactionService>(create: (_) => TransactionService()),
        Provider<FriendService>(create: (_) => FriendService()),
        Provider<SharedExpenseService>(create: (_) => SharedExpenseService()),
      ],
      child: MaterialApp(
        title: 'Sync Wallet',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.grey[50],
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            elevation: 0,
            iconTheme: IconThemeData(color: Colors.black),
            titleTextStyle: TextStyle(
              color: Colors.black,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    return StreamBuilder(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.active) {
          final user = snapshot.data;
          if (user == null) {
            return const LoginView();
          }
          return const HomeView();
        }
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
