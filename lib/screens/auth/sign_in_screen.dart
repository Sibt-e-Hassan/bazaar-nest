import 'package:flutter/material.dart';
import 'package:shop_pandaa/app.dart';
import 'package:shop_pandaa/theme/app_theme.dart';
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

  void _goHome() {
    Navigator.of(context).pushReplacementNamed(ShoppandaApp.mainRoute);
  }

  void _validateAndSignIn() {
    if (_email.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter the email for your account first.')),
      );
      return;
    }
    _goHome();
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
                      PrimaryButton(label: 'Sign in', onPressed: _validateAndSignIn),
                      const DividerOr(),
                      AuthLinksRow(
                        onForgotPassword: () {},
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
                  onLegalCenter: () => Navigator.of(context).pushNamed(
                    ShoppandaApp.mainRoute,
                    arguments: {'tab': 2, 'legal': true},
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
