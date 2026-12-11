import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/user_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/media_query_helper.dart';
import '../../core/utils/ui_helper.dart';
import '../shared/role_profile_scaffold.dart';

/// Service Provider profile screen displaying credentials, trade details, and settings.
class ProviderProfileView extends StatelessWidget {
  const ProviderProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return RoleProfileScaffold(
      appBarTitle: 'Provider Profile',
      defaultDisplayName: 'Service Provider',
      defaultInitial: 'P',
      defaultEmail: 'provider@workbridge.com',
      avatarBackgroundColor: const Color(0xFF0F172A),
      avatarBadgeIcon: Icons.handyman_rounded,
      avatarBadgeColor: AppColors.accent,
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
              'Verified Service Provider',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.accent,
                fontWeight: FontWeight.w700,
                fontSize: context.respFont(11),
              ),
            ),
          ],
        ),
      ),
      viewSectionTitle: 'Personal & Account Details',
      editSectionTitle: 'Edit Provider Information',
      nameFieldLabel: 'Full Name',
      nameFieldHint: 'Your display name',
      phoneFieldLabel: 'Phone Number',
      phoneFieldHint: 'Your mobile phone',
      saveSuccessMessage: 'Provider profile updated successfully! All panels refreshed.',
      detailRowsBuilder: (user) => [
        ProfileFieldItem(
          icon: Icons.badge_outlined,
          label: 'Provider UID',
          value: user.uid.isNotEmpty ? user.uid : 'wb_provider_demo',
          copyToast: 'Provider ID copied to clipboard!',
        ),
        ProfileFieldItem(
          icon: Icons.mail_outline_rounded,
          label: 'Contact Email',
          value: user.email.isNotEmpty ? user.email : 'provider@workbridge.com',
        ),
        ProfileFieldItem(
          icon: Icons.phone_outlined,
          label: 'Contact Phone',
          value: user.phone.isNotEmpty ? user.phone : '+1 (555) 342-9811',
        ),
      ],
      middleSection: Builder(
        builder: (context) {
          final controller = context.watch<UserController>();
          final categoriesText = controller.userCategories.isNotEmpty
              ? controller.userCategories.join(', ')
              : 'All Open Broadcast Categories';
          final verificationText = controller.user.isVerified
              ? 'Verified Service Partner'
              : 'Pending Admin Verification';
          final ratingText = controller.user.reviewCount > 0
              ? '${controller.user.rating.toStringAsFixed(1)} ★ (${controller.user.reviewCount} reviews)'
              : 'No customer reviews yet';

          return UiHelper.customCard(
            context: context,
            widthFraction: 0.91,
            padding: EdgeInsets.all(context.widthPct(0.045)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Professional Profile',
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                    fontSize: context.respFont(15),
                  ),
                ),
                UiHelper.verticalSpace(context, 0.015),
                UiHelper.profileDetailRow(
                  context,
                  icon: Icons.category_outlined,
                  label: 'Assigned Categories',
                  value: categoriesText,
                ),
                const Divider(height: 20, color: AppColors.border),
                UiHelper.profileDetailRow(
                  context,
                  icon: Icons.verified_user_outlined,
                  label: 'Verification Status',
                  value: verificationText,
                ),
                const Divider(height: 20, color: AppColors.border),
                UiHelper.profileDetailRow(
                  context,
                  icon: Icons.star_outline_rounded,
                  label: 'Customer Rating',
                  value: ratingText,
                ),
              ],
            ),
          );
        },
      ),
      securitySectionTitle: 'Security & Legal',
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
            UiHelper.showSnackBar(
              ctx,
              'Password reset email sent to ${user.email}',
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
      policyTileIcon: Icons.privacy_tip_outlined,
      policyTileTitle: 'Provider Terms & Privacy',
      policyTileSubtitle: 'Review provider agreement & terms',
      logoutConfirmMessage: 'Are you sure you want to log out of your Service Provider account?',
      logoutButtonLabel: 'Log Out of Provider Portal',
    );
  }
}
