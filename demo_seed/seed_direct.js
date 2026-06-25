/**
 * BazaarNest Demo Data Seeder — Uses Firebase CLI stored token
 * Run: node demo_seed/seed_direct.js
 */

const https = require('https');
const path = require('path');

const PROJECT_ID = 'bazar-nest';

// Read token from firebase-tools configstore
function getToken() {
  try {
    const fbTools = path.join(process.env.APPDATA || '', 'npm', 'node_modules', 'firebase-tools');
    const pkg = require(path.join(fbTools, 'package.json'));
    const Configstore = require(path.join(fbTools, 'node_modules', 'configstore'));
    const store = new Configstore(pkg.name);
    const tokens = store.get('tokens');
    return tokens ? tokens.access_token : null;
  } catch (e) {
    console.error('getToken error:', e.message);
    return null;
  }
}

function toFirestoreDoc(data) {
  const fields = {};
  for (const [k, v] of Object.entries(data)) {
    if (v === null || v === undefined) continue;
    if (typeof v === 'string') fields[k] = { stringValue: v };
    else if (typeof v === 'boolean') fields[k] = { booleanValue: v };
    else if (Number.isInteger(v)) fields[k] = { integerValue: v.toString() };
    else if (typeof v === 'number') fields[k] = { doubleValue: v };
    else if (Array.isArray(v)) fields[k] = { arrayValue: { values: v.map(x => ({ stringValue: x })) } };
  }
  return { fields };
}

function httpsRequest(options, body) {
  return new Promise((resolve, reject) => {
    const req = https.request(options, (res) => {
      let data = '';
      res.on('data', c => data += c);
      res.on('end', () => resolve({ status: res.statusCode, body: data }));
    });
    req.on('error', reject);
    if (body) req.write(body);
    req.end();
  });
}

async function upsert(token, collection, id, data) {
  const body = JSON.stringify(toFirestoreDoc(data));
  const res = await httpsRequest({
    hostname: 'firestore.googleapis.com',
    path: `/v1/projects/${PROJECT_ID}/databases/(default)/documents/${collection}/${id}`,
    method: 'PATCH',
    headers: {
      'Authorization': `Bearer ${token}`,
      'Content-Type': 'application/json',
      'Content-Length': Buffer.byteLength(body),
    }
  }, body);
  if (res.status < 200 || res.status >= 300) {
    throw new Error(`HTTP ${res.status}: ${res.body.slice(0, 300)}`);
  }
}

