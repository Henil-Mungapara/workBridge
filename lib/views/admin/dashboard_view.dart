import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/user_controller.dart';
import '../../core/constants/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/media_query_helper.dart';
import '../../core/utils/ui_helper.dart';
import '../../models/service_category_model.dart';
import '../../models/user_model.dart';
import 'models/admin_directory_models.dart';
import 'widgets/admin_dashboard_cards.dart';
import 'widgets/admin_reports_tab.dart';
import 'widgets/admin_role_dialogs.dart';

/// Admin Dashboard providing live Firestore directory management, provider verification,
/// role auditing, category overview, and platform reports.
class AdminDashboardView extends StatefulWidget {
  const AdminDashboardView({super.key});

  @override
  State<AdminDashboardView> createState() => _AdminDashboardViewState();
}

class _AdminDashboardViewState extends State<AdminDashboardView> {
  int _currentIndex = 0;

  late final TextEditingController _providerSearchController;
  late final TextEditingController _userSearchController;
  String _providerSearchQuery = '';
  String _userSearchQuery = '';
  String _providerSort = 'Name (A-Z)';
  String _userSort = 'Name (A-Z)';

  static const List<String> _providerSortOptions = [
    'Name (A-Z)',
    'Name (Z-A)',
    'Rating (High-Low)',
    'Verified First',
  ];

  static const List<String> _userSortOptions = [
    'Name (A-Z)',
    'Name (Z-A)',
    'Bookings (High-Low)',
    'Email (A-Z)',
  ];

  List<AdminProviderItem> _providersList = [];
  List<AdminCustomerItem> _usersList = [];
  List<Map<String, dynamic>> _unassignedRoleUsers = [];
  bool _isLoading = true;
  String? _errorMessage;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _usersStreamSubscription;

  final Map<String, bool> _categoryStatusMap = {
    for (final cat in ServiceCategory.all8Categories) cat.id: true,
  };

  int _getProviderCountForCategory(String categoryId) {
    return _providersList.where((p) {
      if (p.categories.isNotEmpty) {
        return p.categories.any((c) => ServiceCategory.findByNameOrTrade(c)?.id == categoryId);
      }
      return ServiceCategory.findByNameOrTrade(p.trade)?.id == categoryId;
    }).length;
  }

  @override
  void initState() {
    super.initState();
    _providerSearchController = TextEditingController();
    _userSearchController = TextEditingController();
    _subscribeToLiveDirectory();
  }

  @override
  void dispose() {
    _usersStreamSubscription?.cancel();
    _providerSearchController.dispose();
    _userSearchController.dispose();
    super.dispose();
  }

