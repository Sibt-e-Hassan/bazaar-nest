import 'package:flutter/material.dart';
import 'package:shop_pandaa/app.dart';
import 'package:shop_pandaa/theme/app_colors.dart';
import 'package:shop_pandaa/theme/app_theme.dart';
import 'package:shop_pandaa/widgets/app_card.dart';
import 'package:shop_pandaa/widgets/auth_extras.dart';
import 'package:shop_pandaa/widgets/brand_header.dart';
import 'package:shop_pandaa/widgets/gradient_scaffold.dart';
import 'package:shop_pandaa/widgets/outlined_field.dart';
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
                                  Text('Terms of Service', style: AppTheme.link.copyWith(fontSize: 13)),
                                  Text('Privacy Policy', style: AppTheme.link.copyWith(fontSize: 13)),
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
                      label: 'Create account',
                      onPressed: () => Navigator.of(context).pushReplacementNamed(
                        ShoppandaApp.mainRoute,
                      ),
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
