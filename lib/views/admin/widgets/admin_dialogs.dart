import 'package:flutter/material.dart';

import '../../../core/services/firebase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/media_query_helper.dart';
import '../../../core/utils/ui_helper.dart';
import '../../../models/service_category_model.dart';
import '../../../models/user_model.dart';

/// Dialog for creating a new customer account from the Admin portal.
class AddCustomerDialog extends StatefulWidget {
  final VoidCallback? onCustomerAdded;

  const AddCustomerDialog({super.key, this.onCustomerAdded});

  @override
  State<AddCustomerDialog> createState() => _AddCustomerDialogState();
}

class _AddCustomerDialogState extends State<AddCustomerDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  bool _obscurePassword = true;
  bool _isLoading = false;
  final String _selectedRole = AppRoles.customer;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final result = await FirebaseService().adminCreateCustomer(
        email: _emailController.text,
        password: _passwordController.text,
        role: _selectedRole,
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);

      final String createdUid = result['uid'] as String? ?? '';
      UiHelper.showSnackBar(
        context,
        'Customer "${_emailController.text.trim()}" created successfully! ($createdUid)',
      );
      widget.onCustomerAdded?.call();
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        UiHelper.showSnackBar(
          context,
          e.toString().replaceFirst('Exception: ', ''),
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        side: const BorderSide(color: AppColors.border, width: 1.2),
      ),
      elevation: 10,
      shadowColor: AppColors.primary.withValues(alpha: 0.2),
      titlePadding: EdgeInsets.fromLTRB(
        MediaQueryHelper.width(context, 0.06),
        MediaQueryHelper.height(context, 0.025),
        MediaQueryHelper.width(context, 0.06),
        0,
      ),
      contentPadding: EdgeInsets.fromLTRB(
        MediaQueryHelper.width(context, 0.06),
        MediaQueryHelper.height(context, 0.015),
        MediaQueryHelper.width(context, 0.06),
        0,
      ),
      actionsPadding: EdgeInsets.fromLTRB(
        MediaQueryHelper.width(context, 0.06),
        MediaQueryHelper.height(context, 0.015),
        MediaQueryHelper.width(context, 0.06),
        MediaQueryHelper.height(context, 0.024),
      ),
      title: _DialogHeader(
        icon: Icons.person_add_rounded,
        title: 'Add Customer',
        subtitle: 'Create new client account',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UiHelper.customTextField(
                context: context,
                controller: _emailController,
                labelText: 'Email Address',
                hintText: 'customer@example.com',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                enabled: !_isLoading,
                widthFraction: 1.0,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter an email address';
                  }
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(val.trim())) {
                    return 'Please enter a valid email format';
                  }
                  return null;
                },
              ),
              SizedBox(height: MediaQueryHelper.height(context, 0.016)),
              UiHelper.customTextField(
                context: context,
                controller: _passwordController,
                labelText: 'Password',
                hintText: 'Enter secure password',
                prefixIcon: Icons.lock_outline_rounded,
                obscureText: _obscurePassword,
                enabled: !_isLoading,
                widthFraction: 1.0,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    size: 20,
                    color: AppColors.secondaryText,
                  ),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter a password';
                  }
                  if (val.trim().length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),
              SizedBox(height: MediaQueryHelper.height(context, 0.016)),
              UiHelper.customDropdown<String>(
                context: context,
                labelText: 'Role',
                value: _selectedRole,
                prefixIcon: Icons.shield_outlined,
                widthFraction: 1.0,
                items: const [
                  DropdownMenuItem(
                    value: AppRoles.customer,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.person_rounded, size: 18, color: AppColors.primary),
                        SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Customer',
                            style: TextStyle(fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                onChanged: null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        _DialogActionRow(
          isLoading: _isLoading,
          submitLabel: 'Add Customer',
          onCancel: () => Navigator.of(context).pop(),
          onSubmit: _handleSubmit,
        ),
      ],
    );
  }
}

/// Dialog for creating a new service provider account from the Admin portal.
class AddServiceProviderDialog extends StatefulWidget {
  final VoidCallback? onProviderAdded;

  const AddServiceProviderDialog({super.key, this.onProviderAdded});

  @override
  State<AddServiceProviderDialog> createState() => _AddServiceProviderDialogState();
}

