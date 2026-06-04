import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shop_pandaa/app.dart';
import 'package:shop_pandaa/utils/auth_messages.dart';
import 'package:shop_pandaa/utils/firestore_seed.dart';
import 'package:shop_pandaa/utils/user_greeting.dart';
import 'package:shop_pandaa/widgets/account_deletion_sheet.dart';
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
  /// Flip to `true` only for internal catalog seeding during development.
  static const bool _showDeveloperTools = false;

  bool _isBusy = false;
  bool _isSeeding = false;
  late String _email;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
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

  Stream<String>? _profileNameStream() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return null;
    }

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .map((doc) => UserGreeting.resolveDisplayName(user, doc.data()));
  }

  Future<void> _showEditNameModal(String currentName) async {
    await showAppModal<void>(
      context,
      child: _EditProfileNameModal(
        initialName: currentName,
        onSuccess: () {
          if (!mounted) {
            return;
          }
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile name updated successfully.')),
          );
        },
      ),
    );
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
      final cartItems = await firestore.collection('users').doc(user.uid).collection('cart').get();
      for (final doc in cartItems.docs) {
        await doc.reference.delete();
      }

      final orders = await firestore.collection('orders').where('userId', isEqualTo: user.uid).get();
      for (final doc in orders.docs) {
        await doc.reference.delete();
      }

      await firestore.collection('users').doc(user.uid).delete();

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

  Future<void> _seedCatalog({required bool onlyIfEmpty}) async {
    setState(() => _isSeeding = true);
    try {
      final result = await FirestoreSeed.seedShopPandaCatalog(onlyIfEmpty: onlyIfEmpty);
      if (!mounted) {
        return;
      }
      final text = result.skipped
          ? (result.message ?? 'Catalog already seeded.')
          : 'Sample data ready: ${result.marketsWritten} markets, ${result.productsWritten} products, ${result.shopsWritten} shops.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(text),
          backgroundColor: result.skipped ? null : Colors.green.shade700,
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Seed failed: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSeeding = false);
      }
    }
  }

  Future<void> _signOut() async {
    setState(() => _isBusy = true);
    try {
      await FirebaseAuth.instance.signOut();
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
              onTap: () {
                final parentContext = context;
                Navigator.of(parentContext).pop();
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (parentContext.mounted) {
                    showAccountDeletionSheet(parentContext);
                  }
                });
              },
              child: Text(
                'Account deletion help',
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
                  child: StreamBuilder<String>(
                    stream: _profileNameStream(),
                    builder: (context, nameSnapshot) {
                      final displayName = nameSnapshot.data ??
                          UserGreeting.resolveDisplayName(
                            FirebaseAuth.instance.currentUser!,
                            null,
                          );
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      );
                    },
                  ),
                ),
                IconButton(
                  onPressed: _isBusy
                      ? null
                      : () async {
                          final user = FirebaseAuth.instance.currentUser;
                          if (user == null) {
                            return;
                          }
                          final doc = await FirebaseFirestore.instance
                              .collection('users')
                              .doc(user.uid)
                              .get();
                          final currentName =
                              UserGreeting.resolveDisplayName(user, doc.data());
                          if (!mounted) {
                            return;
                          }
                          await _showEditNameModal(currentName);
                        },
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primarySoft.withValues(alpha: 0.5),
                  ),
                  icon: const Icon(Icons.edit_outlined, color: AppColors.teal, size: 20),
                ),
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
          if (_showDeveloperTools) ...[
            const SizedBox(height: 20),
            Text(
              'DEVELOPER',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
            ),
            const SizedBox(height: 10),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Sample catalog', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Populate Firestore with demo markets and products for the homepage. Safe to run once; use refresh to update existing docs.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: _isSeeding ? 'Seeding catalog...' : 'Seed sample data',
                    onPressed: (_isBusy || _isSeeding) ? () {} : () => _seedCatalog(onlyIfEmpty: true),
                  ),
                  const SizedBox(height: 10),
                  SecondaryButton(
                    label: 'Refresh sample data',
                    onPressed: (_isBusy || _isSeeding) ? () {} : () => _seedCatalog(onlyIfEmpty: false),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          SecondaryButton(
            label: _isBusy ? 'Please wait...' : 'Sign out',
            onPressed: (_isBusy || _isSeeding) ? () {} : _signOut,
          ),
        ],
      ),
    );
  }
}

class _EditProfileNameModal extends StatefulWidget {
  const _EditProfileNameModal({
    required this.initialName,
    required this.onSuccess,
  });

  final String initialName;
  final VoidCallback onSuccess;

  @override
  State<_EditProfileNameModal> createState() => _EditProfileNameModalState();
}

class _EditProfileNameModalState extends State<_EditProfileNameModal> {
  late final TextEditingController _nameController;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final newName = _nameController.text.trim();
    if (newName.isEmpty) {
      setState(() => _errorMessage = 'Please enter your name.');
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return;
    }

    if (newName == widget.initialName.trim()) {
      Navigator.of(context).pop();
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await user.updateDisplayName(newName);
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'fullName': newName,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await user.reload();

      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
      widget.onSuccess();
    } on FirebaseAuthException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
        _errorMessage = e.message ?? 'Failed to update name.';
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
        _errorMessage = 'Unexpected error while updating name.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppModalCard(
      title: 'Edit profile name',
      actions: Row(
        children: [
          Expanded(
            child: TextButton(
              onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
              child: Text('Cancel', style: AppTheme.link),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: PrimaryButton(
              label: 'Save',
              isLoading: _isSaving,
              onPressed: _isSaving ? () {} : _save,
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedField(
            label: 'Name',
            controller: _nameController,
            prefixIcon: Icons.person_outline,
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 10),
            Text(
              _errorMessage!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.danger),
            ),
          ],
        ],
      ),
    );
  }
}
