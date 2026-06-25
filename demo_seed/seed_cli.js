/**
 * BazaarNest Demo Data Seeder — CLI Token Method
 * Uses firebase-admin with Application Default Credentials.
 * Run: node demo_seed/seed_cli.js
 *
 * This uses the Firebase CLI credentials automatically when you are
 * logged in via `firebase login`.
 */

process.env.FIREBASE_CONFIG = JSON.stringify({
  projectId: 'bazar-nest',
  storageBucket: 'bazar-nest.firebasestorage.app',
});

const admin = require('firebase-admin');

// Use Application Default Credentials
admin.initializeApp({
  credential: admin.credential.applicationDefault(),
  projectId: 'bazar-nest',
});

const db = admin.firestore();
const { FieldValue } = admin.firestore;

const markets = [
  { id: 'market_karachi_saddar', name: 'Saddar Bazaar', location: 'Saddar, Karachi', city: 'Karachi', country: 'Pakistan', description: 'One of the oldest and most vibrant commercial areas in Karachi. Famous for electronics, clothing, and traditional goods.', shopCount: 48, rating: 4.3, badge: 'Popular' },
  { id: 'market_karachi_tariq', name: 'Tariq Road Market', location: 'Tariq Road, Karachi', city: 'Karachi', country: 'Pakistan', description: 'A trendy shopping district known for fashion, bridal wear, and accessories.', shopCount: 32, rating: 4.5, badge: 'Trending' },
  { id: 'market_lahore_liberty', name: 'Liberty Market', location: 'Gulberg, Lahore', city: 'Lahore', country: 'Pakistan', description: "Lahore's premier shopping destination offering clothes, shoes, electronics, and street food.", shopCount: 56, rating: 4.6, badge: 'Top Rated' },
  { id: 'market_lahore_anarkali', name: 'Anarkali Bazaar', location: 'Old City, Lahore', city: 'Lahore', country: 'Pakistan', description: 'A historic market known for traditional fabrics, gems, handicrafts, and street food. A must-visit in Lahore.', shopCount: 75, rating: 4.4, badge: 'Heritage' },
  { id: 'market_islamabad_jinnah', name: 'Jinnah Super Market', location: 'F-7, Islamabad', city: 'Islamabad', country: 'Pakistan', description: 'A well-organized market with a mix of clothing, electronics, restaurants, and service shops.', shopCount: 24, rating: 4.2, badge: null },
  { id: 'market_islamabad_g9', name: 'G-9 Markaz', location: 'G-9, Islamabad', city: 'Islamabad', country: 'Pakistan', description: 'A busy commercial hub in Islamabad with diverse shops for everyday needs and specialty goods.', shopCount: 38, rating: 4.1, badge: null },
];

const shops = [
  { id: 'shop_techzone', marketId: 'market_karachi_saddar', name: 'TechZone Electronics', category: 'Electronics', city: 'Karachi', country: 'Pakistan', description: 'Latest smartphones, laptops, and accessories at competitive prices.', tags: ['Electronics', 'Mobiles', 'Laptops', 'Accessories'], rating: 4.4, reviewCount: 128 },
  { id: 'shop_zara_boutique', marketId: 'market_karachi_tariq', name: 'Zara Boutique', category: 'Clothing', city: 'Karachi', country: 'Pakistan', description: 'Elegant ready-to-wear and custom stitching for women.', tags: ['Clothing', 'Fashion', 'Stitching'], rating: 4.7, reviewCount: 84 },
  { id: 'shop_spice_haven', marketId: 'market_lahore_anarkali', name: 'Spice Haven', category: 'Food & Spices', city: 'Lahore', country: 'Pakistan', description: 'Authentic Pakistani spices, dry fruits, and traditional condiments sourced directly from farms.', tags: ['Food & Spices', 'Organic', 'Traditional'], rating: 4.8, reviewCount: 213 },
  { id: 'shop_gem_palace', marketId: 'market_lahore_anarkali', name: 'Gem Palace', category: 'Gems', city: 'Lahore', country: 'Pakistan', description: 'Precious and semi-precious gemstones including emeralds, rubies, and topaz.', tags: ['Gems', 'Jewelry', 'Precious Stones'], rating: 4.6, reviewCount: 67 },
  { id: 'shop_freshscents', marketId: 'market_islamabad_jinnah', name: 'FreshScents Fragrances', category: 'Fragrances', city: 'Islamabad', country: 'Pakistan', description: 'Imported and local attar, perfumes, and oud collections for men and women.', tags: ['Fragrances', 'Attar', 'Perfume', 'Oud'], rating: 4.5, reviewCount: 95 },
  { id: 'shop_home_decor_plus', marketId: 'market_lahore_liberty', name: 'Home Decor Plus', category: 'Home & Decor', city: 'Lahore', country: 'Pakistan', description: 'Beautiful home accessories, cushion covers, lamps, and decorative items.', tags: ['Home & Decor', 'Cushions', 'Lamps', 'Handicrafts'], rating: 4.3, reviewCount: 52 },
];