const markets = [
  { id: 'market_karachi_saddar', name: 'Saddar Bazaar', location: 'Saddar, Karachi', city: 'Karachi', country: 'Pakistan', description: 'One of the oldest and most vibrant commercial areas in Karachi. Famous for electronics, clothing, and traditional goods.', shopCount: 48, rating: 4.3, badge: 'Popular' },
  { id: 'market_karachi_tariq', name: 'Tariq Road Market', location: 'Tariq Road, Karachi', city: 'Karachi', country: 'Pakistan', description: 'A trendy shopping district known for fashion, bridal wear, and accessories.', shopCount: 32, rating: 4.5, badge: 'Trending' },
  { id: 'market_lahore_liberty', name: 'Liberty Market', location: 'Gulberg, Lahore', city: 'Lahore', country: 'Pakistan', description: "Lahore's premier shopping destination offering clothes, shoes, electronics, and street food.", shopCount: 56, rating: 4.6, badge: 'Top Rated' },
  { id: 'market_lahore_anarkali', name: 'Anarkali Bazaar', location: 'Old City, Lahore', city: 'Lahore', country: 'Pakistan', description: 'A historic market known for traditional fabrics, gems, handicrafts, and street food. A must-visit in Lahore.', shopCount: 75, rating: 4.4, badge: 'Heritage' },
  { id: 'market_islamabad_jinnah', name: 'Jinnah Super Market', location: 'F-7, Islamabad', city: 'Islamabad', country: 'Pakistan', description: 'A well-organized market with a mix of clothing, electronics, restaurants, and service shops.', shopCount: 24, rating: 4.2 },
  { id: 'market_islamabad_g9', name: 'G-9 Markaz', location: 'G-9, Islamabad', city: 'Islamabad', country: 'Pakistan', description: 'A busy commercial hub in Islamabad with diverse shops for everyday needs and specialty goods.', shopCount: 38, rating: 4.1 },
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
  { id: 'prod_samsung_s23', title: 'Samsung Galaxy S23 (256GB)', shopName: 'TechZone Electronics', shopId: 'shop_techzone', priceLabel: 'PKR 185,000', category: 'Electronics', city: 'Karachi', country: 'Pakistan', badge: 'Hot Deal', description: 'Samsung Galaxy S23 with 256GB storage, 8GB RAM, and 50MP triple camera system. 1 year warranty.', rating: 4.5, reviewCount: 43 },
  { id: 'prod_iphone_15', title: 'iPhone 15 (128GB) — Black', shopName: 'TechZone Electronics', shopId: 'shop_techzone', priceLabel: 'PKR 245,000', category: 'Electronics', city: 'Karachi', country: 'Pakistan', badge: 'New', description: 'Apple iPhone 15 with A16 Bionic chip, USB-C charging, and 48MP main camera.', rating: 4.7, reviewCount: 88 },
  { id: 'prod_laptop_dell', title: 'Dell Inspiron 15 3000 (i5, 8GB)', shopName: 'TechZone Electronics', shopId: 'shop_techzone', priceLabel: 'PKR 120,000', category: 'Electronics', city: 'Karachi', country: 'Pakistan', description: 'Dell Inspiron 15 with Intel i5 processor, 8GB RAM, 512GB SSD, and Windows 11.', rating: 4.2, reviewCount: 31 },
  { id: 'prod_lawn_suit', title: 'Printed Lawn 3-Piece Suit', shopName: 'Zara Boutique', shopId: 'shop_zara_boutique', priceLabel: 'PKR 3,500', category: 'Clothing', city: 'Karachi', country: 'Pakistan', badge: 'Summer Pick', description: 'Premium lawn fabric with intricate floral print. Unstitched 3-piece set with dupatta.', rating: 4.6, reviewCount: 57 },
  { id: 'prod_khaddar_suit', title: 'Embroidered Khaddar Suit', shopName: 'Zara Boutique', shopId: 'shop_zara_boutique', priceLabel: 'PKR 6,200', category: 'Clothing', city: 'Karachi', country: 'Pakistan', badge: 'Best Seller', description: 'Warm khaddar fabric with rich embroidery. Ideal for winters. Custom stitching available.', rating: 4.8, reviewCount: 34 },
  { id: 'prod_kashmiri_mix', title: 'Kashmiri Spice Mix (250g)', shopName: 'Spice Haven', shopId: 'shop_spice_haven', priceLabel: 'PKR 550', category: 'Food & Spices', city: 'Lahore', country: 'Pakistan', badge: 'Organic', description: 'Authentic Kashmiri blend of cardamom, cinnamon, black pepper, and rose petals.', rating: 4.9, reviewCount: 142 },
  { id: 'prod_roasted_nuts', title: 'Mixed Roasted Dry Fruits (500g)', shopName: 'Spice Haven', shopId: 'shop_spice_haven', priceLabel: 'PKR 1,200', category: 'Food & Spices', city: 'Lahore', country: 'Pakistan', badge: 'Premium', description: 'Assorted cashews, almonds, walnuts, and pistachios. Lightly roasted with no artificial additives.', rating: 4.7, reviewCount: 89 },
  { id: 'prod_emerald_ring', title: 'Natural Emerald Ring (Silver)', shopName: 'Gem Palace', shopId: 'shop_gem_palace', priceLabel: 'PKR 18,500', category: 'Gems', city: 'Lahore', country: 'Pakistan', badge: 'Certified', description: 'Natural Swat Valley emerald set in 925 silver. Comes with gemological certificate of authenticity.', rating: 4.6, reviewCount: 23 },
  { id: 'prod_topaz_pendant', title: 'Blue Topaz Pendant Necklace', shopName: 'Gem Palace', shopId: 'shop_gem_palace', priceLabel: 'PKR 9,800', category: 'Gems', city: 'Lahore', country: 'Pakistan', description: 'Sky-blue topaz in a delicate silver setting. Perfect as a gift.', rating: 4.4, reviewCount: 17 },
  { id: 'prod_oud_al_arab', title: 'Oud Al Arab (Attar, 12ml)', shopName: 'FreshScents Fragrances', shopId: 'shop_freshscents', priceLabel: 'PKR 4,500', category: 'Fragrances', city: 'Islamabad', country: 'Pakistan', badge: 'Top Seller', description: 'Rich Arabian oud attar with notes of sandalwood, musk, and rose. Alcohol-free, long-lasting.', rating: 4.8, reviewCount: 76 },
  { id: 'prod_rose_perfume', title: 'Rose Garden Eau de Parfum (50ml)', shopName: 'FreshScents Fragrances', shopId: 'shop_freshscents', priceLabel: 'PKR 3,200', category: 'Fragrances', city: 'Islamabad', country: 'Pakistan', description: 'A floral fragrance with Bulgarian rose at the heart, layered with jasmine and amber base.', rating: 4.5, reviewCount: 41 },
  { id: 'prod_cushion_cover', title: 'Hand-Embroidered Cushion Cover (Set of 2)', shopName: 'Home Decor Plus', shopId: 'shop_home_decor_plus', priceLabel: 'PKR 1,800', category: 'Home & Decor', city: 'Lahore', country: 'Pakistan', badge: 'Handmade', description: 'Set of 2 cotton cushion covers with traditional phulkari embroidery. Size: 16x16 inches.', rating: 4.7, reviewCount: 29 },
];

async function main() {
  console.log('🌱 BazaarNest Demo Data Seeder\n');
  
  const token = getToken();
  if (!token) {
    console.error('❌ Could not find Firebase access token. Please run `firebase login` first.');
    process.exit(1);
  }

  // Test token validity with a simple read
  const testRes = await httpsRequest({
    hostname: 'firestore.googleapis.com',
    path: `/v1/projects/${PROJECT_ID}/databases/(default)/documents/markets?pageSize=1`,
    method: 'GET',
    headers: { 'Authorization': `Bearer ${token}` }
  }, null);

  if (testRes.status === 401) {
    console.error('❌ Firebase token expired. Please run `firebase login` again.');
    process.exit(1);
  }

  console.log('✅ Authenticated with Firebase\n');

  console.log('📦 Seeding markets...');
  for (const { id, ...data } of markets) {
    await upsert(token, 'markets', id, data);
    console.log(`  ✅ ${data.name}`);
  }

  console.log('\n🏪 Seeding shops...');
  for (const { id, ...data } of shops) {
    await upsert(token, 'shops', id, data);
    console.log(`  ✅ ${data.name}`);
  }

  console.log('\n🛍️  Seeding products...');
  for (const { id, ...data } of products) {
    await upsert(token, 'products', id, data);
    console.log(`  ✅ ${data.title}`);
  }

  console.log('\n🎉 Seed complete!');
  console.log(`  markets:  ${markets.length}`);
  console.log(`  shops:    ${shops.length}`);
  console.log(`  products: ${products.length}`);
}

main().catch(e => {
  console.error('❌ Error:', e.message);
  process.exit(1);
});
