/**
 * BazaarNest Demo Data Seeder
 * Seeds Firestore with realistic demo markets, shops, and products.
 *
 * Usage:
 *   npm install firebase-admin
 *   node demo_seed/seed.js
 *
 * Requires: GOOGLE_APPLICATION_CREDENTIALS env var pointing to a service account JSON,
 * OR run `firebase login` and use the emulator. Alternatively, use Firebase Console
 * to import the data manually (see the JSON export in this folder).
 *
 * For quick seeding via Firebase REST API (no SDK needed), run:
 *   node demo_seed/seed_rest.js  (uses firebase token from CLI)
 */

const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore, Timestamp } = require('firebase-admin/firestore');
const path = require('path');
const fs = require('fs');

// Try to find service account key
const serviceAccountPath = path.join(__dirname, 'service-account.json');
let app;

if (fs.existsSync(serviceAccountPath)) {
  const serviceAccount = require(serviceAccountPath);
  app = initializeApp({ credential: cert(serviceAccount) });
} else {
  // Try using Application Default Credentials (works when logged in via gcloud/firebase CLI)
  app = initializeApp({ projectId: 'bazar-nest' });
}

const db = getFirestore(app);

// ─── Demo Data ────────────────────────────────────────────────────────────────

const markets = [
  {
    id: 'market_karachi_saddar',
    name: 'Saddar Bazaar',
    location: 'Saddar, Karachi',
    city: 'Karachi',
    country: 'Pakistan',
    description: 'One of the oldest and most vibrant commercial areas in Karachi. Famous for electronics, clothing, and traditional goods.',
    shopCount: 48,
    rating: 4.3,
    badge: 'Popular',
    imageUrl: null,
  },
  {
    id: 'market_karachi_tariq',
    name: 'Tariq Road Market',
    location: 'Tariq Road, Karachi',
    city: 'Karachi',
    country: 'Pakistan',
    description: 'A trendy shopping district known for fashion, bridal wear, and accessories.',
    shopCount: 32,
    rating: 4.5,
    badge: 'Trending',
    imageUrl: null,
  },
  {
    id: 'market_lahore_liberty',
    name: 'Liberty Market',
    location: 'Gulberg, Lahore',
    city: 'Lahore',
    country: 'Pakistan',
    description: 'Lahore\'s premier shopping destination offering clothes, shoes, electronics, and street food.',
    shopCount: 56,
    rating: 4.6,
    badge: 'Top Rated',
    imageUrl: null,
  },
  {
    id: 'market_lahore_anarkali',
    name: 'Anarkali Bazaar',
    location: 'Old City, Lahore',
    city: 'Lahore',
    country: 'Pakistan',
    description: 'A historic market known for traditional fabrics, gems, handicrafts, and street food. A must-visit in Lahore.',
    shopCount: 75,
    rating: 4.4,
    badge: 'Heritage',
    imageUrl: null,
  },
  {
    id: 'market_islamabad_jinnah',
    name: 'Jinnah Super Market',
    location: 'F-7, Islamabad',
    city: 'Islamabad',
    country: 'Pakistan',
    description: 'A well-organized market with a mix of clothing, electronics, restaurants, and service shops.',
    shopCount: 24,
    rating: 4.2,
    badge: null,
    imageUrl: null,
  },
  {
    id: 'market_islamabad_g9',
    name: 'G-9 Markaz',
    location: 'G-9, Islamabad',
    city: 'Islamabad',
    country: 'Pakistan',
    description: 'A busy commercial hub in Islamabad with diverse shops for everyday needs and specialty goods.',
    shopCount: 38,
    rating: 4.1,
    badge: null,
    imageUrl: null,
  },
];

