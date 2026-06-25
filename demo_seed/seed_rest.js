/**
 * BazaarNest Demo Data Seeder — REST API Method
 * Uses the Firestore REST API with the Firebase CLI session token.
 * Run: node demo_seed/seed_rest.js
 *
 * This auto-fetches an access token from the Firebase CLI local credentials store.
 */

const https = require('https');
const path = require('path');
const fs = require('fs');
const os = require('os');

const PROJECT_ID = 'bazar-nest';
const FIRESTORE_BASE = `https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents`;

// ── Helpers ───────────────────────────────────────────────────────────────────

function getFirebaseToken() {
  // Firebase CLI stores refresh tokens in ~/.config/configstore/firebase-tools.json
  const paths = [
    path.join(os.homedir(), '.config', 'configstore', 'firebase-tools.json'),
    path.join(process.env.APPDATA || '', 'npm', 'node_modules', 'firebase-tools', '.config', 'configstore', 'firebase-tools.json'),
    path.join(os.homedir(), 'AppData', 'Roaming', 'npm-cache', 'firebase-tools.json'),
  ];

  // Try standard configstore location on Windows
  const configstorePath = path.join(os.homedir(), 'AppData', 'Roaming', 'npm', 'node_modules', 'firebase-tools', 'lib', 'command', 'login.js');
  
  // Actually find the configstore
  const configstoreDir = path.join(os.homedir(), '.config', 'configstore');
  const windowsConfigstore = path.join(os.homedir(), 'AppData', 'Roaming', 'Roaming', 'configstore');
  
  const possiblePaths = [
    path.join(os.homedir(), '.config', 'configstore', 'firebase-tools.json'),
    path.join(os.homedir(), 'AppData', 'Roaming', 'configstore', 'firebase-tools.json'),
  ];

  for (const p of possiblePaths) {
    if (fs.existsSync(p)) {
      try {
        const config = JSON.parse(fs.readFileSync(p, 'utf8'));
        const tokens = config.tokens;
        if (tokens && tokens.refresh_token) {
          return tokens.refresh_token;
        }
      } catch {}
    }
  }
  return null;
}

function toFirestoreValue(val) {
  if (val === null || val === undefined) return { nullValue: null };
  if (typeof val === 'string') return { stringValue: val };
  if (typeof val === 'number') {
    if (Number.isInteger(val)) return { integerValue: val.toString() };
    return { doubleValue: val };
  }
  if (typeof val === 'boolean') return { booleanValue: val };
  if (Array.isArray(val)) return { arrayValue: { values: val.map(toFirestoreValue) } };
  if (typeof val === 'object') {
    const fields = {};
    for (const [k, v] of Object.entries(val)) {
      if (v !== null && v !== undefined) {
        fields[k] = toFirestoreValue(v);
      }
    }
    return { mapValue: { fields } };
  }
  return { stringValue: String(val) };
}

function buildFirestoreDoc(data) {
  const fields = {};
  for (const [k, v] of Object.entries(data)) {
    if (v !== null && v !== undefined) {
      fields[k] = toFirestoreValue(v);
    }
  }
  return { fields };
}

async function fetchAccessToken(refreshToken) {
  return new Promise((resolve, reject) => {
    const postData = new URLSearchParams({
      client_id: '563584335869-fgrhgmd47bqnekij5i8b5pr03ho849e6.apps.googleusercontent.com',
      client_secret: 'j9iVZfS8ynKeeT4W5cXPMIp3',
      grant_type: 'refresh_token',
      refresh_token: refreshToken,
    }).toString();

    const req = https.request({
      hostname: 'oauth2.googleapis.com',
      path: '/token',
      method: 'POST',
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Content-Length': Buffer.byteLength(postData),
      }
    }, (res) => {
      let body = '';
      res.on('data', chunk => body += chunk);
      res.on('end', () => {
        try {
          const parsed = JSON.parse(body);
          if (parsed.access_token) {
            resolve(parsed.access_token);
          } else {
            reject(new Error('No access token in response: ' + body));
          }
        } catch (e) {
          reject(e);
        }
      });
    });
    req.on('error', reject);
    req.write(postData);
    req.end();
  });
}