class _AddServiceProviderDialogState extends State<AddServiceProviderDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _passwordController;

  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isVerified = true;
  final String _selectedRole = AppRoles.serviceProvider;

  List<ServiceCategory> _categories = [];
  String? _selectedCategory;
  bool _isLoadingCategories = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _passwordController = TextEditingController();
    _loadDynamicCategories();
  }

  Future<void> _loadDynamicCategories() async {
    try {
      final cats = await FirebaseService().fetchCategories();
      if (!mounted) return;
      setState(() {
        _categories = cats;
        if (cats.isNotEmpty) {
          _selectedCategory = cats.first.name;
        }
        _isLoadingCategories = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _categories = ServiceCategory.all8Categories;
        _selectedCategory = ServiceCategory.all8Categories.first.name;
        _isLoadingCategories = false;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null || _selectedCategory!.isEmpty) {
      UiHelper.showSnackBar(context, 'Please select a service category', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await FirebaseService().adminCreateServiceProvider(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text.trim(),
        category: _selectedCategory!,
        isVerified: _isVerified,
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);

      final String createdUid = result['uid'] as String? ?? '';
      UiHelper.showSnackBar(
        context,
        'Service Provider "${_nameController.text.trim()}" created successfully! ($createdUid)',
      );
      widget.onProviderAdded?.call();
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        UiHelper.showSnackBar(
          context,
          e.toString().replaceFirst('Exception: ', ''),
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        side: const BorderSide(color: AppColors.border, width: 1.2),
      ),
      elevation: 10,
      shadowColor: AppColors.primary.withValues(alpha: 0.2),
      titlePadding: EdgeInsets.fromLTRB(
        MediaQueryHelper.width(context, 0.06),
        MediaQueryHelper.height(context, 0.025),
        MediaQueryHelper.width(context, 0.06),
        0,
      ),
      contentPadding: EdgeInsets.fromLTRB(
        MediaQueryHelper.width(context, 0.06),
        MediaQueryHelper.height(context, 0.015),
        MediaQueryHelper.width(context, 0.06),
        0,
      ),
      actionsPadding: EdgeInsets.fromLTRB(
        MediaQueryHelper.width(context, 0.06),
        MediaQueryHelper.height(context, 0.015),
        MediaQueryHelper.width(context, 0.06),
        MediaQueryHelper.height(context, 0.024),
      ),
      title: _DialogHeader(
        icon: Icons.engineering_rounded,
        title: 'Add Service Provider',
        subtitle: 'Register new certified technician',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UiHelper.customTextField(
                context: context,
                controller: _nameController,
                labelText: 'Full Name',
                hintText: 'e.g. Ramesh Patel',
                prefixIcon: Icons.badge_outlined,
                enabled: !_isLoading,
                widthFraction: 1.0,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter provider full name';
                  }
                  return null;
                },
              ),
              SizedBox(height: MediaQueryHelper.height(context, 0.014)),
              UiHelper.customTextField(
                context: context,
                controller: _emailController,
                labelText: 'Email Address',
                hintText: 'provider@example.com',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                enabled: !_isLoading,
                widthFraction: 1.0,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter an email address';
                  }
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(val.trim())) {
                    return 'Please enter a valid email format';
                  }
                  return null;
                },
              ),
              SizedBox(height: MediaQueryHelper.height(context, 0.014)),
              UiHelper.customTextField(
                context: context,
                controller: _phoneController,
                labelText: 'Phone Number',
                hintText: '+91 98765 43210',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                enabled: !_isLoading,
                widthFraction: 1.0,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter contact phone number';
                  }
                  if (val.trim().length < 7) {
                    return 'Please enter a valid phone number';
                  }
                  return null;
                },
              ),
              SizedBox(height: MediaQueryHelper.height(context, 0.014)),
              UiHelper.customTextField(
                context: context,
                controller: _passwordController,
                labelText: 'Password',
                hintText: 'Enter secure password',
                prefixIcon: Icons.lock_outline_rounded,
                obscureText: _obscurePassword,
                enabled: !_isLoading,
                widthFraction: 1.0,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    size: 20,
                    color: AppColors.secondaryText,
                  ),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter a password';
                  }
                  if (val.trim().length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),
              SizedBox(height: MediaQueryHelper.height(context, 0.014)),
              UiHelper.customDropdown<String>(
                context: context,
                labelText: 'Assigned Role',
                value: _selectedRole,
                prefixIcon: Icons.shield_outlined,
                widthFraction: 1.0,
                items: const [
                  DropdownMenuItem(
                    value: AppRoles.serviceProvider,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.handyman_rounded, size: 18, color: AppColors.accent),
                        SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Service Provider',
                            style: TextStyle(fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                onChanged: null,
              ),
              SizedBox(height: MediaQueryHelper.height(context, 0.014)),
              if (_isLoadingCategories)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Center(
                    child: SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              else
                UiHelper.customDropdown<String>(
                  context: context,
                  labelText: 'Service Category (From Database)',
                  hintText: 'Select category from DB',
                  value: _selectedCategory,
                  prefixIcon: Icons.category_rounded,
                  widthFraction: 1.0,
                  items: _categories.map((cat) {
                    return DropdownMenuItem<String>(
                      value: cat.name,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(cat.icon, size: 18, color: cat.accentColor),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              cat.name,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: _isLoading
                      ? null
                      : (val) {
                          if (val != null) {
                            setState(() => _selectedCategory = val);
                          }
                        },
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please select a service category';
                    }
                    return null;
                  },
                ),
              SizedBox(height: MediaQueryHelper.height(context, 0.01)),
              UiHelper.customCheckbox(
                context: context,
                value: _isVerified,
                widthFraction: 1.0,
                onChanged: _isLoading
                    ? (_) {}
                    : (val) {
                        setState(() => _isVerified = val ?? true);
                      },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mark as Verified Provider',
                      style: AppTextStyles.labelMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                        fontSize: MediaQueryHelper.responsiveFont(context, 13),
                      ),
                    ),
                    Text(
                      'Immediately eligible for customer gig booking and dispatch',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.secondaryText,
                        fontSize: MediaQueryHelper.responsiveFont(context, 11),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        _DialogActionRow(
          isLoading: _isLoading,
          submitLabel: 'Add Provider',
          onCancel: () => Navigator.of(context).pop(),
          onSubmit: _handleSubmit,
        ),
      ],
    );
  }
}

