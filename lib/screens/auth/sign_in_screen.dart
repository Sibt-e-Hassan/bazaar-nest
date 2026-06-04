import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shop_pandaa/app.dart';
import 'package:shop_pandaa/screens/account/legal_center_screen.dart';
import 'package:shop_pandaa/theme/app_theme.dart';
import 'package:shop_pandaa/utils/auth_messages.dart';
import 'package:shop_pandaa/widgets/app_card.dart';
import 'package:shop_pandaa/widgets/auth_extras.dart';
import 'package:shop_pandaa/widgets/brand_header.dart';
import 'package:shop_pandaa/widgets/gradient_scaffold.dart';
import 'package:shop_pandaa/widgets/outlined_field.dart';
import 'package:shop_pandaa/widgets/primary_button.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isLoading = false;

  Future<void> _validateAndSignIn() async {
    final email = _email.text.trim();
    final password = _password.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter both email and password.')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyAuthErrorMessage(e))),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyGenericAuthError(e))),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingLg),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 16),
                const BrandHeaderCenter(),
                const SizedBox(height: 8),
                AppCard(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      OutlinedField(
                        label: 'Email',
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: Icons.mail_outline,
                      ),
                      const SizedBox(height: 16),
                      OutlinedField(
                        label: 'Password',
                        controller: _password,
                        obscureText: true,
                        showToggle: true,
                        prefixIcon: Icons.lock_outline,
                      ),
                      const SizedBox(height: 20),
                      PrimaryButton(
                        label: 'Sign in',
                        isLoading: _isLoading,
                        onPressed: _isLoading ? () {} : () => _validateAndSignIn(),
                      ),
                      const DividerOr(),
                      AuthLinksRow(
                        onForgotPassword: () => Navigator.of(context).pushNamed(
                          ShoppandaApp.forgotPasswordRoute,
                          arguments: _email.text.trim(),
                        ),
                        onCreateAccount: () => Navigator.of(context).pushNamed(
                          ShoppandaApp.createAccountRoute,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: GestureDetector(
                          onTap: () => Navigator.of(context).pushNamed(
                            ShoppandaApp.createAccountRoute,
                          ),
                          child: Text('New user? Create account', style: AppTheme.link),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                LegalBlock(
                  onLegalCenter: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LegalCenterScreen()),
                  ),
                ),
                const FooterLegal(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
