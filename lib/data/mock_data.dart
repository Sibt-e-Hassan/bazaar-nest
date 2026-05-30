import 'package:shop_pandaa/data/models.dart';

abstract final class MockData {
  static const userName = 'Hamza Munir';
  static const userEmail = 'hamzamunir3914@gmail.com';

  static const countries = [
    'All countries',
    'India',
    'United Arab Emirates',
    'Pakistan',
    'Qatar',
  ];

  static const scopeFilters = [
    'Shops & products',
    'Shops only',
    'Products only',
  ];

  static final markets = [
    const MarketItem(
      id: 'm1',
      name: 'Gold Souk · Deira',
      location: 'Dubai, UAE',
      shopCount: 124,
    ),
    const MarketItem(
      id: 'm2',
      name: 'Saddar Market',
      location: 'Karachi, Pakistan',
      shopCount: 89,
    ),
    const MarketItem(
      id: 'm3',
      name: 'Souq Waqif',
      location: 'Doha, Qatar',
      shopCount: 56,
    ),
  ];

  static final products = [
    const ProductItem(
      id: 'p1',
      title: 'Linen blend overshirt',
      shopName: 'Dubai Souk',
      priceLabel: 'AED 189',
      badge: 'New',
    ),
    const ProductItem(
      id: 'p2',
      title: 'Handwoven tote bag',
      shopName: 'Karachi Bazaar',
      priceLabel: 'PKR 2,450',
    ),
    const ProductItem(
      id: 'p3',
      title: 'Ceramic serving set',
      shopName: 'Souq Waqif',
      priceLabel: 'QAR 320',
    ),
    const ProductItem(
      id: 'p4',
      title: 'Embroidered kurta',
      shopName: 'Saddar Market',
      priceLabel: 'PKR 4,200',
      badge: 'New',
    ),
  ];

  static final cartItems = [
    CartItem(product: products[0]),
    CartItem(product: products[1], showPrimaryAction: false),
  ];

  static ProductItem? productById(String id) {
    try {
      return products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}