/// Dialog for creating a new service category in Cloud Firestore.
class AddCategoryDialog extends StatefulWidget {
  final VoidCallback? onCategoryAdded;

  const AddCategoryDialog({super.key, this.onCategoryAdded});

  @override
  State<AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<AddCategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  String _selectedIconKey = 'category';
  String _selectedColorHex = '#00B4D8';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _descController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final icon = ServiceCategory.iconFromKey(_selectedIconKey);
      final color = ServiceCategory.colorFromHex(_selectedColorHex);

      final created = await FirebaseService().adminCreateCategory(
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        icon: icon,
        accentColor: color,
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);

      UiHelper.showSnackBar(
        context,
        'Category "${created.name}" created successfully in Firestore! (${created.id})',
      );
      widget.onCategoryAdded?.call();
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        UiHelper.showSnackBar(
          context,
          e.toString().replaceFirst('Exception: ', ''),
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        side: const BorderSide(color: AppColors.border, width: 1.2),
      ),
      elevation: 10,
      shadowColor: AppColors.primary.withValues(alpha: 0.2),
      titlePadding: EdgeInsets.fromLTRB(
        MediaQueryHelper.width(context, 0.06),
        MediaQueryHelper.height(context, 0.025),
        MediaQueryHelper.width(context, 0.06),
        0,
      ),
      contentPadding: EdgeInsets.fromLTRB(
        MediaQueryHelper.width(context, 0.06),
        MediaQueryHelper.height(context, 0.015),
        MediaQueryHelper.width(context, 0.06),
        0,
      ),
      actionsPadding: EdgeInsets.fromLTRB(
        MediaQueryHelper.width(context, 0.06),
        MediaQueryHelper.height(context, 0.015),
        MediaQueryHelper.width(context, 0.06),
        MediaQueryHelper.height(context, 0.024),
      ),
      title: _DialogHeader(
        icon: Icons.add_to_photos_rounded,
        title: 'Add New Category',
        subtitle: 'Save dynamically to Firestore categories collection',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UiHelper.customTextField(
                context: context,
                controller: _nameController,
                labelText: 'Category Name',
                hintText: 'e.g. Pest Control, Roofing, Masonry',
                prefixIcon: Icons.category_rounded,
                enabled: !_isLoading,
                widthFraction: 1.0,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter category name';
                  }
                  return null;
                },
              ),
              SizedBox(height: MediaQueryHelper.height(context, 0.014)),
              UiHelper.customTextField(
                context: context,
                controller: _descController,
                labelText: 'Description',
                hintText: 'Describe services covered in this category...',
                prefixIcon: Icons.description_outlined,
                maxLines: 2,
                enabled: !_isLoading,
                widthFraction: 1.0,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter category description';
                  }
                  return null;
                },
              ),
              SizedBox(height: MediaQueryHelper.height(context, 0.014)),
              UiHelper.customDropdown<String>(
                context: context,
                labelText: 'Category Icon',
                value: _selectedIconKey,
                prefixIcon: ServiceCategory.iconFromKey(_selectedIconKey),
                widthFraction: 1.0,
                items: ServiceCategory.availableIcons.map((item) {
                  final key = item['key'] as String;
                  final name = item['name'] as String;
                  final icon = item['icon'] as IconData;
                  return DropdownMenuItem<String>(
                    value: key,
                    child: Row(
                      children: [
                        Icon(icon, size: 20, color: AppColors.primary),
                        const SizedBox(width: 10),
                        Text(name),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: _isLoading
                    ? null
                    : (val) {
                        if (val != null) {
                          setState(() => _selectedIconKey = val);
                        }
                      },
              ),
              SizedBox(height: MediaQueryHelper.height(context, 0.014)),
              UiHelper.customDropdown<String>(
                context: context,
                labelText: 'Accent Color',
                value: _selectedColorHex,
                prefixIcon: Icons.palette_outlined,
                widthFraction: 1.0,
                items: ServiceCategory.availableColors.map((item) {
                  final hex = item['hex'] as String;
                  final name = item['name'] as String;
                  final color = item['color'] as Color;
                  return DropdownMenuItem<String>(
                    value: hex,
                    child: Row(
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(name),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: _isLoading
                    ? null
                    : (val) {
                        if (val != null) {
                          setState(() => _selectedColorHex = val);
                        }
                      },
              ),
            ],
          ),
        ),
      ),
      actions: [
        _DialogActionRow(
          isLoading: _isLoading,
          submitLabel: 'Save Category',
          onCancel: () => Navigator.of(context).pop(),
          onSubmit: _handleSubmit,
        ),
      ],
    );
  }
}

/// Dialog for viewing, adding, and toggling Firestore service categories.
class CategoriesManagementDialog extends StatefulWidget {
  final VoidCallback? onCategoryUpdated;

  const CategoriesManagementDialog({super.key, this.onCategoryUpdated});

  @override
  State<CategoriesManagementDialog> createState() => _CategoriesManagementDialogState();
}

class _CategoriesManagementDialogState extends State<CategoriesManagementDialog> {
  List<ServiceCategory> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    setState(() => _isLoading = true);
    final cats = await FirebaseService().fetchCategories();
    if (mounted) {
      setState(() {
        _categories = cats;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.category_rounded, color: AppColors.primary, size: 22),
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
                  'Dynamic Firestore categories & platform catalog',
                  style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
                ),
              ],
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: _isLoading
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          '${_categories.length} Categories',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.secondaryText,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
                        label: const Text(
                          'Add Category',
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                        ),
                        onPressed: () {
                          UiHelper.showAddCategoryDialog(
                            context,
                            onCategoryAdded: () {
                              _fetchCategories();
                              widget.onCategoryUpdated?.call();
                            },
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.45,
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: _categories.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final cat = _categories[index];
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
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  cat.id,
                                  style: const TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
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
                            value: cat.isActive,
                            activeTrackColor: AppColors.success,
                            onChanged: (val) async {
                              final updated = cat.copyWith(isActive: val);
                              setState(() {
                                _categories[index] = updated;
                              });
                              await FirebaseService().updateCategory(updated);
                              if (context.mounted) {
                                UiHelper.showSnackBar(
                                  context,
                                  val
                                      ? '${cat.name} activated on platform'
                                      : '${cat.name} deactivated on platform',
                                );
                              }
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}

class _DialogHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _DialogHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: AppColors.primary,
            size: MediaQueryHelper.responsiveFont(context, 22),
          ),
        ),
        SizedBox(width: MediaQueryHelper.width(context, 0.03)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                  fontSize: MediaQueryHelper.responsiveFont(context, 17.5),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.secondaryText,
                  fontSize: MediaQueryHelper.responsiveFont(context, 11.5),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DialogActionRow extends StatelessWidget {
  final bool isLoading;
  final String submitLabel;
  final VoidCallback onCancel;
  final VoidCallback onSubmit;

  const _DialogActionRow({
    required this.isLoading,
    required this.submitLabel,
    required this.onCancel,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: isLoading ? null : onCancel,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.secondaryText,
              side: const BorderSide(color: AppColors.border, width: 1.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
              ),
              padding: EdgeInsets.symmetric(
                vertical: MediaQueryHelper.height(context, 0.013),
              ),
            ),
            child: Text(
              'Cancel',
              style: AppTextStyles.button.copyWith(
                color: AppColors.secondaryText,
                fontWeight: FontWeight.w600,
                fontSize: MediaQueryHelper.responsiveFont(context, 13.5),
              ),
            ),
          ),
        ),
        SizedBox(width: MediaQueryHelper.width(context, 0.03)),
        Expanded(
          child: ElevatedButton(
            onPressed: isLoading ? null : onSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.card,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
              ),
              padding: EdgeInsets.symmetric(
                vertical: MediaQueryHelper.height(context, 0.013),
              ),
            ),
            child: isLoading
                ? SizedBox(
                    height: MediaQueryHelper.height(context, 0.022),
                    width: MediaQueryHelper.height(context, 0.022),
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.card),
                    ),
                  )
                : Text(
                    submitLabel,
                    style: AppTextStyles.button.copyWith(
                      color: AppColors.card,
                      fontWeight: FontWeight.w700,
                      fontSize: MediaQueryHelper.responsiveFont(context, 13.5),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