async function setDocument(accessToken, collection, docId, data) {
  const url = `${FIRESTORE_BASE}/${collection}/${docId}`;
  const body = JSON.stringify(buildFirestoreDoc(data));

  return new Promise((resolve, reject) => {
    const urlObj = new URL(url);
    const req = https.request({
      hostname: urlObj.hostname,
      path: urlObj.pathname + '?currentDocument.exists=false',
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${accessToken}`,
        'Content-Type': 'application/json',
        'Content-Length': Buffer.byteLength(body),
      }
    }, (res) => {
      let responseBody = '';
      res.on('data', chunk => responseBody += chunk);
      res.on('end', () => {
        if (res.statusCode === 200 || res.statusCode === 409) {
          // 409 = already exists, that's fine
          resolve();
        } else if (res.statusCode === 400 || res.statusCode === 404) {
          // Try PATCH (update or create) instead
          patchDocument(accessToken, collection, docId, data).then(resolve).catch(reject);
        } else {
          reject(new Error(`HTTP ${res.statusCode}: ${responseBody.slice(0, 200)}`));
        }
      });
    });
    req.on('error', reject);
    req.write(body);
    req.end();
  });
}

async function patchDocument(accessToken, collection, docId, data) {
  const url = `${FIRESTORE_BASE}/${collection}/${docId}`;
  const body = JSON.stringify(buildFirestoreDoc(data));

  return new Promise((resolve, reject) => {
    const urlObj = new URL(url);
    const req = https.request({
      hostname: urlObj.hostname,
      path: urlObj.pathname,
      method: 'PATCH',
      headers: {
        'Authorization': `Bearer ${accessToken}`,
        'Content-Type': 'application/json',
        'Content-Length': Buffer.byteLength(body),
      }
    }, (res) => {
      let responseBody = '';
      res.on('data', chunk => responseBody += chunk);
      res.on('end', () => {
        if (res.statusCode >= 200 && res.statusCode < 300) {
          resolve();
        } else {
          reject(new Error(`PATCH HTTP ${res.statusCode}: ${responseBody.slice(0, 200)}`));
        }
      });
    });
    req.on('error', reject);
    req.write(body);
    req.end();
  });
}

const markets = [
  { id: 'market_karachi_saddar', name: 'Saddar Bazaar', location: 'Saddar, Karachi', city: 'Karachi', country: 'Pakistan', description: 'One of the oldest and most vibrant commercial areas in Karachi. Famous for electronics, clothing, and traditional goods.', shopCount: 48, rating: 4.3, badge: 'Popular' },
  { id: 'market_karachi_tariq', name: 'Tariq Road Market', location: 'Tariq Road, Karachi', city: 'Karachi', country: 'Pakistan', description: 'A trendy shopping district known for fashion, bridal wear, and accessories.', shopCount: 32, rating: 4.5, badge: 'Trending' },
  { id: 'market_lahore_liberty', name: 'Liberty Market', location: 'Gulberg, Lahore', city: 'Lahore', country: 'Pakistan', description: "Lahore's premier shopping destination.", shopCount: 56, rating: 4.6, badge: 'Top Rated' },
  { id: 'market_lahore_anarkali', name: 'Anarkali Bazaar', location: 'Old City, Lahore', city: 'Lahore', country: 'Pakistan', description: 'A historic market known for traditional fabrics, gems, handicrafts, and street food.', shopCount: 75, rating: 4.4, badge: 'Heritage' },
  { id: 'market_islamabad_jinnah', name: 'Jinnah Super Market', location: 'F-7, Islamabad', city: 'Islamabad', country: 'Pakistan', description: 'A well-organized market with a mix of clothing, electronics, restaurants, and service shops.', shopCount: 24, rating: 4.2 },
  { id: 'market_islamabad_g9', name: 'G-9 Markaz', location: 'G-9, Islamabad', city: 'Islamabad', country: 'Pakistan', description: 'A busy commercial hub in Islamabad with diverse shops for everyday needs.', shopCount: 38, rating: 4.1 },
];

const shops = [
  { id: 'shop_techzone', marketId: 'market_karachi_saddar', name: 'TechZone Electronics', category: 'Electronics', city: 'Karachi', country: 'Pakistan', description: 'Latest smartphones, laptops, and accessories at competitive prices.', tags: ['Electronics', 'Mobiles', 'Laptops'], rating: 4.4, reviewCount: 128 },
  { id: 'shop_zara_boutique', marketId: 'market_karachi_tariq', name: 'Zara Boutique', category: 'Clothing', city: 'Karachi', country: 'Pakistan', description: 'Elegant ready-to-wear and custom stitching for women.', tags: ['Clothing', 'Fashion', 'Stitching'], rating: 4.7, reviewCount: 84 },
  { id: 'shop_spice_haven', marketId: 'market_lahore_anarkali', name: 'Spice Haven', category: 'Food & Spices', city: 'Lahore', country: 'Pakistan', description: 'Authentic Pakistani spices, dry fruits, and traditional condiments.', tags: ['Food & Spices', 'Organic', 'Traditional'], rating: 4.8, reviewCount: 213 },
  { id: 'shop_gem_palace', marketId: 'market_lahore_anarkali', name: 'Gem Palace', category: 'Gems', city: 'Lahore', country: 'Pakistan', description: 'Precious and semi-precious gemstones including emeralds, rubies, and topaz.', tags: ['Gems', 'Jewelry', 'Precious Stones'], rating: 4.6, reviewCount: 67 },
  { id: 'shop_freshscents', marketId: 'market_islamabad_jinnah', name: 'FreshScents Fragrances', category: 'Fragrances', city: 'Islamabad', country: 'Pakistan', description: 'Imported and local attar, perfumes, and oud collections.', tags: ['Fragrances', 'Attar', 'Perfume', 'Oud'], rating: 4.5, reviewCount: 95 },
  { id: 'shop_home_decor_plus', marketId: 'market_lahore_liberty', name: 'Home Decor Plus', category: 'Home & Decor', city: 'Lahore', country: 'Pakistan', description: 'Beautiful home accessories, cushion covers, lamps, and decorative items.', tags: ['Home & Decor', 'Cushions', 'Lamps'], rating: 4.3, reviewCount: 52 },
];

const products = [
  { id: 'prod_samsung_s23', title: 'Samsung Galaxy S23 (256GB)', shopName: 'TechZone Electronics', shopId: 'shop_techzone', priceLabel: 'PKR 185,000', category: 'Electronics', city: 'Karachi', country: 'Pakistan', badge: 'Hot Deal', description: 'Samsung Galaxy S23 with 256GB storage, 8GB RAM, and 50MP triple camera. 1 year warranty.', rating: 4.5, reviewCount: 43 },
  { id: 'prod_iphone_15', title: 'iPhone 15 (128GB) — Black', shopName: 'TechZone Electronics', shopId: 'shop_techzone', priceLabel: 'PKR 245,000', category: 'Electronics', city: 'Karachi', country: 'Pakistan', badge: 'New', description: 'Apple iPhone 15 with A16 Bionic chip, USB-C charging, and 48MP main camera.', rating: 4.7, reviewCount: 88 },
  { id: 'prod_laptop_dell', title: 'Dell Inspiron 15 3000 (i5, 8GB)', shopName: 'TechZone Electronics', shopId: 'shop_techzone', priceLabel: 'PKR 120,000', category: 'Electronics', city: 'Karachi', country: 'Pakistan', description: 'Dell Inspiron 15 with Intel i5 processor, 8GB RAM, 512GB SSD, and Windows 11.', rating: 4.2, reviewCount: 31 },
  { id: 'prod_lawn_suit', title: 'Printed Lawn 3-Piece Suit', shopName: 'Zara Boutique', shopId: 'shop_zara_boutique', priceLabel: 'PKR 3,500', category: 'Clothing', city: 'Karachi', country: 'Pakistan', badge: 'Summer Pick', description: 'Premium lawn fabric with intricate floral print. Unstitched 3-piece set with dupatta.', rating: 4.6, reviewCount: 57 },
  { id: 'prod_khaddar_suit', title: 'Embroidered Khaddar Suit', shopName: 'Zara Boutique', shopId: 'shop_zara_boutique', priceLabel: 'PKR 6,200', category: 'Clothing', city: 'Karachi', country: 'Pakistan', badge: 'Best Seller', description: 'Warm khaddar fabric with rich embroidery. Ideal for winters. Custom stitching available.', rating: 4.8, reviewCount: 34 },
  { id: 'prod_kashmiri_mix', title: 'Kashmiri Spice Mix (250g)', shopName: 'Spice Haven', shopId: 'shop_spice_haven', priceLabel: 'PKR 550', category: 'Food & Spices', city: 'Lahore', country: 'Pakistan', badge: 'Organic', description: 'Authentic Kashmiri blend of cardamom, cinnamon, black pepper, and rose petals.', rating: 4.9, reviewCount: 142 },
  { id: 'prod_roasted_nuts', title: 'Mixed Roasted Dry Fruits (500g)', shopName: 'Spice Haven', shopId: 'shop_spice_haven', priceLabel: 'PKR 1,200', category: 'Food & Spices', city: 'Lahore', country: 'Pakistan', badge: 'Premium', description: 'Assorted cashews, almonds, walnuts, and pistachios. Lightly roasted with no artificial additives.', rating: 4.7, reviewCount: 89 },
  { id: 'prod_emerald_ring', title: 'Natural Emerald Ring (Silver)', shopName: 'Gem Palace', shopId: 'shop_gem_palace', priceLabel: 'PKR 18,500', category: 'Gems', city: 'Lahore', country: 'Pakistan', badge: 'Certified', description: 'Natural Swat Valley emerald set in 925 silver. Comes with gemological certificate.', rating: 4.6, reviewCount: 23 },
  { id: 'prod_topaz_pendant', title: 'Blue Topaz Pendant Necklace', shopName: 'Gem Palace', shopId: 'shop_gem_palace', priceLabel: 'PKR 9,800', category: 'Gems', city: 'Lahore', country: 'Pakistan', description: 'Sky-blue topaz in a delicate silver setting. Perfect as a gift.', rating: 4.4, reviewCount: 17 },
  { id: 'prod_oud_al_arab', title: 'Oud Al Arab (Attar, 12ml)', shopName: 'FreshScents Fragrances', shopId: 'shop_freshscents', priceLabel: 'PKR 4,500', category: 'Fragrances', city: 'Islamabad', country: 'Pakistan', badge: 'Top Seller', description: 'Rich Arabian oud attar with notes of sandalwood, musk, and rose. Alcohol-free, long-lasting.', rating: 4.8, reviewCount: 76 },
  { id: 'prod_rose_perfume', title: 'Rose Garden Eau de Parfum (50ml)', shopName: 'FreshScents Fragrances', shopId: 'shop_freshscents', priceLabel: 'PKR 3,200', category: 'Fragrances', city: 'Islamabad', country: 'Pakistan', description: 'A floral fragrance with Bulgarian rose at the heart, layered with jasmine and amber base.', rating: 4.5, reviewCount: 41 },
  { id: 'prod_cushion_cover', title: 'Hand-Embroidered Cushion Cover (Set of 2)', shopName: 'Home Decor Plus', shopId: 'shop_home_decor_plus', priceLabel: 'PKR 1,800', category: 'Home & Decor', city: 'Lahore', country: 'Pakistan', badge: 'Handmade', description: 'Set of 2 cotton cushion covers with traditional phulkari embroidery. 16x16 inches.', rating: 4.7, reviewCount: 29 },
];

async function main() {
  console.log('🌱 BazaarNest Demo Data Seeder\n');

  const refreshToken = getFirebaseToken();
  if (!refreshToken) {
    console.error('❌ Firebase credentials not found. Make sure you are logged in via `firebase login`.');
    console.error('   Searched paths:');
    console.error('   - ~/.config/configstore/firebase-tools.json');
    console.error('   - ~/AppData/Roaming/configstore/firebase-tools.json');
    process.exit(1);
  }

  console.log('🔑 Getting access token...');
  const accessToken = await fetchAccessToken(refreshToken);
  console.log('✅ Authenticated\n');

  console.log('📦 Seeding markets...');
  for (const { id, ...data } of markets) {
    await patchDocument(accessToken, 'markets', id, data);
    console.log(`  ✅ ${data.name}`);
  }

  console.log('\n🏪 Seeding shops...');
  for (const { id, ...data } of shops) {
    await patchDocument(accessToken, 'shops', id, data);
    console.log(`  ✅ ${data.name}`);
  }

  console.log('\n🛍️  Seeding products...');
  for (const { id, ...data } of products) {
    await patchDocument(accessToken, 'products', id, data);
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
