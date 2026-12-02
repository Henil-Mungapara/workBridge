/// Service provider summary displayed in the Admin directory and verification queue.
class AdminProviderItem {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? password;
  final String trade;
  final List<String> categories;
  final double rating;
  final int completedJobs;
  final bool isVerified;
  final String joinedDate;

  const AdminProviderItem({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.password,
    required this.trade,
    this.categories = const [],
    required this.rating,
    required this.completedJobs,
    required this.isVerified,
    this.joinedDate = 'Recent',
  });
}

/// Customer summary displayed in the Admin customer directory.
class AdminCustomerItem {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? password;
  final int totalBookings;
  final String joinedDate;
  final bool isActive;

  const AdminCustomerItem({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.password,
    required this.totalBookings,
    required this.joinedDate,
    required this.isActive,
  });
}
