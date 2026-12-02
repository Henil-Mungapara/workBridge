import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../controllers/user_controller.dart';
import '../../core/constants/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/media_query_helper.dart';
import '../../core/utils/ui_helper.dart';

/// Descriptor for a single read-only credential row in [RoleProfileScaffold].
class ProfileFieldItem {
  final IconData icon;
  final String label;
  final String value;
  final String? copyToast;

  const ProfileFieldItem({
    required this.icon,
    required this.label,
    required this.value,
    this.copyToast,
  });
}

/// Shared, role-configurable profile scaffold for Customer, Provider, and Admin portals.
class RoleProfileScaffold extends StatefulWidget {
  final String appBarTitle;
  final String defaultDisplayName;
  final String defaultInitial;
  final String defaultEmail;
  final Color avatarBackgroundColor;
  final IconData avatarBadgeIcon;
  final Color avatarBadgeColor;
  final Widget roleBadge;
  final String viewSectionTitle;
  final String editSectionTitle;
  final String nameFieldLabel;
  final String nameFieldHint;
  final String phoneFieldLabel;
  final String phoneFieldHint;
  final String saveSuccessMessage;
  final List<ProfileFieldItem> Function(UserController user) detailRowsBuilder;
  final Widget? middleSection;
  final String securitySectionTitle;
  final IconData passwordTileIcon;
  final String passwordTileTitle;
  final String passwordTileSubtitle;
  final void Function(BuildContext context, UserController user) onPasswordTap;
  final IconData policyTileIcon;
  final String policyTileTitle;
  final String policyTileSubtitle;
  final String logoutConfirmMessage;
  final String logoutButtonLabel;
  final bool syncControllersOnlyWhenEmpty;

  const RoleProfileScaffold({
    super.key,
    required this.appBarTitle,
    required this.defaultDisplayName,
    required this.defaultInitial,
    required this.defaultEmail,
    required this.avatarBackgroundColor,
    required this.avatarBadgeIcon,
    required this.avatarBadgeColor,
    required this.roleBadge,
    required this.viewSectionTitle,
    required this.editSectionTitle,
    required this.nameFieldLabel,
    required this.nameFieldHint,
    required this.phoneFieldLabel,
    required this.phoneFieldHint,
    required this.saveSuccessMessage,
    required this.detailRowsBuilder,
    this.middleSection,
    required this.securitySectionTitle,
    required this.passwordTileIcon,
    required this.passwordTileTitle,
    required this.passwordTileSubtitle,
    required this.onPasswordTap,
    required this.policyTileIcon,
    required this.policyTileTitle,
    required this.policyTileSubtitle,
    required this.logoutConfirmMessage,
    required this.logoutButtonLabel,
    this.syncControllersOnlyWhenEmpty = true,
  });

  @override
  State<RoleProfileScaffold> createState() => _RoleProfileScaffoldState();
}

