import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/ui_helper.dart';
import '../../../models/service_category_model.dart';
import '../../../models/user_model.dart';
import '../models/admin_directory_models.dart';

/// Shows detailed inspection modal for a service provider.
void showAdminProviderDetailsDialog({
  required BuildContext context,
  required AdminProviderItem provider,
  required VoidCallback onToggleVerification,
  required VoidCallback onOpenAssignCategory,
}) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Row(
        children: [
          const Icon(Icons.verified_user_outlined, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              provider.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'UID: ${provider.id}',
              style: const TextStyle(fontSize: 11, color: AppColors.secondaryText),
            ),
            const SizedBox(height: 8),
            Text(
              'Email: ${provider.email.isNotEmpty ? provider.email : "Not provided"}',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text('Phone: ${provider.phone}', style: const TextStyle(fontSize: 13)),
            if (provider.password != null && provider.password!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.key_rounded, size: 14, color: AppColors.secondaryText),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Password: ${provider.password}',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          const SizedBox(height: 4),
          Text(
            'Specialty: ${provider.trade}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 4),
          Text('Completed Jobs: ${provider.completedJobs}', style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 4),
          Text(
            'Rating: ${provider.rating.toStringAsFixed(1)} ★',
            style: const TextStyle(fontSize: 13, color: Colors.amber),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Category: ${provider.categories.isNotEmpty ? provider.categories.join(", ") : provider.trade}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
              InkWell(
                onTap: () {
                  Navigator.of(ctx).pop();
                  onOpenAssignCategory();
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Text(
                    'Change',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.accent,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: provider.isVerified
                  ? AppColors.success.withValues(alpha: 0.12)
                  : Colors.amber.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              provider.isVerified ? 'Verified Service Contractor' : 'Pending Verification Review',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: provider.isVerified ? AppColors.success : Colors.amber.shade900,
              ),
            ),
          ),
          ],
        ),
      ),
      actionsOverflowButtonSpacing: 8,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Close'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: provider.isVerified ? AppColors.error : AppColors.success,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            Navigator.of(ctx).pop();
            onToggleVerification();
          },
          child: Text(provider.isVerified ? 'Revoke Verification' : 'Approve & Verify'),
        ),
      ],
    ),
  );
}

/// Dialog allowing Admin to assign one of the 8 canonical categories to a provider.
void showAdminAssignCategoryDialog({
  required BuildContext context,
  required AdminProviderItem provider,
  required Future<void> Function(String uid, String category) onSaveCategory,
}) {
  String selectedCategory = (provider.categories.isNotEmpty
          ? ServiceCategory.findByNameOrTrade(provider.categories.first)?.name
          : null) ??
      ServiceCategory.findByNameOrTrade(provider.trade)?.name ??
      ServiceCategory.all8Categories.first.name;

  showDialog(
    context: context,
    builder: (dialogCtx) {
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Row(
              children: [
                Icon(Icons.assignment_ind_rounded, color: AppColors.accent),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Assign Category',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    provider.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Select one of the 8 main service categories for this provider:',
                    style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategory,
                    isExpanded: true,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
                      ),
                      filled: true,
                      fillColor: AppColors.card,
                    ),
                    dropdownColor: AppColors.card,
                    items: ServiceCategory.all8Categories.map((cat) {
                      return DropdownMenuItem<String>(
                        value: cat.name,
                        child: Row(
                          children: [
                            Icon(cat.icon, size: 18, color: cat.accentColor),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                cat.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() => selectedCategory = val);
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogCtx).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.card,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () async {
                  Navigator.of(dialogCtx).pop();
                  await onSaveCategory(provider.id, selectedCategory);
                },
                child: const Text('Save Category'),
              ),
            ],
          );
        },
      );
    },
  );
}

/// Dialog showing the 8 main service categories, provider counts, and active toggles.
void showAdminCategoryOverviewDialog({
  required BuildContext context,
  required Map<String, bool> categoryStatusMap,
  required int Function(String categoryId) getProviderCount,
  required VoidCallback onStatusChanged,
}) {
  showDialog(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (dialogCtx, setModalState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.category_rounded, color: AppColors.accent, size: 22),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Category Management',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                      ),
                      Text(
                        '8 main service categories & live technician distribution',
                        style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            content: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.55,
              ),
              child: SizedBox(
                width: double.maxFinite,
                child: ListView.separated(
                shrinkWrap: true,
                itemCount: ServiceCategory.all8Categories.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final cat = ServiceCategory.all8Categories[index];
                  final count = getProviderCount(cat.id);
                  final isCatActive = categoryStatusMap[cat.id] ?? true;

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: cat.accentColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(cat.icon, color: cat.accentColor, size: 20),
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            cat.name,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: count > 0
                                ? AppColors.primary.withValues(alpha: 0.1)
                                : AppColors.secondaryText.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '$count Providers',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: count > 0 ? AppColors.primary : AppColors.secondaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    subtitle: Text(
                      cat.description,
                      style: const TextStyle(fontSize: 11, color: AppColors.secondaryText),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Switch(
                      value: isCatActive,
                      activeTrackColor: AppColors.success,
                      onChanged: (val) {
                        setModalState(() => categoryStatusMap[cat.id] = val);
                        onStatusChanged();
                        UiHelper.showSnackBar(
                          context,
                          val
                              ? '${cat.name} activated on platform'
                              : '${cat.name} deactivated on platform',
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogCtx).pop(),
                child: const Text('Close'),
              ),
            ],
          );
        },
      );
    },
  );
}

