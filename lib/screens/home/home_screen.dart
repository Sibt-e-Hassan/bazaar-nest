import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shop_pandaa/app.dart';
import 'package:shop_pandaa/data/models.dart';
import 'package:shop_pandaa/theme/app_colors.dart';
import 'package:shop_pandaa/theme/app_theme.dart';
import 'package:shop_pandaa/widgets/app_card.dart';
import 'package:shop_pandaa/widgets/brand_header.dart';
import 'package:shop_pandaa/widgets/filter_chip.dart';
import 'package:shop_pandaa/widgets/outlined_field.dart';
import 'package:shop_pandaa/widgets/product_card.dart';
import 'package:shop_pandaa/widgets/section_head.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.onSearchTap,
    this.onProfileTap,
  });

  final VoidCallback? onSearchTap;
  final VoidCallback? onProfileTap;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _countries = [
    'All countries',
    'India',
    'United Arab Emirates',
    'Pakistan',
    'Qatar',
  ];

  String _country = _countries.first;
  late final TextEditingController _countryController;

  @override
  void initState() {
    super.initState();
    _countryController = TextEditingController();
  }

  @override
  void dispose() {
    _countryController.dispose();
    super.dispose();
  }

  void _selectCountry(String c) {
    setState(() {
      _country = c;
      _countryController.text = c == 'All countries' ? '' : c;
    });
  }

  Stream<List<MarketItem>> _marketsStream() {
    Query<Map<String, dynamic>> query = FirebaseFirestore.instance.collection('markets');
    if (_country != 'All countries') {
      query = query.where('country', isEqualTo: _country);
    }
    return query.snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => MarketItem.fromMap(doc.id, doc.data())).toList(),
    );
  }

  Stream<List<ProductItem>> _productsStream() {
    Query<Map<String, dynamic>> query = FirebaseFirestore.instance.collection('products');
    if (_country != 'All countries') {
      query = query.where('country', isEqualTo: _country);
    }
    return query.snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => ProductItem.fromMap(doc.id, doc.data())).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.spacingLg,
              8,
              AppTheme.spacingLg,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(child: BrandHeaderInline()),
                  _HeaderIcon(icon: Icons.search, onTap: widget.onSearchTap),
                  const SizedBox(width: 8),
                  _HeaderIcon(icon: Icons.receipt_long_outlined, onTap: () {}),
                  const SizedBox(width: 8),
                  _HeaderIcon(icon: Icons.person_outline, onTap: widget.onProfileTap),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            sliver: SliverToBoxAdapter(
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SectionHead(
                      icon: Icons.public,
                      title: 'Explore markets',
                      subtitle:
                          'Choose a country, then open a market to browse shops by category.',
                    ),
                    OutlinedField(
                      label: 'Country',
                      controller: _countryController,
                      prefixIcon: Icons.public,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Quick select',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 8),
                    FilterChipRow(
                      options: _countries,
                      selected: _country,
                      onSelected: _selectCountry,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingLg),
            sliver: SliverToBoxAdapter(
              child: SectionHead(
                icon: Icons.storefront_outlined,
                title: 'Markets near you',
                subtitle: 'Tap a card to see shops, categories, and products.',
              ),
            ),
          ),
          StreamBuilder<List<MarketItem>>(
            stream: _marketsStream(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(AppTheme.spacingLg),
                    child: Text('Failed to load markets from Firestore.'),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(AppTheme.spacingLg),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                );
              }

              final markets = snapshot.data!;
              if (markets.isEmpty) {
                return const SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: AppTheme.spacingLg),
                  sliver: SliverToBoxAdapter(
                    child: _EmptyMarkets(),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingLg),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => MarketListTile(market: markets[i]),
                    childCount: markets.length,
                  ),
                ),
              );
            },
          ),
          StreamBuilder<List<ProductItem>>(
            stream: _productsStream(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(AppTheme.spacingLg),
                    child: Text('Failed to load products from Firestore.'),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const SliverToBoxAdapter(
                  child: SizedBox.shrink(),
                );
              }

              final products = snapshot.data!;
              if (products.isEmpty) {
                return const SliverToBoxAdapter(child: SizedBox.shrink());
              }

              return SliverMainAxisGroup(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppTheme.spacingLg,
                      8,
                      AppTheme.spacingLg,
                      8,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: SectionHead(
                        icon: Icons.local_fire_department_outlined,
                        title: 'Trending near you',
                        subtitle: 'Live products from Cloud Firestore',
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingLg),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: 0.52,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, i) {
                          final p = products[i];
                          return ProductCard(
                            product: p,
                            onTap: () => Navigator.of(context).pushNamed(
                              ShoppandaApp.productRoute,
                              arguments: p.id,
                            ),
                          );
                        },
                        childCount: products.length,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.75),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: AppColors.cardShadow,
          ),
          child: Icon(icon, size: 20, color: AppColors.text),
        ),
      ),
    );
  }
}

class _EmptyMarkets extends StatelessWidget {
  const _EmptyMarkets();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: AppColors.primarySoft.withValues(alpha: 0.5),
              shape: BoxShape.circle,
              boxShadow: AppColors.cardShadow,
            ),
            child: const Icon(Icons.search_off, size: 36, color: AppColors.teal),
          ),
          const SizedBox(height: 20),
          Text('No markets match', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 18)),
          const SizedBox(height: 8),
          Text(
            'Try another country filter, or add markets for that country in your Firestore catalog.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
