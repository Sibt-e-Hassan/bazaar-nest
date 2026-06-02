class ProductItem {
  const ProductItem({
    required this.id,
    required this.title,
    required this.shopName,
    required this.priceLabel,
    this.badge,
  });

  final String id;
  final String title;
  final String shopName;
  final String priceLabel;
  final String? badge;

  factory ProductItem.fromMap(String id, Map<String, dynamic> map) {
    return ProductItem(
      id: id,
      title: (map['title'] ?? '') as String,
      shopName: (map['shopName'] ?? '') as String,
      priceLabel: (map['priceLabel'] ?? '') as String,
      badge: map['badge'] as String?,
    );
  }
}

class MarketItem {
  const MarketItem({
    required this.id,
    required this.name,
    required this.location,
    required this.shopCount,
  });

  final String id;
  final String name;
  final String location;
  final int shopCount;

  factory MarketItem.fromMap(String id, Map<String, dynamic> map) {
    return MarketItem(
      id: id,
      name: (map['name'] ?? '') as String,
      location: (map['location'] ?? '') as String,
      shopCount: (map['shopCount'] ?? 0) as int,
    );
  }
}

class CartItem {
  const CartItem({
    required this.product,
    this.showPrimaryAction = true,
  });

  final ProductItem product;
  final bool showPrimaryAction;
}
