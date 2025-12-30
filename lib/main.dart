import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sync_wallet/features/auth/services/auth_service.dart';
import 'package:sync_wallet/features/auth/services/user_service.dart';
import 'package:sync_wallet/features/auth/views/login_view.dart';
import 'package:sync_wallet/features/core/theme/app_theme.dart';
import 'package:sync_wallet/features/home/views/home_view.dart';
import 'package:sync_wallet/features/personal/services/transaction_service.dart';
import 'package:sync_wallet/features/social/services/friend_service.dart';
import 'package:sync_wallet/features/social/services/shared_expense_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system, // Follows device setting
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
        return Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Hero(
                  tag: 'app_logo',
                  child: Icon(
                    Icons.account_balance_wallet_rounded,
                    size: 80,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 24),
                const CircularProgressIndicator(),
              ],
            ),
          ),
        );
      },
    );
  }
}