const shops = [
  {
    id: 'shop_techzone',
    marketId: 'market_karachi_saddar',
    name: 'TechZone Electronics',
    category: 'Electronics',
    city: 'Karachi',
    country: 'Pakistan',
    description: 'Latest smartphones, laptops, and accessories at competitive prices.',
    tags: ['Electronics', 'Mobiles', 'Laptops', 'Accessories'],
    rating: 4.4,
    reviewCount: 128,
  },
  {
    id: 'shop_zara_boutique',
    marketId: 'market_karachi_tariq',
    name: 'Zara Boutique',
    category: 'Clothing',
    city: 'Karachi',
    country: 'Pakistan',
    description: 'Elegant ready-to-wear and custom stitching for women.',
    tags: ['Clothing', 'Fashion', 'Stitching'],
    rating: 4.7,
    reviewCount: 84,
  },
  {
    id: 'shop_spice_haven',
    marketId: 'market_lahore_anarkali',
    name: 'Spice Haven',
    category: 'Food & Spices',
    city: 'Lahore',
    country: 'Pakistan',
    description: 'Authentic Pakistani spices, dry fruits, and traditional condiments sourced directly from farms.',
    tags: ['Food & Spices', 'Organic', 'Traditional'],
    rating: 4.8,
    reviewCount: 213,
  },
  {
    id: 'shop_gem_palace',
    marketId: 'market_lahore_anarkali',
    name: 'Gem Palace',
    category: 'Gems',
    city: 'Lahore',
    country: 'Pakistan',
    description: 'Precious and semi-precious gemstones including emeralds, rubies, and topaz.',
    tags: ['Gems', 'Jewelry', 'Precious Stones'],
    rating: 4.6,
    reviewCount: 67,
  },
  {
    id: 'shop_freshscents',
    marketId: 'market_islamabad_jinnah',
    name: 'FreshScents Fragrances',
    category: 'Fragrances',
    city: 'Islamabad',
    country: 'Pakistan',
    description: 'Imported and local attar, perfumes, and oud collections for men and women.',
    tags: ['Fragrances', 'Attar', 'Perfume', 'Oud'],
    rating: 4.5,
    reviewCount: 95,
  },
  {
    id: 'shop_home_decor_plus',
    marketId: 'market_lahore_liberty',
    name: 'Home Decor Plus',
    category: 'Home & Decor',
    city: 'Lahore',
    country: 'Pakistan',
    description: 'Beautiful home accessories, cushion covers, lamps, and decorative items.',
    tags: ['Home & Decor', 'Cushions', 'Lamps', 'Handicrafts'],
    rating: 4.3,
    reviewCount: 52,
  },
];

