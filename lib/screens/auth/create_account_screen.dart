import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shop_pandaa/app.dart';
import 'package:shop_pandaa/theme/app_colors.dart';
import 'package:shop_pandaa/theme/app_theme.dart';
import 'package:shop_pandaa/widgets/app_card.dart';
import 'package:shop_pandaa/widgets/auth_extras.dart';
import 'package:shop_pandaa/widgets/brand_header.dart';
import 'package:shop_pandaa/widgets/gradient_scaffold.dart';
import 'package:shop_pandaa/widgets/outlined_field.dart';
import 'package:shop_pandaa/config/legal_urls.dart';
import 'package:shop_pandaa/widgets/legal_link.dart';
import 'package:shop_pandaa/widgets/primary_button.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  bool _termsAccepted = false;
  bool _analytics = false;
  bool _crashReports = false;

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isLoading = false;

  Future<void> _createAccount() async {
    if (!_termsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept Terms and Privacy Policy first.')),
      );
      return;
    }

    final fullName = _name.text.trim();
    final email = _email.text.trim();
    final password = _password.text.trim();

    if (fullName.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in name, email, and password.')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await credential.user?.updateDisplayName(fullName);

      if (credential.user != null) {
        await FirebaseFirestore.instance.collection('users').doc(credential.user!.uid).set({
          'fullName': fullName,
          'email': email,
          'analyticsOptIn': _analytics,
          'crashReportsOptIn': _crashReports,
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      if (!mounted) {
        return;
      }
      Navigator.of(context).pushReplacementNamed(ShoppandaApp.mainRoute);
    } on FirebaseAuthException catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message ?? 'Account creation failed.')));
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unexpected error while creating account.')));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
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
          child: Column(
            children: [
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  color: AppColors.text,
                ),
              ),
              const BrandHeaderCenter(
                subtitle: 'Create an account to browse markets and send inquiries.',
              ),
              AppCard(
                child: Column(
                  children: [
                    OutlinedField(
                      label: 'Full name',
                      controller: _name,
                      prefixIcon: Icons.person_outline,
                    ),
                    const SizedBox(height: 16),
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
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Legal & optional diagnostics', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: _termsAccepted,
                          activeColor: Theme.of(context).colorScheme.primary,
                          onChanged: (v) => setState(() => _termsAccepted = v ?? false),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'I have read and agree to the Terms of Service and Privacy Policy. This is required to create an account.',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 12,
                                children: [
                                  LegalLinkText(
                                    label: 'Terms of Service',
                                    url: LegalUrls.termsOfService,
                                  ),
                                  LegalLinkText(
                                    label: 'Privacy Policy',
                                    url: LegalUrls.privacyPolicy,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _toggleRow(
                      context,
                      title: 'Usage & analytics',
                      subtitle:
                          'Help improve the app with anonymous usage statistics (Firebase Analytics). You can change this anytime in Profile.',
                      value: _analytics,
                      onChanged: (v) => setState(() => _analytics = v),
                    ),
                    const SizedBox(height: 16),
                    _toggleRow(
                      context,
                      title: 'Crash reports',
                      subtitle:
                          'Send anonymous crash diagnostics (Firebase Crashlytics). You can change this anytime in Profile.',
                      value: _crashReports,
                      onChanged: (v) => setState(() => _crashReports = v),
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      label: _isLoading ? 'Creating account...' : 'Create account',
                      onPressed: _isLoading ? () {} : () => _createAccount(),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Text(
                          'Already have an account? Sign in',
                          style: AppTheme.link.copyWith(color: Theme.of(context).colorScheme.primary),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const LegalBlock(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _toggleRow(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 15)),
              const SizedBox(height: 4),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
          activeThumbColor: Theme.of(context).colorScheme.primary,
        ),
      ],
    );
  }
}