class _RoleProfileScaffoldState extends State<RoleProfileScaffold> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<UserController>();
    _nameController.text = user.userName;
    _phoneController.text = user.phone;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _onSaveProfile() async {
    final newName = _nameController.text.trim();
    final newPhone = _phoneController.text.trim();

    if (newName.isEmpty) {
      UiHelper.showSnackBar(context, 'Name cannot be empty', isError: true);
      return;
    }

    setState(() => _isSaving = true);
    await context.read<UserController>().updateProfile(
          name: newName,
          phone: newPhone,
        );

    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _isEditing = false;
    });
    UiHelper.showSnackBar(context, widget.saveSuccessMessage);
  }

  Future<void> _onLogoutPressed() async {
    final shouldLogout = await UiHelper.showConfirmationDialog(
      context: context,
      title: 'Log Out',
      message: widget.logoutConfirmMessage,
      confirmText: 'Log Out',
      cancelText: 'Cancel',
      icon: Icons.logout_rounded,
      confirmButtonColor: AppColors.primary,
    );

    if (shouldLogout == true && mounted) {
      await context.read<UserController>().logout();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.login,
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserController>();

    if (!_isEditing) {
      if (!widget.syncControllersOnlyWhenEmpty ||
          (_nameController.text.isEmpty && user.userName.isNotEmpty)) {
        _nameController.text = user.userName;
        _phoneController.text = user.phone;
      }
    }

    final String displayName =
        user.userName.isNotEmpty ? user.userName : widget.defaultDisplayName;
    final String initialLetter =
        displayName.isNotEmpty ? displayName[0].toUpperCase() : widget.defaultInitial;
    final String email = user.email.isNotEmpty ? user.email : widget.defaultEmail;
    final detailRows = widget.detailRowsBuilder(user);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: UiHelper.profileAppBar(
        context: context,
        title: widget.appBarTitle,
        isEditing: _isEditing,
        onToggleEdit: () {
          setState(() {
            _isEditing = !_isEditing;
            if (!_isEditing) {
              _nameController.text = user.userName;
              _phoneController.text = user.phone;
            }
          });
        },
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: context.widthPct(0.045),
            vertical: context.heightPct(0.015),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: context.widthPct(0.12),
                    backgroundColor: widget.avatarBackgroundColor,
                    child: Text(
                      initialLetter,
                      style: AppTextStyles.headlineLarge.copyWith(
                        color: AppColors.card,
                        fontSize: context.respFont(30),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: widget.avatarBadgeColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.avatarBadgeIcon,
                      size: 16,
                      color: AppColors.card,
                    ),
                  ),
                ],
              ),
              UiHelper.verticalSpace(context, 0.012),
              Text(
                displayName,
                style: AppTextStyles.headlineSmall.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                  fontSize: context.respFont(19),
                ),
              ),
              Text(
                email,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.secondaryText,
                  fontSize: context.respFont(12.5),
                ),
              ),
              UiHelper.verticalSpace(context, 0.008),
              widget.roleBadge,
              UiHelper.verticalSpace(context, 0.02),
              UiHelper.customCard(
                context: context,
                widthFraction: 0.91,
                padding: EdgeInsets.all(context.widthPct(0.045)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isEditing ? widget.editSectionTitle : widget.viewSectionTitle,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                        fontSize: context.respFont(15),
                      ),
                    ),
                    UiHelper.verticalSpace(context, 0.015),
                    if (_isEditing) ...[
                      UiHelper.customTextField(
                        context: context,
                        controller: _nameController,
                        labelText: widget.nameFieldLabel,
                        hintText: widget.nameFieldHint,
                        prefixIcon: Icons.person_outline_rounded,
                        widthFraction: 0.82,
                      ),
                      UiHelper.verticalSpace(context, 0.012),
                      UiHelper.customTextField(
                        context: context,
                        controller: _phoneController,
                        labelText: widget.phoneFieldLabel,
                        hintText: widget.phoneFieldHint,
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        widthFraction: 0.82,
                      ),
                      UiHelper.verticalSpace(context, 0.018),
                      UiHelper.primaryButton(
                        context: context,
                        text: 'Save Changes',
                        icon: Icons.save_rounded,
                        isLoading: _isSaving,
                        widthFraction: 0.82,
                        heightFraction: 0.055,
                        backgroundColor: AppColors.accent,
                        onPressed: _onSaveProfile,
                      ),
                    ] else
                      for (int i = 0; i < detailRows.length; i++) ...[
                        UiHelper.profileDetailRow(
                          context,
                          icon: detailRows[i].icon,
                          label: detailRows[i].label,
                          value: detailRows[i].value,
                          trailing: detailRows[i].copyToast != null
                              ? IconButton(
                                  icon: const Icon(Icons.copy_rounded, size: 16),
                                  color: AppColors.accent,
                                  onPressed: () {
                                    Clipboard.setData(ClipboardData(text: user.uid));
                                    UiHelper.showSnackBar(
                                      context,
                                      detailRows[i].copyToast!,
                                    );
                                  },
                                )
                              : null,
                        ),
                        if (i < detailRows.length - 1)
                          const Divider(height: 20, color: AppColors.border),
                      ],
                  ],
                ),
              ),
              if (widget.middleSection != null) ...[
                UiHelper.verticalSpace(context, 0.02),
                widget.middleSection!,
              ],
              UiHelper.verticalSpace(context, 0.02),
              UiHelper.customCard(
                context: context,
                widthFraction: 0.91,
                padding: EdgeInsets.all(context.widthPct(0.045)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.securitySectionTitle,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                        fontSize: context.respFont(15),
                      ),
                    ),
                    UiHelper.verticalSpace(context, 0.012),
                    UiHelper.profileSettingTile(
                      context,
                      icon: widget.passwordTileIcon,
                      title: widget.passwordTileTitle,
                      subtitle: widget.passwordTileSubtitle,
                      onTap: () => widget.onPasswordTap(context, user),
                    ),
                    const Divider(height: 16, color: AppColors.border),
                    UiHelper.profileSettingTile(
                      context,
                      icon: widget.policyTileIcon,
                      title: widget.policyTileTitle,
                      subtitle: widget.policyTileSubtitle,
                      onTap: () {
                        Navigator.of(context).pushNamed(AppRoutes.privacyPolicy);
                      },
                    ),
                  ],
                ),
              ),
              UiHelper.verticalSpace(context, 0.025),
              UiHelper.logoutButton(
                context: context,
                onPressed: _onLogoutPressed,
                label: widget.logoutButtonLabel,
              ),
              UiHelper.verticalSpace(context, 0.02),
            ],
          ),
        ),
      ),
    );
  }
}