const products = [
  {
    id: 'prod_samsung_s23',
    title: 'Samsung Galaxy S23 (256GB)',
    shopName: 'TechZone Electronics',
    shopId: 'shop_techzone',
    priceLabel: 'PKR 185,000',
    category: 'Electronics',
    city: 'Karachi',
    country: 'Pakistan',
    badge: 'Hot Deal',
    description: 'Samsung Galaxy S23 with 256GB storage, 8GB RAM, and 50MP triple camera system. 1 year warranty included.',
    rating: 4.5,
    reviewCount: 43,
    imageUrl: null,
  },
  {
    id: 'prod_iphone_15',
    title: 'iPhone 15 (128GB) — Black',
    shopName: 'TechZone Electronics',
    shopId: 'shop_techzone',
    priceLabel: 'PKR 245,000',
    category: 'Electronics',
    city: 'Karachi',
    country: 'Pakistan',
    badge: 'New',
    description: 'Apple iPhone 15 with A16 Bionic chip, USB-C charging, and 48MP main camera.',
    rating: 4.7,
    reviewCount: 88,
    imageUrl: null,
  },
  {
    id: 'prod_laptop_dell',
    title: 'Dell Inspiron 15 3000 (i5, 8GB)',
    shopName: 'TechZone Electronics',
    shopId: 'shop_techzone',
    priceLabel: 'PKR 120,000',
    category: 'Electronics',
    city: 'Karachi',
    country: 'Pakistan',
    badge: null,
    description: 'Dell Inspiron 15 with Intel i5 processor, 8GB RAM, 512GB SSD, and Windows 11.',
    rating: 4.2,
    reviewCount: 31,
    imageUrl: null,
  },
  {
    id: 'prod_lawn_suit',
    title: 'Printed Lawn 3-Piece Suit',
    shopName: 'Zara Boutique',
    shopId: 'shop_zara_boutique',
    priceLabel: 'PKR 3,500',
    category: 'Clothing',
    city: 'Karachi',
    country: 'Pakistan',
    badge: 'Summer Pick',
    description: 'Premium lawn fabric with intricate floral print. Comes as unstitched 3-piece set with dupatta.',
    rating: 4.6,
    reviewCount: 57,
    imageUrl: null,
  },
  {
    id: 'prod_khaddar_suit',
    title: 'Embroidered Khaddar Suit',
    shopName: 'Zara Boutique',
    shopId: 'shop_zara_boutique',
    priceLabel: 'PKR 6,200',
    category: 'Clothing',
    city: 'Karachi',
    country: 'Pakistan',
    badge: 'Best Seller',
    description: 'Warm khaddar fabric with rich embroidery. Ideal for winters. Custom stitching available.',
    rating: 4.8,
    reviewCount: 34,
    imageUrl: null,
  },
  {
    id: 'prod_kashmiri_mix',
    title: 'Kashmiri Spice Mix (250g)',
    shopName: 'Spice Haven',
    shopId: 'shop_spice_haven',
    priceLabel: 'PKR 550',
    category: 'Food & Spices',
    city: 'Lahore',
    country: 'Pakistan',
    badge: 'Organic',
    description: 'Authentic Kashmiri blend of cardamom, cinnamon, black pepper, and rose petals. Perfect for tea and curries.',
    rating: 4.9,
    reviewCount: 142,
    imageUrl: null,
  },
  {
    id: 'prod_roasted_nuts',
    title: 'Mixed Roasted Dry Fruits (500g)',
    shopName: 'Spice Haven',
    shopId: 'shop_spice_haven',
    priceLabel: 'PKR 1,200',
    category: 'Food & Spices',
    city: 'Lahore',
    country: 'Pakistan',
    badge: 'Premium',
    description: 'Assorted cashews, almonds, walnuts, and pistachios. Lightly roasted with no artificial additives.',
    rating: 4.7,
    reviewCount: 89,
    imageUrl: null,
  },
  {
    id: 'prod_emerald_ring',
    title: 'Natural Emerald Ring (Silver)',
    shopName: 'Gem Palace',
    shopId: 'shop_gem_palace',
    priceLabel: 'PKR 18,500',
    category: 'Gems',
    city: 'Lahore',
    country: 'Pakistan',
    badge: 'Certified',
    description: 'Natural Swat Valley emerald set in 925 silver. Comes with a gemological certificate of authenticity.',
    rating: 4.6,
    reviewCount: 23,
    imageUrl: null,
  },
  {
    id: 'prod_topaz_pendant',
    title: 'Blue Topaz Pendant Necklace',
    shopName: 'Gem Palace',
    shopId: 'shop_gem_palace',
    priceLabel: 'PKR 9,800',
    category: 'Gems',
    city: 'Lahore',
    country: 'Pakistan',
    badge: null,
    description: 'Sky-blue topaz in a delicate silver setting. Perfect as a gift.',
    rating: 4.4,
    reviewCount: 17,
    imageUrl: null,
  },
  {
    id: 'prod_oud_al_arab',
    title: "Oud Al Arab (Attar, 12ml)",
    shopName: 'FreshScents Fragrances',
    shopId: 'shop_freshscents',
    priceLabel: 'PKR 4,500',
    category: 'Fragrances',
    city: 'Islamabad',
    country: 'Pakistan',
    badge: 'Top Seller',
    description: 'Rich Arabian oud attar with notes of sandalwood, musk, and rose. Alcohol-free, long-lasting.',
    rating: 4.8,
    reviewCount: 76,
    imageUrl: null,
  },
  {
    id: 'prod_rose_perfume',
    title: 'Rose Garden Eau de Parfum (50ml)',
    shopName: 'FreshScents Fragrances',
    shopId: 'shop_freshscents',
    priceLabel: 'PKR 3,200',
    category: 'Fragrances',
    city: 'Islamabad',
    country: 'Pakistan',
    badge: null,
    description: 'A floral fragrance with Bulgarian rose at the heart, layered with jasmine and amber base.',
    rating: 4.5,
    reviewCount: 41,
    imageUrl: null,
  },
  {
    id: 'prod_cushion_cover',
    title: 'Hand-Embroidered Cushion Cover (Set of 2)',
    shopName: 'Home Decor Plus',
    shopId: 'shop_home_decor_plus',
    priceLabel: 'PKR 1,800',
    category: 'Home & Decor',
    city: 'Lahore',
    country: 'Pakistan',
    badge: 'Handmade',
    description: 'Set of 2 cotton cushion covers with traditional phulkari embroidery. Size: 16x16 inches.',
    rating: 4.7,
    reviewCount: 29,
    imageUrl: null,
  },
];

// ─── Seed Function ────────────────────────────────────────────────────────────

async function seed() {
  console.log('🌱 Starting BazaarNest demo data seed...\n');

  // Markets
  console.log('📦 Seeding markets...');
  for (const market of markets) {
    const { id, ...data } = market;
    await db.collection('markets').doc(id).set({
      ...data,
      createdAt: Timestamp.now(),
    });
    console.log(`  ✅ ${market.name}`);
  }

  // Shops
  console.log('\n🏪 Seeding shops...');
  for (const shop of shops) {
    const { id, ...data } = shop;
    await db.collection('shops').doc(id).set({
      ...data,
      createdAt: Timestamp.now(),
    });
    console.log(`  ✅ ${shop.name}`);
  }

  // Products
  console.log('\n🛍️  Seeding products...');
  for (const product of products) {
    const { id, ...data } = product;
    await db.collection('products').doc(id).set({
      ...data,
      createdAt: Timestamp.now(),
    });
    console.log(`  ✅ ${product.title}`);
  }

  console.log('\n🎉 Seed complete! Collections populated:');
  console.log(`  markets:  ${markets.length} documents`);
  console.log(`  shops:    ${shops.length} documents`);
  console.log(`  products: ${products.length} documents`);
  process.exit(0);
}

seed().catch((err) => {
  console.error('❌ Seed failed:', err);
  process.exit(1);
});
