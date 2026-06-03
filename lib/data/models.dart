import 'package:cloud_firestore/cloud_firestore.dart';

class ProductItem {
  const ProductItem({
    required this.id,
    required this.title,
    required this.shopName,
    required this.priceLabel,
    this.badge,
    this.country,
    this.shopId,
    this.imageUrl,
  });

  final String id;
  final String title;
  final String shopName;
  final String priceLabel;
  final String? badge;
  final String? country;
  final String? shopId;
  final String? imageUrl;

  factory ProductItem.fromMap(String id, Map<String, dynamic> map) {
    return ProductItem(
      id: id,
      title: (map['title'] ?? '') as String,
      shopName: (map['shopName'] ?? '') as String,
      priceLabel: (map['priceLabel'] ?? '') as String,
      badge: map['badge'] as String?,
      country: map['country'] as String?,
      shopId: map['shopId'] as String?,
      imageUrl: map['imageUrl'] as String?,
    );
  }
}

class MarketItem {
  const MarketItem({
    required this.id,
    required this.name,
    required this.location,
    required this.shopCount,
    this.country,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String location;
  final int shopCount;
  final String? country;
  final String? imageUrl;

  factory MarketItem.fromMap(String id, Map<String, dynamic> map) {
    return MarketItem(
      id: id,
      name: (map['name'] ?? '') as String,
      location: (map['location'] ?? '') as String,
      shopCount: (map['shopCount'] ?? 0) as int,
      country: map['country'] as String?,
      imageUrl: map['imageUrl'] as String?,
    );
  }
}

class ShopItem {
  const ShopItem({
    required this.id,
    required this.name,
    required this.category,
    required this.marketId,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String category;
  final String marketId;
  final String? imageUrl;

  factory ShopItem.fromMap(String id, Map<String, dynamic> map) {
    return ShopItem(
      id: id,
      name: (map['name'] ?? '') as String,
      category: (map['category'] ?? '') as String,
      marketId: (map['marketId'] ?? '') as String,
      imageUrl: map['imageUrl'] as String?,
    );
  }
}

class CartLineItem {
  const CartLineItem({
    required this.product,
    this.quantity = 1,
  });

  final ProductItem product;
  final int quantity;

  String get productId => product.id;

  factory CartLineItem.fromFirestore(String docId, Map<String, dynamic> data) {
    return CartLineItem(
      product: ProductItem(
        id: docId,
        title: (data['title'] ?? '') as String,
        shopName: (data['shopName'] ?? '') as String,
        priceLabel: (data['priceLabel'] ?? '') as String,
        shopId: data['shopId'] as String?,
        imageUrl: data['imageUrl'] as String?,
        country: data['country'] as String?,
        badge: data['badge'] as String?,
      ),
      quantity: (data['quantity'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toFirestorePayload() {
    return {
      'productId': product.id,
      'title': product.title,
      'shopName': product.shopName,
      'priceLabel': product.priceLabel,
      if (product.shopId != null) 'shopId': product.shopId,
      if (product.imageUrl != null) 'imageUrl': product.imageUrl,
      if (product.country != null) 'country': product.country,
      if (product.badge != null) 'badge': product.badge,
      'quantity': quantity,
    };
  }
}

class OrderLineItem {
  const OrderLineItem({
    required this.productId,
    required this.title,
    required this.shopName,
    required this.priceLabel,
    this.quantity = 1,
    this.imageUrl,
    this.shopId,
  });

  final String productId;
  final String title;
  final String shopName;
  final String priceLabel;
  final int quantity;
  final String? imageUrl;
  final String? shopId;

  factory OrderLineItem.fromMap(Map<String, dynamic> map) {
    return OrderLineItem(
      productId: (map['productId'] ?? '') as String,
      title: (map['title'] ?? '') as String,
      shopName: (map['shopName'] ?? '') as String,
      priceLabel: (map['priceLabel'] ?? '') as String,
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      imageUrl: map['imageUrl'] as String?,
      shopId: map['shopId'] as String?,
    );
  }
}

class OrderRecord {
  const OrderRecord({
    required this.id,
    required this.userId,
    required this.items,
    required this.totalPrice,
    this.itemCount,
    this.timestamp,
    this.status,
  });

  final String id;
  final String userId;
  final List<OrderLineItem> items;
  final String totalPrice;
  final int? itemCount;
  final DateTime? timestamp;
  final String? status;

  factory OrderRecord.fromMap(String id, Map<String, dynamic> map) {
    final rawItems = map['items'];
    final items = rawItems is List
        ? rawItems
            .whereType<Map>()
            .map((item) => OrderLineItem.fromMap(Map<String, dynamic>.from(item)))
            .toList()
        : <OrderLineItem>[];

    final timestamp = map['timestamp'];
    DateTime? createdAt;
    if (timestamp is Timestamp) {
      createdAt = timestamp.toDate();
    }

    return OrderRecord(
      id: id,
      userId: (map['userId'] ?? '') as String,
      items: items,
      totalPrice: (map['totalPrice'] ?? '') as String,
      itemCount: (map['itemCount'] as num?)?.toInt(),
      timestamp: createdAt,
      status: map['status'] as String?,
    );
  }
}