const products = [
  { id: 'prod_samsung_s23', title: 'Samsung Galaxy S23 (256GB)', shopName: 'TechZone Electronics', shopId: 'shop_techzone', priceLabel: 'PKR 185,000', category: 'Electronics', city: 'Karachi', country: 'Pakistan', badge: 'Hot Deal', description: 'Samsung Galaxy S23 with 256GB storage, 8GB RAM, and 50MP triple camera system. 1 year warranty included.', rating: 4.5, reviewCount: 43 },
  { id: 'prod_iphone_15', title: 'iPhone 15 (128GB) — Black', shopName: 'TechZone Electronics', shopId: 'shop_techzone', priceLabel: 'PKR 245,000', category: 'Electronics', city: 'Karachi', country: 'Pakistan', badge: 'New', description: 'Apple iPhone 15 with A16 Bionic chip, USB-C charging, and 48MP main camera.', rating: 4.7, reviewCount: 88 },
  { id: 'prod_laptop_dell', title: 'Dell Inspiron 15 3000 (i5, 8GB)', shopName: 'TechZone Electronics', shopId: 'shop_techzone', priceLabel: 'PKR 120,000', category: 'Electronics', city: 'Karachi', country: 'Pakistan', badge: null, description: 'Dell Inspiron 15 with Intel i5 processor, 8GB RAM, 512GB SSD, and Windows 11.', rating: 4.2, reviewCount: 31 },
  { id: 'prod_lawn_suit', title: 'Printed Lawn 3-Piece Suit', shopName: 'Zara Boutique', shopId: 'shop_zara_boutique', priceLabel: 'PKR 3,500', category: 'Clothing', city: 'Karachi', country: 'Pakistan', badge: 'Summer Pick', description: 'Premium lawn fabric with intricate floral print. Comes as unstitched 3-piece set with dupatta.', rating: 4.6, reviewCount: 57 },
  { id: 'prod_khaddar_suit', title: 'Embroidered Khaddar Suit', shopName: 'Zara Boutique', shopId: 'shop_zara_boutique', priceLabel: 'PKR 6,200', category: 'Clothing', city: 'Karachi', country: 'Pakistan', badge: 'Best Seller', description: 'Warm khaddar fabric with rich embroidery. Ideal for winters. Custom stitching available.', rating: 4.8, reviewCount: 34 },
  { id: 'prod_kashmiri_mix', title: 'Kashmiri Spice Mix (250g)', shopName: 'Spice Haven', shopId: 'shop_spice_haven', priceLabel: 'PKR 550', category: 'Food & Spices', city: 'Lahore', country: 'Pakistan', badge: 'Organic', description: 'Authentic Kashmiri blend of cardamom, cinnamon, black pepper, and rose petals. Perfect for tea and curries.', rating: 4.9, reviewCount: 142 },
  { id: 'prod_roasted_nuts', title: 'Mixed Roasted Dry Fruits (500g)', shopName: 'Spice Haven', shopId: 'shop_spice_haven', priceLabel: 'PKR 1,200', category: 'Food & Spices', city: 'Lahore', country: 'Pakistan', badge: 'Premium', description: 'Assorted cashews, almonds, walnuts, and pistachios. Lightly roasted with no artificial additives.', rating: 4.7, reviewCount: 89 },
  { id: 'prod_emerald_ring', title: 'Natural Emerald Ring (Silver)', shopName: 'Gem Palace', shopId: 'shop_gem_palace', priceLabel: 'PKR 18,500', category: 'Gems', city: 'Lahore', country: 'Pakistan', badge: 'Certified', description: 'Natural Swat Valley emerald set in 925 silver. Comes with a gemological certificate of authenticity.', rating: 4.6, reviewCount: 23 },
  { id: 'prod_topaz_pendant', title: 'Blue Topaz Pendant Necklace', shopName: 'Gem Palace', shopId: 'shop_gem_palace', priceLabel: 'PKR 9,800', category: 'Gems', city: 'Lahore', country: 'Pakistan', badge: null, description: 'Sky-blue topaz in a delicate silver setting. Perfect as a gift.', rating: 4.4, reviewCount: 17 },
  { id: 'prod_oud_al_arab', title: 'Oud Al Arab (Attar, 12ml)', shopName: 'FreshScents Fragrances', shopId: 'shop_freshscents', priceLabel: 'PKR 4,500', category: 'Fragrances', city: 'Islamabad', country: 'Pakistan', badge: 'Top Seller', description: 'Rich Arabian oud attar with notes of sandalwood, musk, and rose. Alcohol-free, long-lasting.', rating: 4.8, reviewCount: 76 },
  { id: 'prod_rose_perfume', title: 'Rose Garden Eau de Parfum (50ml)', shopName: 'FreshScents Fragrances', shopId: 'shop_freshscents', priceLabel: 'PKR 3,200', category: 'Fragrances', city: 'Islamabad', country: 'Pakistan', badge: null, description: 'A floral fragrance with Bulgarian rose at the heart, layered with jasmine and amber base.', rating: 4.5, reviewCount: 41 },
  { id: 'prod_cushion_cover', title: 'Hand-Embroidered Cushion Cover (Set of 2)', shopName: 'Home Decor Plus', shopId: 'shop_home_decor_plus', priceLabel: 'PKR 1,800', category: 'Home & Decor', city: 'Lahore', country: 'Pakistan', badge: 'Handmade', description: 'Set of 2 cotton cushion covers with traditional phulkari embroidery. Size: 16x16 inches.', rating: 4.7, reviewCount: 29 },
];

