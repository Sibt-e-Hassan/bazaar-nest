import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Result of a catalog seed operation.
class FirestoreSeedResult {
  const FirestoreSeedResult({
    required this.marketsWritten,
    required this.productsWritten,
    required this.shopsWritten,
    required this.skipped,
    this.message,
  });

  final int marketsWritten;
  final int productsWritten;
  final int shopsWritten;
  final bool skipped;
  final String? message;
}

/// Demo-only catalog seeder. Production data: add docs in Firebase Console using
/// the same field names as [_markets], [_shops], and [_products] — see
/// `docs/firestore_catalog_schema.md`.
abstract final class FirestoreSeed {
  static const _metaDocPath = '_meta/catalog_seed';

  /// Populates [markets] and [products] with professional sample data.
  /// Uses fixed document IDs so you can run this multiple times safely (merge).
  static Future<FirestoreSeedResult> seedShopPandaCatalog({
    bool onlyIfEmpty = false,
  }) async {
    final firestore = FirebaseFirestore.instance;

    if (onlyIfEmpty) {
      final existing = await firestore.collection('markets').limit(1).get();
      if (existing.docs.isNotEmpty) {
        return const FirestoreSeedResult(
          marketsWritten: 0,
          productsWritten: 0,
          shopsWritten: 0,
          skipped: true,
          message: 'Catalog already has data. Use force seed to refresh.',
        );
      }
    }

    final batch = firestore.batch();
    var marketCount = 0;
    var productCount = 0;
    var shopCount = 0;

    for (final market in _markets) {
      final ref = firestore.collection('markets').doc(market['id'] as String);
      batch.set(ref, {
        'name': market['name'],
        'title': market['title'],
        'shopName': market['shopName'],
        'location': market['location'],
        'shopCount': market['shopCount'],
        'country': market['country'],
        'badge': market['badge'],
        'imageUrl': market['imageUrl'],
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      marketCount++;
    }

    for (final product in _products) {
      final ref = firestore.collection('products').doc(product['id'] as String);
      final data = <String, dynamic>{
        'title': product['title'],
        'shopName': product['shopName'],
        'shopId': product['shopId'],
        'priceLabel': product['priceLabel'],
        'country': product['country'],
        'imageUrl': product['imageUrl'],
        'updatedAt': FieldValue.serverTimestamp(),
      };
      final badge = product['badge'];
      if (badge != null) {
        data['badge'] = badge;
      }
      batch.set(ref, data, SetOptions(merge: true));
      productCount++;
    }

    for (final shop in _shops) {
      final ref = firestore.collection('shops').doc(shop['id'] as String);
      batch.set(ref, {
        'name': shop['name'],
        'category': shop['category'],
        'marketId': shop['marketId'],
        'imageUrl': shop['imageUrl'],
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      shopCount++;
    }

    batch.set(
      firestore.doc(_metaDocPath),
      {
        'version': 2,
        'seededAt': FieldValue.serverTimestamp(),
        'marketCount': marketCount,
        'productCount': productCount,
        'shopCount': shopCount,
      },
      SetOptions(merge: true),
    );

    await batch.commit();

    debugPrint(
      'FirestoreSeed: wrote $marketCount markets, $productCount products, and $shopCount shops.',
    );

    return FirestoreSeedResult(
      marketsWritten: marketCount,
      productsWritten: productCount,
      shopsWritten: shopCount,
      skipped: false,
      message: 'Seeded $marketCount markets, $productCount products, and $shopCount shops.',
    );
  }

  static final List<Map<String, dynamic>> _markets = [
    {
      'id': 'market_pk_saddar',
      'name': 'Saddar Market',
      'title': 'Saddar Market',
      'shopName': 'Karachi Bazaar Collective',
      'location': 'Karachi, Pakistan',
      'shopCount': 89,
      'country': 'Pakistan',
      'badge': 'Popular',
      'imageUrl':
          'https://images.unsplash.com/photo-1604719312566-8912e9227c6a?w=800&q=80',
    },
    {
      'id': 'market_ae_gold_souk',
      'name': 'Gold Souk · Deira',
      'title': 'Gold Souk · Deira',
      'shopName': 'Dubai Souk Traders',
      'location': 'Dubai, United Arab Emirates',
      'shopCount': 124,
      'country': 'United Arab Emirates',
      'badge': 'Trending',
      'imageUrl':
          'https://images.unsplash.com/photo-1512453979798-5ea266f8880c?w=800&q=80',
    },
    {
      'id': 'market_qa_souq_waqif',
      'name': 'Souq Waqif',
      'title': 'Souq Waqif',
      'shopName': 'Doha Heritage Shops',
      'location': 'Doha, Qatar',
      'shopCount': 56,
      'country': 'Qatar',
      'badge': 'Popular',
      'imageUrl':
          'https://images.unsplash.com/photo-1586724378053-2e8f3c1e2f8a?w=800&q=80',
    },
    {
      'id': 'market_in_chandni',
      'name': 'Chandni Chowk',
      'title': 'Chandni Chowk',
      'shopName': 'Old Delhi Textile Lane',
      'location': 'New Delhi, India',
      'shopCount': 210,
      'country': 'India',
      'badge': 'Trending',
      'imageUrl':
          'https://images.unsplash.com/photo-1587970551846-0311a2e0f3e0?w=800&q=80',
    },
  ];

  static final List<Map<String, dynamic>> _products = [
    {
      'id': 'prod_pk_kurta',
      'title': 'Embroidered cotton kurta',
      'shopName': 'Junaid Jamshed Outlet',
      'shopId': 'shop_pk_jj_saddar',
      'priceLabel': 'PKR 4,200',
      'country': 'Pakistan',
      'badge': 'New',
      'imageUrl':
          'https://images.unsplash.com/photo-1594938298603-c8148c4dae35?w=800&q=80',
    },
    {
      'id': 'prod_pk_phone',
      'title': 'Galaxy A55 — unlocked',
      'shopName': 'Galaxy Mobile Hub',
      'shopId': 'shop_pk_galaxy_saddar',
      'priceLabel': 'PKR 89,999',
      'country': 'Pakistan',
      'badge': 'Popular',
      'imageUrl':
          'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=800&q=80',
    },
    {
      'id': 'prod_pk_tote',
      'title': 'Handwoven jute tote bag',
      'shopName': 'Al-Haram Gems',
      'shopId': 'shop_pk_gems_saddar',
      'priceLabel': 'PKR 2,450',
      'country': 'Pakistan',
      'badge': null,
      'imageUrl':
          'https://images.unsplash.com/photo-1590874103328-eac3a0a473c2?w=800&q=80',
    },
    {
      'id': 'prod_ae_overshirt',
      'title': 'Linen blend overshirt',
      'shopName': 'Marina Style',
      'shopId': 'shop_ae_marina_style',
      'priceLabel': 'AED 189',
      'country': 'United Arab Emirates',
      'badge': 'New',
      'imageUrl':
          'https://images.unsplash.com/photo-1434389677669-e08b4cac3105?w=800&q=80',
    },
    {
      'id': 'prod_ae_oud',
      'title': 'Oud fragrance gift set',
      'shopName': 'Arabian Oud House',
      'shopId': 'shop_ae_oud_house',
      'priceLabel': 'AED 450',
      'country': 'United Arab Emirates',
      'badge': 'Popular',
      'imageUrl':
          'https://images.unsplash.com/photo-1541643600914-78b084683601?w=800&q=80',
    },
    {
      'id': 'prod_qa_ceramic',
      'title': 'Ceramic serving set (12 pc)',
      'shopName': 'Waqif Handicrafts',
      'shopId': 'shop_qa_handicrafts',
      'priceLabel': 'QAR 320',
      'country': 'Qatar',
      'badge': null,
      'imageUrl':
          'https://images.unsplash.com/photo-1610701596007-11502861dcfa?w=800&q=80',
    },
    {
      'id': 'prod_in_silk_scarf',
      'title': 'Handloom silk scarf',
      'shopName': 'Silk Weavers Lane',
      'shopId': 'shop_in_silk_weavers',
      'priceLabel': 'INR 1,850',
      'country': 'India',
      'badge': 'Trending',
      'imageUrl':
          'https://images.unsplash.com/photo-1520903923513-f990884e5771?w=800&q=80',
    },
  ];

  static final List<Map<String, dynamic>> _shops = [
    {
      'id': 'shop_pk_jj_saddar',
      'name': 'Junaid Jamshed Outlet',
      'category': 'Clothing',
      'marketId': 'market_pk_saddar',
      'imageUrl':
          'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=800&q=80',
    },
    {
      'id': 'shop_pk_galaxy_saddar',
      'name': 'Galaxy Mobile Hub',
      'category': 'Electronics',
      'marketId': 'market_pk_saddar',
      'imageUrl':
          'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=800&q=80',
    },
    {
      'id': 'shop_pk_gems_saddar',
      'name': 'Al-Haram Gems',
      'category': 'Gems',
      'marketId': 'market_pk_saddar',
      'imageUrl':
          'https://images.unsplash.com/photo-1515562141203-7a88fb7ce338?w=800&q=80',
    },
    {
      'id': 'shop_ae_damas_gold',
      'name': 'Damas Gold Boutique',
      'category': 'Gems',
      'marketId': 'market_ae_gold_souk',
      'imageUrl':
          'https://images.unsplash.com/photo-1617038260897-41e9d3996f3c?w=800&q=80',
    },
    {
      'id': 'shop_ae_oud_house',
      'name': 'Arabian Oud House',
      'category': 'Fragrances',
      'marketId': 'market_ae_gold_souk',
      'imageUrl':
          'https://images.unsplash.com/photo-1541643600914-78b084683601?w=800&q=80',
    },
    {
      'id': 'shop_ae_marina_style',
      'name': 'Marina Style',
      'category': 'Clothing',
      'marketId': 'market_ae_gold_souk',
      'imageUrl':
          'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=800&q=80',
    },
    {
      'id': 'shop_qa_handicrafts',
      'name': 'Waqif Handicrafts',
      'category': 'Home & Decor',
      'marketId': 'market_qa_souq_waqif',
      'imageUrl':
          'https://images.unsplash.com/photo-1610701596007-11502861dcfa?w=800&q=80',
    },
    {
      'id': 'shop_qa_spice_route',
      'name': 'Spice Route Stall',
      'category': 'Food & Spices',
      'marketId': 'market_qa_souq_waqif',
      'imageUrl':
          'https://images.unsplash.com/photo-1509440159596-0249088773ff?w=800&q=80',
    },
    {
      'id': 'shop_qa_doha_threads',
      'name': 'Doha Threads',
      'category': 'Clothing',
      'marketId': 'market_qa_souq_waqif',
      'imageUrl':
          'https://images.unsplash.com/photo-1434389677669-e08b4cac3105?w=800&q=80',
    },
    {
      'id': 'shop_in_silk_weavers',
      'name': 'Silk Weavers Lane',
      'category': 'Clothing',
      'marketId': 'market_in_chandni',
      'imageUrl':
          'https://images.unsplash.com/photo-1520903923513-f990884e5771?w=800&q=80',
    },
    {
      'id': 'shop_in_chandni_jewelers',
      'name': 'Chandni Jewelers',
      'category': 'Gems',
      'marketId': 'market_in_chandni',
      'imageUrl':
          'https://images.unsplash.com/photo-1605100804763-247f67b3557e?w=800&q=80',
    },
    {
      'id': 'shop_in_tech_bazaar',
      'name': 'Tech Bazaar Corner',
      'category': 'Electronics',
      'marketId': 'market_in_chandni',
      'imageUrl':
          'https://images.unsplash.com/photo-1468495244123-6c6c332eeece?w=800&q=80',
    },
    {
      'id': 'shop_in_old_delhi_snacks',
      'name': 'Old Delhi Snacks',
      'category': 'Food & Spices',
      'marketId': 'market_in_chandni',
      'imageUrl':
          'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800&q=80',
    },
  ];
}
