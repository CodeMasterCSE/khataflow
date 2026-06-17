class ShopProfile {
  final String shopkeeperName;
  final String storeName;
  final String? profileImagePath;
  final String? contactNumber;

  ShopProfile({
    required this.shopkeeperName,
    required this.storeName,
    this.profileImagePath,
    this.contactNumber,
  });

  ShopProfile copyWith({
    String? shopkeeperName,
    String? storeName,
    String? profileImagePath,
    String? contactNumber,
  }) {
    return ShopProfile(
      shopkeeperName: shopkeeperName ?? this.shopkeeperName,
      storeName: storeName ?? this.storeName,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      contactNumber: contactNumber ?? this.contactNumber,
    );
  }
}
