import 'package:flutter/material.dart';
import 'package:shop_pandaa/app.dart';
import 'package:shop_pandaa/data/mock_data.dart';
import 'package:shop_pandaa/screens/account/legal_center_screen.dart';
import 'package:shop_pandaa/theme/app_colors.dart';
import 'package:shop_pandaa/theme/app_theme.dart';
import 'package:shop_pandaa/widgets/app_card.dart';
import 'package:shop_pandaa/widgets/app_modal.dart';
import 'package:shop_pandaa/widgets/outlined_field.dart';
import 'package:shop_pandaa/widgets/primary_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.openLegalOnMount = false});

  final bool openLegalOnMount;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _analytics = false;
  bool _crashReports = false;
  String _displayName = MockData.userName;

  @override
  void initState() {
    super.initState();
    if (widget.openLegalOnMount) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const LegalCenterScreen()),
        );
      });
    }
  }

  Future<void> _showEditNameModal() async {
    final controller = TextEditingController(text: _displayName);
    final result = await showAppModal<String>(
      context,
      child: AppModalCard(
        title: 'Edit profile name',
        actions: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel', style: AppTheme.link),
            ),
            const SizedBox(width: 8),
            PrimaryButton(
              label: 'Save',
              fullWidth: false,
              onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            ),
          ],
        ),
        child: OutlinedField(
          label: 'Name',
          controller: controller,
          prefixIcon: Icons.person_outline,
        ),
      ),
    );
    if (result != null && result.isNotEmpty) {
      setState(() => _displayName = result);
    }
    controller.dispose();
  }

  Future<void> _showDeleteModal() async {
    await showAppModal<void>(
      context,
      child: AppModalCard(
        title: 'Delete account?',
        actions: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel', style: AppTheme.link),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 140,
              child: PrimaryButton(
                label: 'Delete account',
                fullWidth: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'This permanently deletes your sign-in account, your profile in our database, and inquiry records linked to your user ID. This cannot be undone.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () {},
              child: Text(
                'Account deletion help (browser)',
                style: AppTheme.link.copyWith(fontSize: 13),
              ),
            ),
            const SizedBox(height: 16),
            const OutlinedField(
              label: 'Confirm password',
              obscureText: true,
              showToggle: true,
              prefixIcon: Icons.lock_outline,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppTheme.spacingLg),
        children: [
          Text('Profile & settings', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.primarySoft.withValues(alpha: 0.6),
                  child: const Icon(Icons.person, color: AppColors.teal, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_displayName, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(MockData.userEmail, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _showEditNameModal,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primarySoft.withValues(alpha: 0.5),
                  ),
                  icon: const Icon(Icons.edit_outlined, color: AppColors.teal, size: 20),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Privacy & diagnostics', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'Control optional analytics and crash reporting. Account features work either way.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const Divider(height: 28),
                _toggle('Usage & analytics', 'Firebase Analytics', _analytics, (v) {
                  setState(() => _analytics = v);
                }),
                const Divider(height: 28),
                _toggle('Crash reports', 'Firebase Crashlytics', _crashReports, (v) {
                  setState(() => _crashReports = v);
                }),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'ACCOUNT',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
          ),
          const SizedBox(height: 10),
          AppCard(
            padding: EdgeInsets.zero,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
              child: Material(
                color: Colors.transparent,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.description_outlined, color: AppColors.textMuted),
                      title: const Text('Privacy Policy & Terms'),
                      trailing: const Icon(Icons.chevron_right, color: AppColors.textLight),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const LegalCenterScreen()),
                      ),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    ListTile(
                      leading: const Icon(Icons.delete_outline, color: AppColors.danger),
                      title: const Text('Delete account', style: TextStyle(color: AppColors.danger)),
                      subtitle: const Text('Remove your account, profile, and your inquiries'),
                      onTap: _showDeleteModal,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SecondaryButton(
            label: 'Sign out',
            onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
              ShoppandaApp.signInRoute,
              (route) => false,
            ),
          ),
        ],
      ),
    );
  }

  Widget _toggle(String title, String sub, bool value, ValueChanged<bool> onChanged) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 15)),
              const SizedBox(height: 2),
              Text(sub, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: AppColors.teal.withValues(alpha: 0.4),
          activeThumbColor: AppColors.teal,
        ),
      ],
    );
  }
}
