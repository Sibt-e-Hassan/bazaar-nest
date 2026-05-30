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
}

class CartItem {
  const CartItem({
    required this.product,
    this.showPrimaryAction = true,
  });

  final ProductItem product;
  final bool showPrimaryAction;
}
