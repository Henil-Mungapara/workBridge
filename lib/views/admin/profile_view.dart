import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/media_query_helper.dart';
import '../../core/utils/ui_helper.dart';
import '../shared/role_profile_scaffold.dart';

/// Administrator profile screen displaying master credentials and system status.
class AdminProfileView extends StatelessWidget {
  const AdminProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return RoleProfileScaffold(
      appBarTitle: 'Admin Profile',
      defaultDisplayName: 'System Administrator',
      defaultInitial: 'A',
      defaultEmail: 'admin@workbridge.com',
      avatarBackgroundColor: AppColors.primary,
      avatarBadgeIcon: Icons.security_rounded,
      avatarBadgeColor: AppColors.success,
      roleBadge: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.widthPct(0.035),
          vertical: context.heightPct(0.005),
        ),
        decoration: BoxDecoration(
          color: AppColors.accentLight,
          borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.verified_rounded, color: AppColors.accent, size: 14),
            const SizedBox(width: 4),
            Text(
              'Super Administrator',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.accent,
                fontWeight: FontWeight.w700,
                fontSize: context.respFont(11),
              ),
            ),
          ],
        ),
      ),
      viewSectionTitle: 'Master Profile Details',
      editSectionTitle: 'Edit Administrator Credentials',
      nameFieldLabel: 'Administrator Name',
      nameFieldHint: 'Enter full name',
      phoneFieldLabel: 'Emergency Phone',
      phoneFieldHint: 'Contact phone number',
      saveSuccessMessage: 'Administrator profile updated successfully! All panels refreshed.',
      detailRowsBuilder: (user) => [
        ProfileFieldItem(
          icon: Icons.fingerprint_rounded,
          label: 'Master Admin UID',
          value: user.uid.isNotEmpty ? user.uid : 'wb_admin_root',
          copyToast: 'Admin UID copied to clipboard!',
        ),
        ProfileFieldItem(
          icon: Icons.mark_email_read_outlined,
          label: 'Superuser Email',
          value: user.email.isNotEmpty ? user.email : 'admin@workbridge.com',
        ),
        ProfileFieldItem(
          icon: Icons.phone_android_rounded,
          label: 'System Phone',
          value: user.phone.isNotEmpty ? user.phone : '+1 (800) 555-0199',
        ),
      ],
      middleSection: UiHelper.customCard(
        context: context,
        widthFraction: 0.91,
        padding: EdgeInsets.all(context.widthPct(0.045)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Access Level & System Status',
              style: AppTextStyles.titleMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
                fontSize: context.respFont(15),
              ),
            ),
            UiHelper.verticalSpace(context, 0.015),
            UiHelper.profileDetailRow(
              context,
              icon: Icons.admin_panel_settings_rounded,
              label: 'Privilege Level',
              value: 'Tier 1 - Full Root / Master Administrative Access',
            ),
            const Divider(height: 20, color: AppColors.border),
            UiHelper.profileDetailRow(
              context,
              icon: Icons.cloud_done_rounded,
              label: 'Cloud Infrastructure',
              value: 'Firebase Firestore & Auth Connected',
            ),
            const Divider(height: 20, color: AppColors.border),
            UiHelper.profileDetailRow(
              context,
              icon: Icons.hub_rounded,
              label: 'Database Sync',
              value: 'Live Provider Reactive Streams Active',
            ),
          ],
        ),
      ),
      securitySectionTitle: 'Security & Operations',
      passwordTileIcon: Icons.lock_reset_rounded,
      passwordTileTitle: 'Reset Admin Password',
      passwordTileSubtitle: 'Send a password reset email',
      onPasswordTap: (ctx, user) async {
        if (user.email.trim().isEmpty) {
          UiHelper.showSnackBar(ctx, 'No email linked to this account.', isError: true);
          return;
        }
        try {
          await user.sendPasswordResetEmail(user.email);
          if (ctx.mounted) {
            UiHelper.showSnackBar(
              ctx,
              'Administrative password reset email sent to ${user.email}',
            );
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
      policyTileIcon: Icons.policy_outlined,
      policyTileTitle: 'Platform Compliance & Terms',
      policyTileSubtitle: 'System regulations and legal policies',
      logoutConfirmMessage: 'Are you sure you want to log out of the Administrator Portal?',
      logoutButtonLabel: 'Log Out of Admin Portal',
    );
  }
}
