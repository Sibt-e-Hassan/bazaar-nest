import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shop_pandaa/app.dart';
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
  bool _isBusy = false;
  late String _displayName;
  late String _email;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    _displayName = user?.displayName ?? 'User';
    _email = user?.email ?? 'No email';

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
      await _updateDisplayName(result);
    }
    controller.dispose();
  }

  Future<void> _updateDisplayName(String newName) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return;
    }

    setState(() => _isBusy = true);
    try {
      await user.updateDisplayName(newName);
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'fullName': newName,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (!mounted) {
        return;
      }
      setState(() => _displayName = newName);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile name updated successfully.')),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message ?? 'Failed to update name.')));
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unexpected error while updating name.')));
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _showChangePasswordModal() async {
    final currentPassword = TextEditingController();
    final newPassword = TextEditingController();
    final result = await showAppModal<Map<String, String>>(
      context,
      child: AppModalCard(
        title: 'Change password',
        actions: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel', style: AppTheme.link),
            ),
            const SizedBox(width: 8),
            PrimaryButton(
              label: 'Update',
              fullWidth: false,
              onPressed: () => Navigator.of(context).pop({
                'currentPassword': currentPassword.text.trim(),
                'newPassword': newPassword.text.trim(),
              }),
            ),
          ],
        ),
        child: Column(
          children: [
            OutlinedField(
              label: 'Current password',
              controller: currentPassword,
              obscureText: true,
              showToggle: true,
              prefixIcon: Icons.lock_outline,
            ),
            const SizedBox(height: 12),
            OutlinedField(
              label: 'New password',
              controller: newPassword,
              obscureText: true,
              showToggle: true,
              prefixIcon: Icons.password_outlined,
            ),
          ],
        ),
      ),
    );

    if (result == null) {
      currentPassword.dispose();
      newPassword.dispose();
      return;
    }

    await _changePassword(
      currentPassword: result['currentPassword'] ?? '',
      newPassword: result['newPassword'] ?? '',
    );

    currentPassword.dispose();
    newPassword.dispose();
  }

  Future<void> _changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) {
      return;
    }
    if (currentPassword.isEmpty || newPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter current and new password.')),
      );
      return;
    }
    if (newPassword.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('New password must be at least 6 characters.')),
      );
      return;
    }

    setState(() => _isBusy = true);
    try {
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);

      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Password updated successfully.')));
    } on FirebaseAuthException catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message ?? 'Failed to update password.')));
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unexpected error while updating password.')));
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _deleteAccount(String password) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) {
      return;
    }
    if (password.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Password is required to delete account.')));
      return;
    }

    setState(() => _isBusy = true);
    try {
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );
      await user.reauthenticateWithCredential(credential);

      final firestore = FirebaseFirestore.instance;
      await firestore.collection('users').doc(user.uid).delete();

      final inquiries = await firestore
          .collection('inquiries')
          .where('userId', isEqualTo: user.uid)
          .get();
      for (final doc in inquiries.docs) {
        await doc.reference.delete();
      }

      await user.delete();

      if (!mounted) {
        return;
      }
      Navigator.of(context).pushNamedAndRemoveUntil(
        ShoppandaApp.signInRoute,
        (route) => false,
      );
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Account deleted permanently.')));
    } on FirebaseAuthException catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message ?? 'Failed to delete account.')));
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unexpected error while deleting account.')));
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _signOut() async {
    setState(() => _isBusy = true);
    try {
      await FirebaseAuth.instance.signOut();
      if (!mounted) {
        return;
      }
      Navigator.of(context).pushNamedAndRemoveUntil(
        ShoppandaApp.signInRoute,
        (route) => false,
      );
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _showDeleteModal() async {
    final passwordController = TextEditingController();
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
                onPressed: () async {
                  final password = passwordController.text.trim();
                  Navigator.of(context).pop();
                  await _deleteAccount(password);
                },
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
            OutlinedField(
              label: 'Confirm password',
              controller: passwordController,
              obscureText: true,
              showToggle: true,
              prefixIcon: Icons.lock_outline,
            ),
          ],
        ),
      ),
    );
    passwordController.dispose();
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
                      Text(_email, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _isBusy ? null : _showEditNameModal,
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
                      leading: const Icon(Icons.password_outlined, color: AppColors.textMuted),
                      title: const Text('Change password'),
                      subtitle: const Text('Update your account password securely'),
                      trailing: const Icon(Icons.chevron_right, color: AppColors.textLight),
                      onTap: _isBusy ? null : _showChangePasswordModal,
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    ListTile(
                      leading: const Icon(Icons.delete_outline, color: AppColors.danger),
                      title: const Text('Delete account', style: TextStyle(color: AppColors.danger)),
                      subtitle: const Text('Remove your account, profile, and your inquiries'),
                      onTap: _isBusy ? null : _showDeleteModal,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SecondaryButton(
            label: _isBusy ? 'Please wait...' : 'Sign out',
            onPressed: _isBusy ? () {} : _signOut,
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
