import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shop_pandaa/data/models.dart';

/// Live catalog + client-side text search for products and shops.
class CatalogSearch {
  CatalogSearch._();

  static const scopeAll = 'Shops & products';
  static const scopeShops = 'Shops only';
  static const scopeProducts = 'Products only';

  static const scopeFilters = [scopeAll, scopeShops, scopeProducts];

  static Stream<CatalogSnapshot> catalogStream() {
    late final StreamSubscription<QuerySnapshot<Map<String, dynamic>>> productsSub;
    late final StreamSubscription<QuerySnapshot<Map<String, dynamic>>> shopsSub;

    final controller = StreamController<CatalogSnapshot>();
    var products = <ProductItem>[];
    var shops = <ShopItem>[];

    void emit() {
      if (!controller.isClosed) {
        controller.add(
          CatalogSnapshot(
            products: List.unmodifiable(products),
            shops: List.unmodifiable(shops),
          ),
        );
      }
    }

    productsSub = FirebaseFirestore.instance.collection('products').snapshots().listen(
      (snapshot) {
        products = snapshot.docs
            .map((doc) => ProductItem.fromMap(doc.id, doc.data()))
            .toList()
          ..sort((a, b) => a.title.compareTo(b.title));
        emit();
      },
      onError: controller.addError,
    );

    shopsSub = FirebaseFirestore.instance.collection('shops').snapshots().listen(
      (snapshot) {
        shops = snapshot.docs
            .map((doc) => ShopItem.fromMap(doc.id, doc.data()))
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));
        emit();
      },
      onError: controller.addError,
    );

    controller.onCancel = () async {
      await productsSub.cancel();
      await shopsSub.cancel();
    };

    return controller.stream;
  }

  static List<ProductItem> filterProducts(List<ProductItem> catalog, String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) {
      return const [];
    }

    return catalog
        .where(
          (product) =>
              _contains(product.title, needle) ||
              _contains(product.shopName, needle) ||
              _contains(product.priceLabel, needle) ||
              _contains(product.country, needle) ||
              _contains(product.badge, needle),
        )
        .toList();
  }

  static List<ShopItem> filterShops(List<ShopItem> catalog, String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) {
      return const [];
    }

    return catalog
        .where(
          (shop) => _contains(shop.name, needle) || _contains(shop.category, needle),
        )
        .toList();
  }

  static bool _contains(String? value, String needle) {
    if (value == null || value.isEmpty) {
      return false;
    }
    return value.toLowerCase().contains(needle);
  }
}

class CatalogSnapshot {
  const CatalogSnapshot({
    required this.products,
    required this.shops,
  });

  final List<ProductItem> products;
  final List<ShopItem> shops;

  int get productCount => products.length;
  int get shopCount => shops.length;
}

class SearchResults {
  const SearchResults({
    required this.products,
    required this.shops,
  });

  final List<ProductItem> products;
  final List<ShopItem> shops;

  bool get isEmpty => products.isEmpty && shops.isEmpty;
  int get totalCount => products.length + shops.length;
}

SearchResults resolveSearchResults({
  required CatalogSnapshot catalog,
  required String query,
  required String scope,
}) {
  final products = scope == CatalogSearch.scopeShops
      ? const <ProductItem>[]
      : CatalogSearch.filterProducts(catalog.products, query);
  final shops = scope == CatalogSearch.scopeProducts
      ? const <ShopItem>[]
      : CatalogSearch.filterShops(catalog.shops, query);

  return SearchResults(products: products, shops: shops);
}
