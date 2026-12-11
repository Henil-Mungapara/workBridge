import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/user_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/media_query_helper.dart';
import '../../core/utils/ui_helper.dart';
import '../shared/role_profile_scaffold.dart';

/// Customer profile screen displaying account credentials and settings.
class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return RoleProfileScaffold(
      appBarTitle: 'My Profile',
      defaultDisplayName: '',
      defaultInitial: 'W',
      defaultEmail: '',
      avatarBackgroundColor: AppColors.primary,
      avatarBadgeIcon: Icons.check,
      avatarBadgeColor: AppColors.accent,
      syncControllersOnlyWhenEmpty: false,
      roleBadge: Builder(
        builder: (context) => Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.widthPct(0.03),
            vertical: context.heightPct(0.004),
          ),
          decoration: BoxDecoration(
            color: AppColors.accentLight,
            borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
          ),
          child: const _CustomerRoleLabel(),
        ),
      ),
      viewSectionTitle: 'Account Credentials',
      editSectionTitle: 'Edit Profile Details',
      nameFieldLabel: 'Full Name',
      nameFieldHint: 'Your full name',
      phoneFieldLabel: 'Phone Number',
      phoneFieldHint: 'Your mobile number',
      saveSuccessMessage: 'Profile updated successfully!',
      detailRowsBuilder: (user) => [
        ProfileFieldItem(
          icon: Icons.fingerprint_rounded,
          label: 'User ID (UID)',
          value: user.uid,
          copyToast: 'User ID copied to clipboard!',
        ),
        ProfileFieldItem(
          icon: Icons.mail_outline_rounded,
          label: 'Email Address',
          value: user.email,
        ),
        ProfileFieldItem(
          icon: Icons.phone_outlined,
          label: 'Phone Number',
          value: user.phone,
        ),
        ProfileFieldItem(
          icon: Icons.calendar_today_rounded,
          label: 'Member Since',
          value: user.createdAt.length >= 10 ? user.createdAt.substring(0, 10) : 'Active',
        ),
      ],
      securitySectionTitle: 'Security & Settings',
      passwordTileIcon: Icons.lock_outline_rounded,
      passwordTileTitle: 'Change Password',
      passwordTileSubtitle: 'Send a password reset email',
      onPasswordTap: (ctx, user) async {
        if (user.email.trim().isEmpty) {
          UiHelper.showSnackBar(ctx, 'No email linked to this account.', isError: true);
          return;
        }
        try {
          await user.sendPasswordResetEmail(user.email);
          if (ctx.mounted) {
            UiHelper.showSnackBar(ctx, 'Password reset link sent to ${user.email}.');
          }
        } catch (e) {
          if (ctx.mounted) {
            UiHelper.showSnackBar(
              ctx,
              e.toString().replaceAll('Exception:', '').trim(),
              isError: true,
            );
          }
        }
      },
      policyTileIcon: Icons.privacy_tip_outlined,
      policyTileTitle: 'Terms & Privacy',
      policyTileSubtitle: 'Review policies and agreements',
      logoutConfirmMessage: 'Are you sure you want to log out of WorkBridge?',
      logoutButtonLabel: 'Log Out of WorkBridge',
    );
  }
}

class _CustomerRoleLabel extends StatelessWidget {
  const _CustomerRoleLabel();

  @override
  Widget build(BuildContext context) {
    final role = context.watch<UserController>().role;
    final label = role == 'service_provider'
        ? 'Service Provider'
        : (role.isEmpty ? 'Customer' : role[0].toUpperCase() + role.substring(1));
    return Text(
      'Verified $label',
      style: AppTextStyles.caption.copyWith(
        color: AppColors.accent,
        fontWeight: FontWeight.w700,
        fontSize: context.respFont(11),
      ),
    );
  }
}