/// Dialog allowing Admin to audit and fix accounts with unrecognized roles.
void showAdminFixRoleDialog({
  required BuildContext context,
  required List<Map<String, dynamic>> unassignedRoleUsers,
  required Future<void> Function(String uid, String newRole) onAssignRole,
}) {
  showDialog(
    context: context,
    builder: (dialogCtx) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.shield_outlined, color: AppColors.error),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Unrecognized Roles',
                style: TextStyle(fontWeight: FontWeight.w800),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(dialogCtx).size.height * 0.50,
          ),
          child: SizedBox(
            width: double.maxFinite,
          child: unassignedRoleUsers.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'All user accounts currently have strictly authorized roles (Customer, Service_Provider, or Admin)!',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: unassignedRoleUsers.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, idx) {
                    final user = unassignedRoleUsers[idx];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(user['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Role: "${user['rawRole']}" • ${user['email']}'),
                      trailing: PopupMenuButton<String>(
                        icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                        tooltip: 'Assign Valid Role',
                        onSelected: (newRole) async {
                          Navigator.of(dialogCtx).pop();
                          await onAssignRole(user['id'], newRole);
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: AppRoles.customer,
                            child: Text('Assign as Customer'),
                          ),
                          PopupMenuItem(
                            value: AppRoles.serviceProvider,
                            child: Text('Assign as Service Provider'),
                          ),
                          PopupMenuItem(
                            value: AppRoles.admin,
                            child: Text('Assign as Admin'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Close'),
          ),
        ],
      );
    },
  );
}

/// Dialog allowing Admin to change an existing user's role.
void showAdminChangeRoleDialog({
  required BuildContext context,
  required String uid,
  required String currentRole,
  required String name,
  String? email,
  required Future<void> Function(String uid, String newRole) onUpdateRole,
}) {
  String selectedRole = AppRoles.canonicalize(currentRole) ?? AppRoles.customer;

  showDialog(
    context: context,
    builder: (dialogCtx) {
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.manage_accounts_rounded, color: AppColors.accent, size: 22),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Change User Role',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.bold),
                  ),
                  if (email != null && email.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      email,
                      style: AppTextStyles.caption.copyWith(color: AppColors.secondaryText),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    'Select Assigned Role',
                    style: AppTextStyles.labelMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: selectedRole,
                    isExpanded: true,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
                      ),
                      filled: true,
                      fillColor: AppColors.card,
                    ),
                    dropdownColor: AppColors.card,
                    items: const [
                      DropdownMenuItem(
                        value: AppRoles.customer,
                        child: Row(
                          children: [
                            Icon(Icons.person_rounded, size: 18, color: AppColors.primary),
                            SizedBox(width: 8),
                            Flexible(child: Text('Customer', overflow: TextOverflow.ellipsis)),
                          ],
                        ),
                      ),
                      DropdownMenuItem(
                        value: AppRoles.serviceProvider,
                        child: Row(
                          children: [
                            Icon(Icons.handyman_rounded, size: 18, color: AppColors.accent),
                            SizedBox(width: 8),
                            Flexible(
                              child: Text('Service Provider', overflow: TextOverflow.ellipsis),
                            ),
                          ],
                        ),
                      ),
                      DropdownMenuItem(
                        value: AppRoles.admin,
                        child: Row(
                          children: [
                            Icon(Icons.shield_rounded, size: 18, color: Color(0xFF0047AB)),
                            SizedBox(width: 8),
                            Flexible(child: Text('Admin', overflow: TextOverflow.ellipsis)),
                          ],
                        ),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() => selectedRole = val);
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.amber.shade400.withValues(alpha: 0.5)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded, size: 18, color: Colors.amber.shade900),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Updating role will immediately close the user's active session and redirect them to the login page on their device.",
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.amber.shade900,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogCtx).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.card,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () async {
                  Navigator.of(dialogCtx).pop();
                  await onUpdateRole(uid, selectedRole);
                },
                child: const Text('Update Role'),
              ),
            ],
          );
        },
      );
    },
  );
}
