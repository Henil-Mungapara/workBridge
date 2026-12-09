import 'package:flutter/material.dart';

import '../../../core/constants/app_currency.dart';
import '../../../core/services/service_request_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/media_query_helper.dart';
import '../../../core/utils/ui_helper.dart';
import '../../../models/service_request_model.dart';

/// Operational reports and live platform service requests feed for the Admin portal.
class AdminReportsTab extends StatelessWidget {
  const AdminReportsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ServiceRequestModel>>(
      stream: ServiceRequestService().streamAllRequests(),
      builder: (context, snapshot) {
        final requests = snapshot.data ?? [];
        final totalCount = requests.length;
        final completedCount = requests.where((r) => r.isCompleted).length;
        final double completionRate =
            totalCount == 0 ? 0.0 : completedCount / totalCount;
        final reviewed = requests.where((r) => r.isReviewed).toList();
        final double avgSatisfaction = reviewed.isEmpty
            ? 0.0
            : reviewed.fold<double>(0.0, (s, r) => s + (r.rating ?? 0.0)) /
                reviewed.length;

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: context.widthPct(0.045),
            vertical: context.heightPct(0.018),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Operational Reports',
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                  fontSize: context.respFont(18),
                ),
              ),
              Text(
                'Platform usage statistics, transaction audit & uptime logs',
                style: AppTextStyles.caption.copyWith(color: AppColors.secondaryText),
              ),
              UiHelper.verticalSpace(context, 0.02),
              UiHelper.customCard(
                context: context,
                widthFraction: 0.91,
                padding: EdgeInsets.all(context.widthPct(0.045)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Gig Completion Rate',
                          style: AppTextStyles.titleSmall.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        Text(
                          '${(completionRate * 100).toStringAsFixed(1)}%',
                          style: AppTextStyles.titleMedium.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                    UiHelper.verticalSpace(context, 0.015),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: completionRate,
                        backgroundColor: AppColors.border,
                        color: AppColors.success,
                        minHeight: 8,
                      ),
                    ),
                    UiHelper.verticalSpace(context, 0.015),
                    Text(
                      '$completedCount completed gigs out of $totalCount total requests.',
                      style: AppTextStyles.caption.copyWith(color: AppColors.secondaryText),
                    ),
                  ],
                ),
              ),
              UiHelper.verticalSpace(context, 0.018),
              UiHelper.customCard(
                context: context,
                widthFraction: 0.91,
                padding: EdgeInsets.all(context.widthPct(0.045)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Customer Satisfaction Index',
                          style: AppTextStyles.titleSmall.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        Text(
                          reviewed.isEmpty
                              ? 'No reviews yet'
                              : '${avgSatisfaction.toStringAsFixed(2)} / 5.0',
                          style: AppTextStyles.titleMedium.copyWith(
                            fontWeight: FontWeight.w800,
                            color: Colors.amber.shade800,
                          ),
                        ),
                      ],
                    ),
                    UiHelper.verticalSpace(context, 0.015),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: reviewed.isEmpty ? 0.0 : avgSatisfaction / 5.0,
                        backgroundColor: AppColors.border,
                        color: Colors.amber.shade700,
                        minHeight: 8,
                      ),
                    ),
                    UiHelper.verticalSpace(context, 0.015),
                    Text(
                      'Based on ${reviewed.length} customer gig ratings and reviews.',
                      style: AppTextStyles.caption.copyWith(color: AppColors.secondaryText),
                    ),
                  ],
                ),
              ),
              UiHelper.verticalSpace(context, 0.02),
              Text(
                'Live Platform Service Requests',
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                  fontSize: context.respFont(16),
                ),
              ),
              Text(
                'Real-time feed of all service requests across customers & providers',
                style: AppTextStyles.caption.copyWith(color: AppColors.secondaryText),
              ),
              UiHelper.verticalSpace(context, 0.015),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              else if (requests.isEmpty)
                Container(
                  width: context.widthPct(0.91),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Center(
                    child: Text(
                      'No service requests recorded in the platform yet.',
                      style: TextStyle(color: AppColors.secondaryText),
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: requests.take(10).length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final req = requests[idx];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: req.isBroadcast
                                ? AppColors.accent.withValues(alpha: 0.15)
                                : Colors.purple.withValues(alpha: 0.15),
                            child: Icon(
                              req.isBroadcast
                                  ? Icons.cell_tower_rounded
                                  : Icons.person_pin_rounded,
                              size: 18,
                              color: req.isBroadcast ? AppColors.accent : Colors.purple,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  req.serviceTitle,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${req.customerName} • ${req.categoryName} • ${AppCurrency.symbol}${req.estimatedAmount.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                                if (req.assignedProviderName != null &&
                                    req.assignedProviderName!.isNotEmpty)
                                  Text(
                                    'Assigned: ${req.assignedProviderName}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.success,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: req.isCompleted
                                  ? AppColors.success.withValues(alpha: 0.12)
                                  : req.isAccepted
                                      ? const Color(0xFF0284C7).withValues(alpha: 0.12)
                                      : Colors.amber.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              RequestStatus.displayName(req.status),
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: req.isCompleted
                                    ? AppColors.success
                                    : req.isAccepted
                                        ? const Color(0xFF0284C7)
                                        : Colors.amber.shade900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              UiHelper.verticalSpace(context, 0.02),
            ],
          ),
        );
      },
    );
  }
}
