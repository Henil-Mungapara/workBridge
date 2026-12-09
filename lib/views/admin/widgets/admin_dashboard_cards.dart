import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/media_query_helper.dart';
import '../../../core/utils/ui_helper.dart';
import '../models/admin_directory_models.dart';

/// Compact KPI summary card for the Admin dashboard.
class AdminMetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color iconColor;

  const AdminMetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.widthPct(0.04)),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x060F172A),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.secondaryText,
                    fontWeight: FontWeight.w600,
                    fontSize: context.respFont(11.5),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              UiHelper.horizontalSpace(context, 0.015),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: context.respFont(16)),
              ),
            ],
          ),
          UiHelper.verticalSpace(context, 0.01),
          Text(
            value,
            style: AppTextStyles.titleLarge.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
              fontSize: context.respFont(17.5),
            ),
          ),
        ],
      ),
    );
  }
}

/// Quick-action module tile on the Admin dashboard home grid.
class AdminModuleTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const AdminModuleTile({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: context.heightPct(0.018),
          horizontal: context.widthPct(0.02),
        ),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x060F172A),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: context.respFont(22)),
            ),
            UiHelper.verticalSpace(context, 0.01),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
                fontSize: context.respFont(11),
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Provider directory card with verification toggle, inspection, and role actions.
class AdminProviderCard extends StatelessWidget {
  final AdminProviderItem provider;
  final VoidCallback onChangeRole;
  final VoidCallback onInspect;
  final VoidCallback onToggleVerification;

  const AdminProviderCard({
    super.key,
    required this.provider,
    required this.onChangeRole,
    required this.onInspect,
    required this.onToggleVerification,
  });

  @override
  Widget build(BuildContext context) {
    return UiHelper.customCard(
      context: context,
      widthFraction: 0.91,
      padding: EdgeInsets.all(context.widthPct(0.04)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: context.widthPct(0.052),
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: Text(
                  provider.name.isNotEmpty ? provider.name[0].toUpperCase() : 'P',
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
              UiHelper.horizontalSpace(context, 0.03),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            provider.name,
                            style: AppTextStyles.titleSmall.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                              fontSize: context.respFont(14.5),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: provider.isVerified
                                ? AppColors.success.withValues(alpha: 0.15)
                                : Colors.amber.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                provider.isVerified
                                    ? Icons.verified_rounded
                                    : Icons.hourglass_top_rounded,
                                size: 13,
                                color: provider.isVerified
                                    ? AppColors.success
                                    : Colors.amber.shade900,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                provider.isVerified ? 'Verified' : 'Pending',
                                style: TextStyle(
                                  fontSize: context.respFont(10),
                                  fontWeight: FontWeight.w700,
                                  color: provider.isVerified
                                      ? AppColors.success
                                      : Colors.amber.shade900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    UiHelper.verticalSpace(context, 0.004),
                    Text(
                      provider.trade,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w600,
                        fontSize: context.respFont(12),
                      ),
                    ),
                    UiHelper.verticalSpace(context, 0.002),
                    Text(
                      provider.email.isNotEmpty ? provider.email : 'No email provided',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.secondaryText,
                        fontSize: context.respFont(11),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          UiHelper.verticalSpace(context, 0.012),
          const Divider(height: 1, color: AppColors.border),
          UiHelper.verticalSpace(context, 0.01),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                    const SizedBox(width: 3),
                    Text(
                      provider.rating.toStringAsFixed(1),
                      style: AppTextStyles.labelMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '•  ${provider.completedJobs} Jobs',
                        style: AppTextStyles.caption.copyWith(color: AppColors.secondaryText),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.manage_accounts_outlined, size: 20, color: AppColors.accent),
                    tooltip: 'Change Role',
                    onPressed: onChangeRole,
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.info_outline_rounded, size: 20, color: AppColors.primary),
                    tooltip: 'Inspect Provider Details',
                    onPressed: onInspect,
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      provider.isVerified
                          ? Icons.check_circle_rounded
                          : Icons.check_circle_outline_rounded,
                      size: 20,
                      color: provider.isVerified ? AppColors.success : AppColors.secondaryText,
                    ),
                    tooltip: provider.isVerified ? 'Revoke Verification' : 'Verify Provider',
                    onPressed: onToggleVerification,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Customer directory card with booking count and role-edit action.
class AdminCustomerCard extends StatelessWidget {
  final AdminCustomerItem customer;
  final VoidCallback onChangeRole;

  const AdminCustomerCard({
    super.key,
    required this.customer,
    required this.onChangeRole,
  });

  @override
  Widget build(BuildContext context) {
    return UiHelper.customCard(
      context: context,
      widthFraction: 0.91,
      padding: EdgeInsets.all(context.widthPct(0.04)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: context.widthPct(0.052),
                backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                child: Text(
                  customer.name.isNotEmpty ? customer.name[0].toUpperCase() : 'U',
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
              UiHelper.horizontalSpace(context, 0.03),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            customer.name,
                            style: AppTextStyles.titleSmall.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                              fontSize: context.respFont(14.5),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${customer.totalBookings} Bookings',
                            style: TextStyle(
                              fontSize: context.respFont(10),
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    UiHelper.verticalSpace(context, 0.004),
                    Text(
                      customer.email.isNotEmpty ? customer.email : 'No email provided',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.secondaryText,
                        fontSize: context.respFont(12),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          UiHelper.verticalSpace(context, 0.012),
          const Divider(height: 1, color: AppColors.border),
          UiHelper.verticalSpace(context, 0.01),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.phone_outlined, size: 14, color: AppColors.secondaryText),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        customer.phone,
                        style: AppTextStyles.caption.copyWith(color: AppColors.secondaryText),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.manage_accounts_outlined, size: 20, color: AppColors.accent),
                      tooltip: 'Change Role',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: onChangeRole,
                    ),
                    const SizedBox(width: 10),
                    const Icon(Icons.calendar_today_rounded, size: 13, color: AppColors.secondaryText),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        'Joined ${customer.joinedDate}',
                        style: AppTextStyles.caption.copyWith(color: AppColors.secondaryText),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Shared header row for the Providers and Customers directory tabs.
class AdminDirectoryHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final String countBadgeText;
  final VoidCallback onAddPressed;

  const AdminDirectoryHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.countBadgeText,
    required this.onAddPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                  fontSize: context.respFont(17.5),
                ),
              ),
              Text(
                subtitle,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.secondaryText,
                  fontSize: context.respFont(11.5),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
          ),
          child: Text(
            countBadgeText,
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
              fontSize: context.respFont(11),
            ),
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: onAddPressed,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.25),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(Icons.add_rounded, color: AppColors.card, size: 20),
          ),
        ),
      ],
    );
  }
}