async function seed() {
  console.log('🌱 BazaarNest demo data seeder starting...\n');

  const batch = db.batch();

  markets.forEach(({ id, badge, ...data }) => {
    const ref = db.collection('markets').doc(id);
    batch.set(ref, { ...data, ...(badge ? { badge } : {}), createdAt: FieldValue.serverTimestamp() });
  });

  shops.forEach(({ id, ...data }) => {
    const ref = db.collection('shops').doc(id);
    batch.set(ref, { ...data, createdAt: FieldValue.serverTimestamp() });
  });

  // Products need multiple batches (Firestore batch limit = 500)
  const productBatch = db.batch();
  products.forEach(({ id, badge, ...data }) => {
    const ref = db.collection('products').doc(id);
    productBatch.set(ref, { ...data, ...(badge ? { badge } : {}), createdAt: FieldValue.serverTimestamp() });
  });

  console.log('Writing markets and shops...');
  await batch.commit();

  console.log('Writing products...');
  await productBatch.commit();

  console.log('\n✅ Done!');
  console.log(`  markets:  ${markets.length}`);
  console.log(`  shops:    ${shops.length}`);
  console.log(`  products: ${products.length}`);
  process.exit(0);
}

seed().catch(e => {
  console.error('❌ Error:', e.message);
  process.exit(1);
});
