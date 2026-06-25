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

abstract final class FirestoreSeed {
  static const _metaDocPath = '_meta/catalog_seed';

  static Future<FirestoreSeedResult> seedbazaarnestCatalog({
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
          message: 'Catalog already has data.',
        );
      }
    }

    // Firestore batch limit is 500 ops. Split into multiple batches.
    var batch = firestore.batch();
    var ops = 0;
    var marketCount = 0;
    var productCount = 0;
    var shopCount = 0;

    Future<void> maybeCommit() async {
      if (ops >= 480) {
        await batch.commit();
        batch = firestore.batch();
        ops = 0;
      }
    }

    for (final market in _markets) {
      final ref = firestore.collection('markets').doc(market['id'] as String);
      batch.set(ref, {
        'name': market['name'],
        'title': market['title'],
        'shopName': market['shopName'],
        'location': market['location'],
        'shopCount': market['shopCount'],
        'country': market['country'],
        if (market['city'] != null) 'city': market['city'],
        'badge': market['badge'],
        'imageUrl': market['imageUrl'],
        'description': market['description'],
        'rating': market['rating'],
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      marketCount++;
      ops++;
      await maybeCommit();
    }

    for (final product in _products) {
      final ref = firestore.collection('products').doc(product['id'] as String);
      batch.set(ref, {
        'title': product['title'],
        'shopName': product['shopName'],
        'shopId': product['shopId'],
        'priceLabel': product['priceLabel'],
        'country': product['country'],
        if (product['city'] != null) 'city': product['city'],
        'imageUrl': product['imageUrl'],
        if (product['badge'] != null) 'badge': product['badge'],
        'rating': product['rating'],
        'reviewCount': product['reviewCount'],
        'description': product['description'],
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      productCount++;
      ops++;
      await maybeCommit();
    }

    for (final shop in _shops) {
      final ref = firestore.collection('shops').doc(shop['id'] as String);
      batch.set(ref, {
        'name': shop['name'],
        'category': shop['category'],
        'marketId': shop['marketId'],
        'imageUrl': shop['imageUrl'],
        'tags': shop['tags'] ?? [],
        'rating': shop['rating'],
        'reviewCount': shop['reviewCount'],
        'description': shop['description'],
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      shopCount++;
      ops++;
      await maybeCommit();
    }

    batch.set(
      firestore.doc(_metaDocPath),
      {
        'version': 3,
        'seededAt': FieldValue.serverTimestamp(),
        'marketCount': marketCount,
        'productCount': productCount,
        'shopCount': shopCount,
      },
      SetOptions(merge: true),
    );

    await batch.commit();

    debugPrint(
      'FirestoreSeed: wrote $marketCount markets, $productCount products, $shopCount shops.',
    );

    return FirestoreSeedResult(
      marketsWritten: marketCount,
      productsWritten: productCount,
      shopsWritten: shopCount,
      skipped: false,
      message: 'Seeded $marketCount markets, $productCount products, $shopCount shops.',
    );
  }

  // ── Markets ─────────────────────────────────────────────────────────────────

  static final List<Map<String, dynamic>> _markets = [
    {
      'id': 'market_pk_saddar',
      'name': 'Saddar Market',
      'title': 'Saddar Market',
      'shopName': 'Karachi Bazaar Collective',
      'location': 'Karachi, Pakistan',
      'shopCount': 89,
      'country': 'Pakistan',
      'city': 'Karachi',
      'badge': 'Popular',
      'rating': 4.6,
      'description': 'One of Karachi\'s most historic bazaars, known for electronics, clothing, and street food.',
      'imageUrl': 'https://images.unsplash.com/photo-1604719312566-8912e9227c6a?w=800&q=80',
    },
    {
      'id': 'market_pk_anarkali',
      'name': 'Anarkali Bazaar',
      'title': 'Anarkali Bazaar',
      'shopName': 'Lahore Heritage Bazar',
      'location': 'Lahore, Pakistan',
      'shopCount': 74,
      'country': 'Pakistan',
      'city': 'Lahore',
      'badge': 'Heritage',
      'rating': 4.7,
      'description': 'A centuries-old bazaar in the heart of Lahore, famous for traditional crafts and textiles.',
      'imageUrl': 'https://images.unsplash.com/photo-1596464716127-f2a82984de30?w=800&q=80',
    },
    {
      'id': 'market_pk_centaurus',
      'name': 'Centaurus Mall',
      'title': 'Centaurus Mall',
      'shopName': 'Islamabad Premium Plaza',
      'location': 'Islamabad, Pakistan',
      'shopCount': 45,
      'country': 'Pakistan',
      'city': 'Islamabad',
      'badge': 'Trending',
      'rating': 4.8,
      'description': 'Islamabad\'s landmark premium shopping destination with international brands and local boutiques.',
      'imageUrl': 'https://images.unsplash.com/photo-1519501025264-65ba15a82390?w=800&q=80',
    },
    {
      'id': 'market_pk_hussain',
      'name': 'Husain Agahi Bazaar',
      'title': 'Husain Agahi Bazaar',
      'shopName': 'Multan Souk Collective',
      'location': 'Multan, Pakistan',
      'shopCount': 38,
      'country': 'Pakistan',
      'city': 'Multan',
      'badge': 'Local Pick',
      'rating': 4.4,
      'description': 'The vibrant heart of Multan commerce, celebrated for blue pottery and traditional sweets.',
      'imageUrl': 'https://images.unsplash.com/photo-1605647540924-852290f6b0d5?w=800&q=80',
    },
    {
      'id': 'market_ae_gold_souk',
      'name': 'Gold Souk · Deira',
      'title': 'Gold Souk · Deira',
      'shopName': 'Dubai Souk Traders',
      'location': 'Dubai, United Arab Emirates',
      'shopCount': 124,
      'country': 'United Arab Emirates',
      'city': 'Dubai',
      'badge': 'Trending',
      'rating': 4.9,
      'description': 'Dubai\'s iconic gold souk featuring over 300 retailers with the finest gold, diamonds, and precious gems.',
      'imageUrl': 'https://images.unsplash.com/photo-1512453979798-5ea266f8880c?w=800&q=80',
    },
    {
      'id': 'market_qa_souq_waqif',
      'name': 'Souq Waqif',
      'title': 'Souq Waqif',
      'shopName': 'Doha Heritage Shops',
      'location': 'Doha, Qatar',
      'shopCount': 56,
      'country': 'Qatar',
      'city': 'Doha',
      'badge': 'Popular',
      'rating': 4.8,
      'description': 'Doha\'s authentic heritage market offering traditional Qatari garments, spices, and crafts.',
      'imageUrl': 'https://images.unsplash.com/photo-1519451241324-20b4ea2c4220?w=800&q=80',
    },
    {
      'id': 'market_in_chandni',
      'name': 'Chandni Chowk',
      'title': 'Chandni Chowk',
      'shopName': 'Old Delhi Textile Lane',
      'location': 'New Delhi, India',
      'shopCount': 210,
      'country': 'India',
      'city': 'New Delhi',
      'badge': 'Trending',
      'rating': 4.5,
      'description': 'One of South Asia\'s oldest and busiest markets — a paradise for textiles, spices, and street food.',
      'imageUrl': 'https://images.unsplash.com/photo-1587970551846-0311a2e0f3e0?w=800&q=80',
    },
    {
      'id': 'market_pk_liberty',
      'name': 'Liberty Market',
      'title': 'Liberty Market',
      'shopName': 'Lahore Fashion Hub',
      'location': 'Lahore, Pakistan',
      'shopCount': 61,
      'country': 'Pakistan',
      'city': 'Lahore',
      'badge': 'New',
      'rating': 4.5,
      'description': 'Lahore\'s trendy Liberty Market is a go-to destination for fashion, accessories, and casual dining.',
      'imageUrl': 'https://images.unsplash.com/photo-1483985988355-763728e1935b?w=800&q=80',
    },
    {
      'id': 'market_ae_spice_souk',
      'name': 'Spice Souk',
      'title': 'Spice Souk',
      'shopName': 'Old Dubai Spice Market',
      'location': 'Dubai, United Arab Emirates',
      'shopCount': 40,
      'country': 'United Arab Emirates',
      'city': 'Dubai',
      'badge': 'Trending',
      'rating': 4.7,
      'description': 'A sensory journey through exotic herbs, spices, and fragrances along the Dubai Creek.',
      'imageUrl': 'https://images.unsplash.com/photo-1506368249639-73a05d6f6488?w=800&q=80',
    },
    {
      'id': 'market_pk_dolmen',
      'name': 'Dolmen Mall Clifton',
      'title': 'Dolmen Mall Clifton',
      'shopName': 'Karachi Premier Mall',
      'location': 'Karachi, Pakistan',
      'shopCount': 68,
      'country': 'Pakistan',
      'city': 'Karachi',
      'badge': 'Premium',
      'rating': 4.7,
      'description': 'A flagship mall in Karachi\'s Clifton neighbourhood with premium brands and a stunning sea view.',
      'imageUrl': 'https://images.unsplash.com/photo-1555529669-e69e7aa0ba9a?w=800&q=80',
    },
  ];

  // ── Shops ────────────────────────────────────────────────────────────────────

  static final List<Map<String, dynamic>> _shops = [
    {
      'id': 'shop_pk_jj_saddar', 'name': 'Junaid Jamshed Outlet',
      'category': 'Clothing', 'marketId': 'market_pk_saddar',
      'rating': 4.7, 'reviewCount': 318,
      'description': 'Premium Pakistani clothing brand offering traditional and contemporary attire.',
      'imageUrl': 'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=800&q=80',
      'tags': ['fashion', 'clothing', 'kurta', 'traditional'],
    },
    {
      'id': 'shop_pk_galaxy_saddar', 'name': 'Galaxy Mobile Hub',
      'category': 'Electronics', 'marketId': 'market_pk_saddar',
      'rating': 4.5, 'reviewCount': 204,
      'description': 'Wide selection of unlocked smartphones, tablets, and mobile accessories.',
      'imageUrl': 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=800&q=80',
      'tags': ['electronics', 'mobile', 'android', 'iphone', 'samsung'],
    },
    {
      'id': 'shop_pk_gems_saddar', 'name': 'Al-Haram Gems',
      'category': 'Gems', 'marketId': 'market_pk_saddar',
      'rating': 4.8, 'reviewCount': 95,
      'description': 'Trusted gemstone and jewelry dealer with certified precious stones.',
      'imageUrl': 'https://images.unsplash.com/photo-1515562141203-7a88fb7ce338?w=800&q=80',
      'tags': ['gems', 'jewelry', 'beauty', 'fashion'],
    },
    {
      'id': 'shop_pk_anarkali_khussa', 'name': 'Traditional Khussa Palace',
      'category': 'Clothing', 'marketId': 'market_pk_anarkali',
      'rating': 4.6, 'reviewCount': 182,
      'description': 'Handcrafted velvet and leather khussa footwear, a Lahore tradition since 1960.',
      'imageUrl': 'https://images.unsplash.com/photo-1595950653106-6c9ebd614d3a?w=800&q=80',
      'tags': ['shoes', 'traditional', 'clothing', 'khussa'],
    },
    {
      'id': 'shop_pk_centaurus_designer', 'name': 'Zara Couture',
      'category': 'Clothing', 'marketId': 'market_pk_centaurus',
      'rating': 4.9, 'reviewCount': 440,
      'description': 'Contemporary high-fashion boutique specialising in luxury lawn and bridal collections.',
      'imageUrl': 'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=800&q=80',
      'tags': ['fashion', 'designer', 'luxury', 'clothing'],
    },
    {
      'id': 'shop_pk_multan_halwa', 'name': 'Rewari Sohan Halwa',
      'category': 'Food & Spices', 'marketId': 'market_pk_hussain',
      'rating': 4.8, 'reviewCount': 267,
      'description': 'Authentic Multani sohan halwa made with a 100-year-old family recipe.',
      'imageUrl': 'https://images.unsplash.com/photo-1509440159596-0249088773ff?w=800&q=80',
      'tags': ['food', 'sweets', 'spices', 'halwa'],
    },
    {
      'id': 'shop_ae_damas_gold', 'name': 'Damas Gold Boutique',
      'category': 'Gems', 'marketId': 'market_ae_gold_souk',
      'rating': 4.9, 'reviewCount': 512,
      'description': 'One of the Middle East\'s leading jewellers, offering classic and contemporary gold designs.',
      'imageUrl': 'https://images.unsplash.com/photo-1617038260897-41e9d3996f3c?w=800&q=80',
      'tags': ['gems', 'jewelry', 'gold', 'beauty'],
    },
    {
      'id': 'shop_ae_oud_house', 'name': 'Arabian Oud House',
      'category': 'Fragrances', 'marketId': 'market_ae_gold_souk',
      'rating': 4.8, 'reviewCount': 389,
      'description': 'Premium oud and Arabic perfume house with exclusive custom fragrance blending.',
      'imageUrl': 'https://images.unsplash.com/photo-1541643600914-78b084683601?w=800&q=80',
      'tags': ['fragrance', 'perfume', 'oud', 'beauty'],
    },
    {
      'id': 'shop_ae_marina_style', 'name': 'Marina Style',
      'category': 'Clothing', 'marketId': 'market_ae_gold_souk',
      'rating': 4.5, 'reviewCount': 176,
      'description': 'Modern linen and resort wear inspired by the Dubai waterfront lifestyle.',
      'imageUrl': 'https://images.unsplash.com/photo-1434389677669-e08b4cac3105?w=800&q=80',
      'tags': ['fashion', 'clothing', 'modern', 'style'],
    },
    {
      'id': 'shop_qa_handicrafts', 'name': 'Waqif Handicrafts',
      'category': 'Home & Decor', 'marketId': 'market_qa_souq_waqif',
      'rating': 4.7, 'reviewCount': 203,
      'description': 'Traditional Qatari woodwork, ceramics, and handwoven items made by local artisans.',
      'imageUrl': 'https://images.unsplash.com/photo-1610701596007-11502861dcfa?w=800&q=80',
      'tags': ['decor', 'furniture', 'handicrafts', 'home'],
    },
    {
      'id': 'shop_qa_spice_route', 'name': 'Spice Route Stall',
      'category': 'Food & Spices', 'marketId': 'market_qa_souq_waqif',
      'rating': 4.6, 'reviewCount': 144,
      'description': 'Premium Middle Eastern spices, dried fruits, and saffron sourced directly from farms.',
      'imageUrl': 'https://images.unsplash.com/photo-1506368249639-73a05d6f6488?w=800&q=80',
      'tags': ['grocery', 'spices', 'food', 'market'],
    },
    {
      'id': 'shop_in_silk_weavers', 'name': 'Silk Weavers Lane',
      'category': 'Clothing', 'marketId': 'market_in_chandni',
      'rating': 4.7, 'reviewCount': 291,
      'description': 'Handloom silk scarves, sarees, and fabric sourced from Varanasi weavers.',
      'imageUrl': 'https://images.unsplash.com/photo-1520903923513-f990884e5771?w=800&q=80',
      'tags': ['fashion', 'clothing', 'silk', 'handwoven'],
    },
    {
      'id': 'shop_in_chandni_jewelers', 'name': 'Chandni Jewelers',
      'category': 'Gems', 'marketId': 'market_in_chandni',
      'rating': 4.8, 'reviewCount': 355,
      'description': 'Old Delhi\'s trusted gold and diamond jewellers with BIS hallmarked collections.',
      'imageUrl': 'https://images.unsplash.com/photo-1605100804763-247f67b3557e?w=800&q=80',
      'tags': ['gems', 'jewelry', 'gold', 'diamonds'],
    },
    {
      'id': 'shop_pk_liberty_shoes', 'name': 'Footprint Liberty',
      'category': 'Clothing', 'marketId': 'market_pk_liberty',
      'rating': 4.4, 'reviewCount': 128,
      'description': 'Affordable yet stylish footwear for men and women, from casual to formal.',
      'imageUrl': 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=800&q=80',
      'tags': ['shoes', 'footwear', 'fashion', 'clothing'],
    },
    {
      'id': 'shop_ae_spice_souk_main', 'name': 'Oriental Spice House',
      'category': 'Food & Spices', 'marketId': 'market_ae_spice_souk',
      'rating': 4.8, 'reviewCount': 219,
      'description': 'Over 200 varieties of spices, dried herbs, and premium teas from around the world.',
      'imageUrl': 'https://images.unsplash.com/photo-1506368249639-73a05d6f6488?w=800&q=80',
      'tags': ['spices', 'herbs', 'tea', 'food'],
    },
    {
      'id': 'shop_pk_dolmen_electronics', 'name': 'iStation Clifton',
      'category': 'Electronics', 'marketId': 'market_pk_dolmen',
      'rating': 4.6, 'reviewCount': 181,
      'description': 'Authorised Apple products and accessories retailer with expert support staff.',
      'imageUrl': 'https://images.unsplash.com/photo-1468495244123-6c6c332eeece?w=800&q=80',
      'tags': ['electronics', 'apple', 'iphone', 'laptop'],
    },
  ];

  // ── Products ─────────────────────────────────────────────────────────────────

  static final List<Map<String, dynamic>> _products = [
    {
      'id': 'prod_pk_kurta', 'title': 'Embroidered cotton kurta',
      'shopName': 'Junaid Jamshed Outlet', 'shopId': 'shop_pk_jj_saddar',
      'priceLabel': 'PKR 4,200', 'country': 'Pakistan', 'city': 'Karachi',
      'badge': 'New', 'rating': 4.8, 'reviewCount': 112,
      'description': 'A premium embroidered cotton kurta perfect for both formal and casual occasions.',
      'imageUrl': 'https://images.unsplash.com/photo-1594938298603-c8148c4dae35?w=800&q=80',
    },
    {
      'id': 'prod_pk_phone', 'title': 'Galaxy A55 — unlocked',
      'shopName': 'Galaxy Mobile Hub', 'shopId': 'shop_pk_galaxy_saddar',
      'priceLabel': 'PKR 89,999', 'country': 'Pakistan', 'city': 'Karachi',
      'badge': 'Popular', 'rating': 4.6, 'reviewCount': 89,
      'description': 'Samsung Galaxy A55 with 8GB RAM, 256GB storage, and a stunning 120Hz AMOLED display.',
      'imageUrl': 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=800&q=80',
    },
    {
      'id': 'prod_pk_tote', 'title': 'Handwoven jute tote bag',
      'shopName': 'Al-Haram Gems', 'shopId': 'shop_pk_gems_saddar',
      'priceLabel': 'PKR 2,450', 'country': 'Pakistan', 'city': 'Karachi',
      'badge': null, 'rating': 4.4, 'reviewCount': 54,
      'description': 'Eco-friendly jute tote with handwoven patterns — spacious, durable, and stylish.',
      'imageUrl': 'https://images.unsplash.com/photo-1590874103328-eac3a0a473c2?w=800&q=80',
    },
    {
      'id': 'prod_pk_khussa', 'title': 'Handmade velvet khussa',
      'shopName': 'Traditional Khussa Palace', 'shopId': 'shop_pk_anarkali_khussa',
      'priceLabel': 'PKR 1,850', 'country': 'Pakistan', 'city': 'Lahore',
      'badge': 'Trending', 'rating': 4.7, 'reviewCount': 147,
      'description': 'Beautifully embroidered velvet khussa with golden thread work, handmade by Lahori artisans.',
      'imageUrl': 'https://images.unsplash.com/photo-1595950653106-6c9ebd614d3a?w=800&q=80',
    },
    {
      'id': 'prod_pk_designer_suit', 'title': 'Embellished silk lawn suit',
      'shopName': 'Zara Couture', 'shopId': 'shop_pk_centaurus_designer',
      'priceLabel': 'PKR 14,500', 'country': 'Pakistan', 'city': 'Islamabad',
      'badge': 'New', 'rating': 4.9, 'reviewCount': 203,
      'description': 'A three-piece embellished silk lawn suit featuring intricate threadwork and premium fabric.',
      'imageUrl': 'https://images.unsplash.com/photo-1583391733956-3750e0ff4e8b?w=800&q=80',
    },
    {
      'id': 'prod_pk_halwa', 'title': 'Premium Almond Sohan Halwa',
      'shopName': 'Rewari Sohan Halwa', 'shopId': 'shop_pk_multan_halwa',
      'priceLabel': 'PKR 1,200', 'country': 'Pakistan', 'city': 'Multan',
      'badge': 'Famous', 'rating': 4.9, 'reviewCount': 329,
      'description': 'Multan\'s finest sohan halwa packed with premium almonds, pistachios, and natural saffron.',
      'imageUrl': 'https://images.unsplash.com/photo-1589182373726-e4f658ab50f0?w=800&q=80',
    },
    {
      'id': 'prod_ae_overshirt', 'title': 'Linen blend overshirt',
      'shopName': 'Marina Style', 'shopId': 'shop_ae_marina_style',
      'priceLabel': 'AED 189', 'country': 'United Arab Emirates', 'city': 'Dubai',
      'badge': 'New', 'rating': 4.5, 'reviewCount': 61,
      'description': 'A lightweight linen-blend overshirt perfect for Dubai\'s warm evenings and coastal lifestyle.',
      'imageUrl': 'https://images.unsplash.com/photo-1434389677669-e08b4cac3105?w=800&q=80',
    },
    {
      'id': 'prod_ae_oud', 'title': 'Oud fragrance gift set',
      'shopName': 'Arabian Oud House', 'shopId': 'shop_ae_oud_house',
      'priceLabel': 'AED 450', 'country': 'United Arab Emirates', 'city': 'Dubai',
      'badge': 'Popular', 'rating': 4.9, 'reviewCount': 287,
      'description': 'A luxurious oud gift set including two signature fragrances and a travel-size rollerball.',
      'imageUrl': 'https://images.unsplash.com/photo-1541643600914-78b084683601?w=800&q=80',
    },
    {
      'id': 'prod_qa_ceramic', 'title': 'Ceramic serving set (12 pc)',
      'shopName': 'Waqif Handicrafts', 'shopId': 'shop_qa_handicrafts',
      'priceLabel': 'QAR 320', 'country': 'Qatar', 'city': 'Doha',
      'badge': null, 'rating': 4.7, 'reviewCount': 78,
      'description': 'Hand-painted 12-piece ceramic serving set with traditional Qatari geometric patterns.',
      'imageUrl': 'https://images.unsplash.com/photo-1610701596007-11502861dcfa?w=800&q=80',
    },
    {
      'id': 'prod_in_silk_scarf', 'title': 'Handloom silk scarf',
      'shopName': 'Silk Weavers Lane', 'shopId': 'shop_in_silk_weavers',
      'priceLabel': 'INR 1,850', 'country': 'India', 'city': 'New Delhi',
      'badge': 'Trending', 'rating': 4.8, 'reviewCount': 196,
      'description': 'Exquisite handloom silk scarf with natural dyes, woven by master craftsmen in Varanasi.',
      'imageUrl': 'https://images.unsplash.com/photo-1520903923513-f990884e5771?w=800&q=80',
    },
    {
      'id': 'prod_in_gold_bangle', 'title': '22K gold bangle set',
      'shopName': 'Chandni Jewelers', 'shopId': 'shop_in_chandni_jewelers',
      'priceLabel': 'INR 42,000', 'country': 'India', 'city': 'New Delhi',
      'badge': 'Popular', 'rating': 4.9, 'reviewCount': 223,
      'description': 'Hallmarked 22K gold bangles featuring traditional meenakari enamel work.',
      'imageUrl': 'https://images.unsplash.com/photo-1605100804763-247f67b3557e?w=800&q=80',
    },
    {
      'id': 'prod_pk_liberty_sneakers', 'title': 'Canvas slip-on sneakers',
      'shopName': 'Footprint Liberty', 'shopId': 'shop_pk_liberty_shoes',
      'priceLabel': 'PKR 3,800', 'country': 'Pakistan', 'city': 'Lahore',
      'badge': 'New', 'rating': 4.3, 'reviewCount': 44,
      'description': 'Comfortable and lightweight canvas slip-on sneakers available in 8 vibrant colour options.',
      'imageUrl': 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=800&q=80',
    },
    {
      'id': 'prod_ae_saffron', 'title': 'Grade-A Iranian saffron (5g)',
      'shopName': 'Oriental Spice House', 'shopId': 'shop_ae_spice_souk_main',
      'priceLabel': 'AED 85', 'country': 'United Arab Emirates', 'city': 'Dubai',
      'badge': 'Trending', 'rating': 4.9, 'reviewCount': 159,
      'description': 'Finest Grade-A Kashmiri and Iranian saffron, lab-tested for purity and aroma intensity.',
      'imageUrl': 'https://images.unsplash.com/photo-1506368249639-73a05d6f6488?w=800&q=80',
    },
    {
      'id': 'prod_pk_iphone', 'title': 'iPhone 15 — 128GB',
      'shopName': 'iStation Clifton', 'shopId': 'shop_pk_dolmen_electronics',
      'priceLabel': 'PKR 249,000', 'country': 'Pakistan', 'city': 'Karachi',
      'badge': 'Hot', 'rating': 4.8, 'reviewCount': 302,
      'description': 'Apple iPhone 15 with a 48MP camera, USB-C charging, and Dynamic Island display.',
      'imageUrl': 'https://images.unsplash.com/photo-1510557880182-3d4d3cba35a5?w=800&q=80',
    },
    {
      'id': 'prod_ae_gold_chain', 'title': '18K rose gold chain',
      'shopName': 'Damas Gold Boutique', 'shopId': 'shop_ae_damas_gold',
      'priceLabel': 'AED 1,200', 'country': 'United Arab Emirates', 'city': 'Dubai',
      'badge': 'Popular', 'rating': 4.9, 'reviewCount': 411,
      'description': 'Elegant 18K rose gold chain necklace, 50cm, with lobster clasp. Perfect for gifting.',
      'imageUrl': 'https://images.unsplash.com/photo-1617038260897-41e9d3996f3c?w=800&q=80',
    },
    {
      'id': 'prod_qa_spice_set', 'title': 'Arabic spice blend gift box',
      'shopName': 'Spice Route Stall', 'shopId': 'shop_qa_spice_route',
      'priceLabel': 'QAR 145', 'country': 'Qatar', 'city': 'Doha',
      'badge': 'Gift', 'rating': 4.7, 'reviewCount': 93,
      'description': 'A curated gift box of 8 premium Arabic spice blends including za\'atar, baharat, and ras el hanout.',
      'imageUrl': 'https://images.unsplash.com/photo-1489824904134-891ab64532f1?w=800&q=80',
    },
  ];
}