  void _subscribeToLiveDirectory() {
    _usersStreamSubscription?.cancel();
    try {
      if (Firebase.apps.isEmpty) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }
      _usersStreamSubscription =
          FirebaseFirestore.instance.collection('users').snapshots().listen(
        (snapshot) {
          if (!mounted) return;
          final List<AdminProviderItem> liveProviders = [];
          final List<AdminCustomerItem> liveCustomers = [];
          final List<Map<String, dynamic>> unassigned = [];

          for (final doc in snapshot.docs) {
            final data = doc.data();
            final rawRole = data['role'] as String?;
            final canonicalRole = AppRoles.canonicalize(rawRole);
            final name = (data['name'] as String?)?.trim() ?? 'User';
            final email = (data['email'] as String?)?.trim() ?? '';
            final phone = (data['phone'] as String?)?.trim() ?? 'Not provided';
            final isVerified = data['isVerified'] as bool? ?? false;
            final createdAt = data['createdAt']?.toString() ?? '';
            final joinedFormatted = createdAt.isNotEmpty ? createdAt.split('T').first : 'Recent';
            final password = data['password'] as String?;

            if (canonicalRole == AppRoles.serviceProvider) {
              final rawCats = data['categories'];
              List<String> providerCats = [];
              if (rawCats is List) {
                providerCats = rawCats
                    .map((e) => e.toString().trim())
                    .where((e) => e.isNotEmpty)
                    .toList();
              } else if (data['category'] is String &&
                  (data['category'] as String).trim().isNotEmpty) {
                providerCats = [(data['category'] as String).trim()];
              } else if (data['trade'] is String &&
                  (data['trade'] as String).trim().isNotEmpty) {
                providerCats = [(data['trade'] as String).trim()];
              }

              final trade = (data['trade'] as String?)?.trim() ??
                  (providerCats.isNotEmpty ? providerCats.first : 'Service Specialist');

              liveProviders.add(
                AdminProviderItem(
                  id: doc.id,
                  name: name,
                  email: email,
                  phone: phone,
                  password: password,
                  trade: trade,
                  categories: providerCats,
                  rating: (data['rating'] as num?)?.toDouble() ?? 5.0,
                  completedJobs: (data['completedJobs'] as num?)?.toInt() ?? 0,
                  isVerified: isVerified,
                  joinedDate: joinedFormatted,
                ),
              );
            } else if (canonicalRole == AppRoles.customer) {
              liveCustomers.add(
                AdminCustomerItem(
                  id: doc.id,
                  name: name,
                  email: email,
                  phone: phone,
                  password: password,
                  totalBookings: (data['totalBookings'] as num?)?.toInt() ?? 0,
                  joinedDate: joinedFormatted,
                  isActive: data['isActive'] as bool? ?? true,
                ),
              );
            } else if (canonicalRole != AppRoles.admin) {
              unassigned.add({
                'id': doc.id,
                'name': name,
                'email': email,
                'phone': phone,
                'rawRole': rawRole ?? 'Unassigned',
              });
            }
          }

          setState(() {
            _providersList = liveProviders;
            _usersList = liveCustomers;
            _unassignedRoleUsers = unassigned;
            _isLoading = false;
            _errorMessage = null;
          });
        },
        onError: (err) {
          debugPrint('Firestore directory stream error: $err');
          if (mounted) {
            setState(() {
              _isLoading = false;
              _errorMessage = 'Could not sync Firestore data: $err';
            });
          }
        },
      );
    } catch (e) {
      debugPrint('Error starting directory stream: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to connect to Firebase: $e';
        });
      }
    }
  }

  Future<void> _fetchLiveDirectoryData() async {
    setState(() => _isLoading = true);
    _subscribeToLiveDirectory();
  }

  List<AdminProviderItem> get _verificationQueue =>
      _providersList.where((p) => !p.isVerified).toList();

  List<AdminProviderItem> get _filteredProviders {
    final query = _providerSearchQuery.trim().toLowerCase();
    final list = _providersList.where((p) {
      if (query.isEmpty) return true;
      return p.name.toLowerCase().contains(query) ||
          p.trade.toLowerCase().contains(query) ||
          p.email.toLowerCase().contains(query);
    }).toList();

    switch (_providerSort) {
      case 'Name (Z-A)':
        list.sort((a, b) => b.name.compareTo(a.name));
        break;
      case 'Rating (High-Low)':
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'Verified First':
        list.sort((a, b) {
          if (a.isVerified == b.isVerified) return a.name.compareTo(b.name);
          return a.isVerified ? -1 : 1;
        });
        break;
      case 'Name (A-Z)':
      default:
        list.sort((a, b) => a.name.compareTo(b.name));
        break;
    }
    return list;
  }

  List<AdminCustomerItem> get _filteredUsers {
    final query = _userSearchQuery.trim().toLowerCase();
    final list = _usersList.where((u) {
      if (query.isEmpty) return true;
      return u.name.toLowerCase().contains(query) ||
          u.email.toLowerCase().contains(query) ||
          u.phone.contains(query);
    }).toList();

    switch (_userSort) {
      case 'Name (Z-A)':
        list.sort((a, b) => b.name.compareTo(a.name));
        break;
      case 'Bookings (High-Low)':
        list.sort((a, b) => b.totalBookings.compareTo(a.totalBookings));
        break;
      case 'Email (A-Z)':
        list.sort((a, b) => a.email.compareTo(b.email));
        break;
      case 'Name (A-Z)':
      default:
        list.sort((a, b) => a.name.compareTo(b.name));
        break;
    }
    return list;
  }

  Future<void> _toggleProviderVerification(AdminProviderItem provider) async {
    try {
      final newStatus = !provider.isVerified;
      await FirebaseFirestore.instance.collection('users').doc(provider.id).update({
        'isVerified': newStatus,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      if (!mounted) return;
      UiHelper.showSnackBar(
        context,
        newStatus
            ? '${provider.name} is now Verified ✅'
            : 'Revoked verification for ${provider.name}',
      );
    } catch (e) {
      if (!mounted) return;
      UiHelper.showSnackBar(context, 'Failed to update verification: $e', isError: true);
    }
  }

  Future<void> _updateProviderCategoryInFirestore(String uid, String newCategory) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'categories': [newCategory],
        'trade': newCategory,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      if (!mounted) return;
      UiHelper.showSnackBar(context, 'Assigned $newCategory to provider ✅');
    } catch (e) {
      if (!mounted) return;
      UiHelper.showSnackBar(context, 'Failed to update category: $e', isError: true);
    }
  }

  Future<void> _updateUserRoleInFirestore(String uid, String newRole) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'role': newRole,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      if (!mounted) return;
      UiHelper.showSnackBar(
        context,
        'Updated account role to ${AppRoles.displayName(newRole)} ✅ (Active session terminated on user device)',
      );
    } catch (e) {
      if (!mounted) return;
      UiHelper.showSnackBar(context, 'Failed to update role: $e', isError: true);
    }
  }

  void _openProviderDetails(AdminProviderItem provider) {
    showAdminProviderDetailsDialog(
      context: context,
      provider: provider,
      onToggleVerification: () => _toggleProviderVerification(provider),
      onOpenAssignCategory: () => showAdminAssignCategoryDialog(
        context: context,
        provider: provider,
        onSaveCategory: _updateProviderCategoryInFirestore,
      ),
    );
  }

  void _openCategoryManagementDialog() {
    showAdminCategoryOverviewDialog(
      context: context,
      categoryStatusMap: _categoryStatusMap,
      getProviderCount: _getProviderCountForCategory,
      onStatusChanged: () => setState(() {}),
    );
  }

  void _openFixRoleDialog() {
    showAdminFixRoleDialog(
      context: context,
      unassignedRoleUsers: _unassignedRoleUsers,
      onAssignRole: _updateUserRoleInFirestore,
    );
  }

  void _openChangeRoleDialog({
    required String uid,
    required String currentRole,
    required String name,
    String? email,
  }) {
    showAdminChangeRoleDialog(
      context: context,
      uid: uid,
      currentRole: currentRole,
      name: name,
      email: email,
      onUpdateRole: _updateUserRoleInFirestore,
    );
  }

  @override
  Widget build(BuildContext context) {
    final userController = context.watch<UserController>();
    final String displayName =
        userController.userName.isNotEmpty ? userController.userName : 'System Administrator';
    final String initialLetter = displayName.isNotEmpty ? displayName[0].toUpperCase() : 'A';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 1,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.adminProfile),
              child: CircleAvatar(
                radius: context.widthPct(0.048),
                backgroundColor: AppColors.card,
                child: Text(
                  initialLetter,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            UiHelper.horizontalSpace(context, 0.03),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'WorkBridge Administration',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.card.withValues(alpha: 0.75),
                      fontSize: context.respFont(11),
                    ),
                  ),
                  Text(
                    displayName,
                    style: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.card,
                      fontSize: context.respFont(15.5),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.dataset_rounded, color: AppColors.card),
            tooltip: 'Data Management Hub',
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.adminDataManagement),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded, color: AppColors.card),
            onPressed: () =>
                UiHelper.showSnackBar(context, 'System running smoothly. No alerts.'),
          ),
          IconButton(
            icon: const Icon(Icons.shield_outlined, color: AppColors.card),
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.adminProfile),
          ),
          UiHelper.horizontalSpace(context, 0.015),
        ],
      ),
      body: SafeArea(
        child: switch (_currentIndex) {
          1 => _buildProvidersTab(context),
          2 => _buildUsersTab(context),
          3 => const AdminReportsTab(),
          _ => _buildDashboardHome(context, displayName),
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == 4) {
            Navigator.of(context).pushNamed(AppRoutes.adminProfile);
          } else {
            setState(() => _currentIndex = index);
          }
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.secondaryText,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.engineering_rounded), label: 'Providers'),
          BottomNavigationBarItem(icon: Icon(Icons.people_rounded), label: 'Users'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics_rounded), label: 'Reports'),
          BottomNavigationBarItem(icon: Icon(Icons.account_circle_rounded), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildDashboardHome(BuildContext context, String displayName) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: context.widthPct(0.045),
        vertical: context.heightPct(0.018),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: context.widthPct(0.91),
            padding: EdgeInsets.all(context.widthPct(0.045)),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF002B49), Color(0xFF0047AB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0047AB).withValues(alpha: 0.3),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.widthPct(0.025),
                        vertical: context.heightPct(0.005),
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.card.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                      ),
                      child: Text(
                        'SUPER ADMIN PORTAL',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.card,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          fontSize: context.respFont(10),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.greenAccent.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(radius: 3, backgroundColor: Colors.greenAccent),
                          SizedBox(width: 4),
                          Text(
                            'Systems Operational',
                            style: TextStyle(
                              color: Colors.greenAccent,
                              fontWeight: FontWeight.w700,
                              fontSize: 10.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                UiHelper.verticalSpace(context, 0.015),
                Text(
                  'Welcome, $displayName',
                  style: AppTextStyles.headlineSmall.copyWith(
                    color: AppColors.card,
                    fontWeight: FontWeight.w800,
                    fontSize: context.respFont(18),
                  ),
                ),
                UiHelper.verticalSpace(context, 0.006),
                Text(
                  'Overview of platform transactions, provider verifications & user stats.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.card.withValues(alpha: 0.85),
                    fontSize: context.respFont(12),
                  ),
                ),
              ],
            ),
          ),
          if (_unassignedRoleUsers.isNotEmpty) ...[
            UiHelper.verticalSpace(context, 0.02),
            Container(
              width: context.widthPct(0.91),
              padding: EdgeInsets.all(context.widthPct(0.035)),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
                border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: AppColors.error),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_unassignedRoleUsers.length} Account(s) with Invalid Roles',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.error,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Found accounts with unrecognized roles. Review and assign valid roles to grant platform access.',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.mainText,
                            fontSize: context.respFont(10.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: _openFixRoleDialog,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.error,
                      textStyle: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    child: const Text('Review'),
                  ),
                ],
              ),
            ),
          ],
          UiHelper.verticalSpace(context, 0.025),
          Row(
            children: [
              Expanded(
                child: AdminMetricCard(
                  title: 'Total Customers',
                  value: _isLoading ? '...' : '${_usersList.length} Users',
                  icon: Icons.people_alt_rounded,
                  iconColor: AppColors.primary,
                ),
              ),
              UiHelper.horizontalSpace(context, 0.03),
              Expanded(
                child: AdminMetricCard(
                  title: 'Active Providers',
                  value: _isLoading
                      ? '...'
                      : '${_providersList.where((p) => p.isVerified).length} / ${_providersList.length}',
                  icon: Icons.handyman_rounded,
                  iconColor: AppColors.accent,
                ),
              ),
            ],
          ),
          UiHelper.verticalSpace(context, 0.015),
          Row(
            children: [
              Expanded(
                child: AdminMetricCard(
                  title: 'Verification Queue',
                  value: _isLoading ? '...' : '${_verificationQueue.length} Pending',
                  icon: Icons.pending_actions_rounded,
                  iconColor: Colors.amber.shade800,
                ),
              ),
              UiHelper.horizontalSpace(context, 0.03),
              Expanded(
                child: AdminMetricCard(
                  title: 'Completed Jobs',
                  value: _isLoading
                      ? '...'
                      : '${_providersList.fold<int>(0, (totalJobs, p) => totalJobs + p.completedJobs)} Gigs',
                  icon: Icons.task_alt_rounded,
                  iconColor: AppColors.success,
                ),
              ),
            ],
          ),
          UiHelper.verticalSpace(context, 0.028),
          Text(
            'Management & Setup Modules',
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
              fontSize: context.respFont(16),
            ),
          ),
          UiHelper.verticalSpace(context, 0.015),
          Row(
            children: [
              Expanded(
                child: AdminModuleTile(
                  title: 'Manage\nProviders',
                  icon: Icons.engineering_rounded,
                  color: const Color(0xFF0047AB),
                  onTap: () => setState(() => _currentIndex = 1),
                ),
              ),
              UiHelper.horizontalSpace(context, 0.03),
              Expanded(
                child: AdminModuleTile(
                  title: 'Manage\nCustomers',
                  icon: Icons.group_rounded,
                  color: AppColors.primary,
                  onTap: () => setState(() => _currentIndex = 2),
                ),
              ),
            ],
          ),
          UiHelper.verticalSpace(context, 0.015),
          Row(
            children: [
              Expanded(
                child: AdminModuleTile(
                  title: 'Category\nManagement',
                  icon: Icons.category_rounded,
                  color: const Color(0xFF0047AB),
                  onTap: _openCategoryManagementDialog,
                ),
              ),
              UiHelper.horizontalSpace(context, 0.03),
              Expanded(
                child: AdminModuleTile(
                  title: 'Role Audit\n& Security',
                  icon: Icons.security_rounded,
                  color: Colors.teal.shade700,
                  onTap: _openFixRoleDialog,
                ),
              ),
            ],
          ),
          UiHelper.verticalSpace(context, 0.015),
          Row(
            children: [
              Expanded(
                child: AdminModuleTile(
                  title: 'Data\nManagement',
                  icon: Icons.dataset_rounded,
                  color: const Color(0xFF002B49),
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.adminDataManagement),
                ),
              ),
              UiHelper.horizontalSpace(context, 0.03),
              Expanded(
                child: AdminModuleTile(
                  title: 'Quick Add\nCustomer',
                  icon: Icons.person_add_rounded,
                  color: AppColors.accent,
                  onTap: () => UiHelper.showAddCustomerDialog(
                    context,
                    onCustomerAdded: _fetchLiveDirectoryData,
                  ),
                ),
              ),
            ],
          ),
          UiHelper.verticalSpace(context, 0.028),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Platform Service Categories',
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                        fontSize: context.respFont(15.5),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '8 main service categories & technician coverage',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.secondaryText,
                        fontSize: context.respFont(11),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: _openCategoryManagementDialog,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Manage All (8)',
                      style: TextStyle(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                        fontSize: context.respFont(11.5),
                      ),
                    ),
                    const SizedBox(width: 3),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: context.respFont(10),
                      color: AppColors.accent,
                    ),
                  ],
                ),
              ),
            ],
          ),
          UiHelper.verticalSpace(context, 0.015),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: ServiceCategory.all8Categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 14,
              crossAxisSpacing: 8,
              childAspectRatio: 0.66,
            ),
            itemBuilder: (context, index) {
              final cat = ServiceCategory.all8Categories[index];
              final count = _getProviderCountForCategory(cat.id);
              final isCatActive = _categoryStatusMap[cat.id] ?? true;

              return InkWell(
                onTap: _openCategoryManagementDialog,
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: context.widthPct(0.16),
                          height: context.widthPct(0.16),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isCatActive
                                  ? AppColors.border
                                  : AppColors.error.withValues(alpha: 0.5),
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x060F172A),
                                blurRadius: 8,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Icon(
                              cat.icon,
                              color: isCatActive ? cat.accentColor : AppColors.secondaryText,
                              size: context.respFont(23),
                            ),
                          ),
                        ),
                        Positioned(
                          top: -4,
                          right: -4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: count > 0 ? AppColors.primary : AppColors.secondaryText,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.card, width: 1.5),
                            ),
                            child: Text(
                              '$count',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    UiHelper.verticalSpace(context, 0.006),
                    SizedBox(
                      width: context.widthPct(0.2),
                      child: Text(
                        cat.name,
                        style: AppTextStyles.caption.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isCatActive ? AppColors.mainText : AppColors.secondaryText,
                          fontSize: context.respFont(10.5),
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          UiHelper.verticalSpace(context, 0.028),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Provider Verification Queue',
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                    fontSize: context.respFont(15.5),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${_verificationQueue.length} Pending Review',
                  style: TextStyle(
                    color: Colors.amber.shade900,
                    fontWeight: FontWeight.w700,
                    fontSize: context.respFont(11),
                  ),
                ),
              ),
            ],
          ),
          UiHelper.verticalSpace(context, 0.015),
          if (_verificationQueue.isEmpty)
            Container(
              width: context.widthPct(0.91),
              padding: EdgeInsets.all(context.widthPct(0.06)),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  const Icon(Icons.verified_user_rounded, color: AppColors.success, size: 36),
                  const SizedBox(height: 8),
                  Text(
                    'All verifications processed!',
                    style: AppTextStyles.titleSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    'No provider applications awaiting administrative action.',
                    style: AppTextStyles.caption.copyWith(color: AppColors.secondaryText),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _verificationQueue.length,
              separatorBuilder: (_, __) => UiHelper.verticalSpace(context, 0.012),
              itemBuilder: (context, index) {
                final item = _verificationQueue[index];
                return Container(
                  padding: EdgeInsets.all(context.widthPct(0.04)),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              style: AppTextStyles.titleSmall.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                                fontSize: context.respFont(14),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            item.joinedDate,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.secondaryText,
                              fontSize: context.respFont(10.5),
                            ),
                          ),
                        ],
                      ),
                      UiHelper.verticalSpace(context, 0.004),
                      Text(
                        item.trade,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w600,
                          fontSize: context.respFont(12),
                        ),
                      ),
                      UiHelper.verticalSpace(context, 0.004),
                      Row(
                        children: [
                          const Icon(Icons.email_outlined, size: 14, color: AppColors.secondaryText),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.email.isNotEmpty ? item.email : 'No email provided',
                              style: AppTextStyles.caption.copyWith(color: AppColors.secondaryText),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      UiHelper.verticalSpace(context, 0.012),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                side: const BorderSide(color: AppColors.border, width: 1.2),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () => _openProviderDetails(item),
                              child: const Text('Inspect'),
                            ),
                          ),
                          UiHelper.horizontalSpace(context, 0.03),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.success,
                                foregroundColor: AppColors.card,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () => _toggleProviderVerification(item),
                              child: const Text('Approve'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          UiHelper.verticalSpace(context, 0.025),
          UiHelper.customCard(
            context: context,
            widthFraction: 0.91,
            padding: EdgeInsets.all(context.widthPct(0.04)),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(context.widthPct(0.025)),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0047AB).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings_rounded,
                    color: Color(0xFF0047AB),
                  ),
                ),
                UiHelper.horizontalSpace(context, 0.03),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Administrator Profile',
                        style: AppTextStyles.titleSmall.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                          fontSize: context.respFont(14),
                        ),
                      ),
                      Text(
                        'System credentials, security & master configurations',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.secondaryText,
                          fontSize: context.respFont(11.5),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: AppColors.secondaryText,
                  ),
                  onPressed: () => Navigator.of(context).pushNamed(AppRoutes.adminProfile),
                ),
              ],
            ),
          ),
          UiHelper.verticalSpace(context, 0.02),
        ],
      ),
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _errorMessage!,
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
          ),
          TextButton(
            onPressed: _fetchLiveDirectoryData,
            child: const Text('Retry', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildProvidersTab(BuildContext context) {
    final filtered = _filteredProviders;

    return RefreshIndicator(
      onRefresh: _fetchLiveDirectoryData,
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: context.widthPct(0.045),
          vertical: context.heightPct(0.018),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AdminDirectoryHeader(
              title: 'Service Providers',
              subtitle: 'Live Firestore technician directory & status',
              countBadgeText: _isLoading ? 'Syncing...' : '${filtered.length} Providers',
              onAddPressed: () => UiHelper.showAddServiceProviderDialog(
                context,
                onProviderAdded: _fetchLiveDirectoryData,
              ),
            ),
            if (_errorMessage != null) ...[
              UiHelper.verticalSpace(context, 0.012),
              _buildErrorBanner(),
            ],
            UiHelper.verticalSpace(context, 0.015),
            UiHelper.searchAndSortBar(
              context: context,
              controller: _providerSearchController,
              hintText: 'Search provider or trade...',
              selectedSort: _providerSort,
              sortOptions: _providerSortOptions,
              onChanged: (val) => setState(() => _providerSearchQuery = val),
              onClear: () => setState(() {
                _providerSearchController.clear();
                _providerSearchQuery = '';
              }),
              onSortChanged: (newSort) => setState(() => _providerSort = newSort),
            ),
            UiHelper.verticalSpace(context, 0.015),
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (filtered.isEmpty)
              _buildEmptyDirectoryState(
                context,
                _providersList.isEmpty
                    ? 'No registered service providers found in Firestore'
                    : 'No matching service providers found',
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => UiHelper.verticalSpace(context, 0.012),
                itemBuilder: (context, index) {
                  final provider = filtered[index];
                  return AdminProviderCard(
                    provider: provider,
                    onChangeRole: () => _openChangeRoleDialog(
                      uid: provider.id,
                      currentRole: AppRoles.serviceProvider,
                      name: provider.name,
                      email: provider.email,
                    ),
                    onInspect: () => _openProviderDetails(provider),
                    onToggleVerification: () => _toggleProviderVerification(provider),
                  );
                },
              ),
            UiHelper.verticalSpace(context, 0.02),
          ],
        ),
      ),
    );
  }

  Widget _buildUsersTab(BuildContext context) {
    final filtered = _filteredUsers;

    return RefreshIndicator(
      onRefresh: _fetchLiveDirectoryData,
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: context.widthPct(0.045),
          vertical: context.heightPct(0.018),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AdminDirectoryHeader(
              title: 'Customer Directory',
              subtitle: 'Live Firestore customer directory & activity',
              countBadgeText: _isLoading ? 'Syncing...' : '${filtered.length} Customers',
              onAddPressed: () => UiHelper.showAddCustomerDialog(
                context,
                onCustomerAdded: _fetchLiveDirectoryData,
              ),
            ),
            if (_errorMessage != null) ...[
              UiHelper.verticalSpace(context, 0.012),
              _buildErrorBanner(),
            ],
            UiHelper.verticalSpace(context, 0.015),
            UiHelper.searchAndSortBar(
              context: context,
              controller: _userSearchController,
              hintText: 'Search customer name or email...',
              selectedSort: _userSort,
              sortOptions: _userSortOptions,
              onChanged: (val) => setState(() => _userSearchQuery = val),
              onClear: () => setState(() {
                _userSearchController.clear();
                _userSearchQuery = '';
              }),
              onSortChanged: (newSort) => setState(() => _userSort = newSort),
            ),
            UiHelper.verticalSpace(context, 0.015),
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (filtered.isEmpty)
              _buildEmptyDirectoryState(
                context,
                _usersList.isEmpty
                    ? 'No customer accounts found in Firestore'
                    : 'No matching customer accounts found',
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => UiHelper.verticalSpace(context, 0.012),
                itemBuilder: (context, index) {
                  final customer = filtered[index];
                  return AdminCustomerCard(
                    customer: customer,
                    onChangeRole: () => _openChangeRoleDialog(
                      uid: customer.id,
                      currentRole: AppRoles.customer,
                      name: customer.name,
                      email: customer.email,
                    ),
                  );
                },
              ),
            UiHelper.verticalSpace(context, 0.02),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyDirectoryState(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: context.heightPct(0.08)),
        child: Column(
          children: [
            Icon(
              Icons.person_search_rounded,
              size: 48,
              color: AppColors.secondaryText.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: AppTextStyles.titleSmall.copyWith(
                color: AppColors.secondaryText,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
