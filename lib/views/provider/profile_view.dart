import 'package:flutter/material.dart';

import '../../core/constants/app_currency.dart';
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
      middleSection: UiHelper.customCard(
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
              label: 'Primary Specialty',
              value: 'Electrical & Smart Appliance Installation',
            ),
            const Divider(height: 20, color: AppColors.border),
            UiHelper.profileDetailRow(
              context,
              icon: AppCurrency.icon,
              label: 'Hourly Rate',
              value: '${AppCurrency.symbol}450.00 / hour',
            ),
            const Divider(height: 20, color: AppColors.border),
            UiHelper.profileDetailRow(
              context,
              icon: Icons.task_alt_rounded,
              label: 'Completed Gigs',
              value: '58 Tasks Successfully Delivered',
            ),
          ],
        ),
      ),
      securitySectionTitle: 'Security & Legal',
      passwordTileIcon: Icons.lock_outline_rounded,
      passwordTileTitle: 'Change Password',
      passwordTileSubtitle: 'Update your security credentials',
      onPasswordTap: (ctx, user) {
        UiHelper.showSnackBar(
          ctx,
          'Password reset email sent to ${user.email}',
        );
      },
      policyTileIcon: Icons.privacy_tip_outlined,
      policyTileTitle: 'Provider Terms & Privacy',
      policyTileSubtitle: 'Review provider agreement & terms',
      logoutConfirmMessage: 'Are you sure you want to log out of your Service Provider account?',
      logoutButtonLabel: 'Log Out of Provider Portal',
    );
  }
}
