import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:bazaarnest/screens/auth/sign_in_screen.dart';
import 'package:bazaarnest/screens/shell/main_shell.dart';
import 'package:bazaarnest/theme/app_colors.dart';
import 'package:bazaarnest/utils/firestore_seed.dart';
import 'package:bazaarnest/widgets/gradient_scaffold.dart';

/// Restores Firebase session on launch and switches between sign-in and main app.
/// On first run (empty Firestore), automatically seeds the BazaarNest demo catalog.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _seeding = true;

  @override
  void initState() {
    super.initState();
    _autoSeed();
  }

  Future<void> _autoSeed() async {
    try {
      await FirestoreSeed.seedbazaarnestCatalog(onlyIfEmpty: true);
    } catch (e) {
      debugPrint('AutoSeed skipped or failed: $e');
    } finally {
      if (mounted) setState(() => _seeding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_seeding) {
      return const GradientScaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const GradientScaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        if (snapshot.hasData) {
          return const MainShell();
        }

        return const SignInScreen();
      },
    );
  }
}
