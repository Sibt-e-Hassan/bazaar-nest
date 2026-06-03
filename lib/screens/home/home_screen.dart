import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shop_pandaa/app.dart';
import 'package:shop_pandaa/data/models.dart';
import 'package:shop_pandaa/theme/app_colors.dart';
import 'package:shop_pandaa/theme/app_theme.dart';
import 'package:shop_pandaa/utils/countries_catalog.dart';
import 'package:shop_pandaa/utils/user_greeting.dart';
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
    this.onOrdersTap,
  });

  final VoidCallback? onSearchTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onOrdersTap;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TextEditingController _countryController;
  String _filterQuery = '';
  String? _selectedChip = CountriesCatalog.allCountriesLabel;
  List<String> _countryOptions = [CountriesCatalog.allCountriesLabel];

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

  void _onCountryFieldChanged(String value) {
    setState(() {
      _filterQuery = value.trim();
      _selectedChip = _chipSelectionForQuery(_filterQuery, _countryOptions);
    });
  }

  void _selectCountry(String country) {
    setState(() {
      _selectedChip = country;
      if (CountriesCatalog.isShowAll(country)) {
        _filterQuery = '';
        _countryController.text = '';
      } else {
        _filterQuery = country;
        _countryController.text = country;
      }
    });
  }

  String? _chipSelectionForQuery(String query, List<String> options) {
    if (CountriesCatalog.isShowAll(query)) {
      return CountriesCatalog.allCountriesLabel;
    }
    final trimmed = query.trim();
    if (options.contains(trimmed)) {
      return trimmed;
    }
    return null;
  }

  Stream<List<MarketItem>> _marketsStream(List<String> countryOptions) {
    final query = _filterQuery;
    final useExactQuery = CountriesCatalog.isExactCountry(query, countryOptions);

    Query<Map<String, dynamic>> firestoreQuery =
        FirebaseFirestore.instance.collection('markets');
    if (useExactQuery) {
      firestoreQuery = firestoreQuery.where('country', isEqualTo: query.trim());
    }

    return firestoreQuery.snapshots().map((snapshot) {
      var items = snapshot.docs
          .map((doc) => MarketItem.fromMap(doc.id, doc.data()))
          .toList();

      if (!useExactQuery && !CountriesCatalog.isShowAll(query)) {
        items = items
            .where((item) => CountriesCatalog.matchesCountry(item.country, query))
            .toList();
      }

      return items;
    });
  }

  Stream<List<ProductItem>> _productsStream(List<String> countryOptions) {
    final query = _filterQuery;
    final useExactQuery = CountriesCatalog.isExactCountry(query, countryOptions);

    Query<Map<String, dynamic>> firestoreQuery =
        FirebaseFirestore.instance.collection('products');
    if (useExactQuery) {
      firestoreQuery = firestoreQuery.where('country', isEqualTo: query.trim());
    }

    return firestoreQuery.snapshots().map((snapshot) {
      var items = snapshot.docs
          .map((doc) => ProductItem.fromMap(doc.id, doc.data()))
          .toList();

      if (!useExactQuery && !CountriesCatalog.isShowAll(query)) {
        items = items
            .where((item) => CountriesCatalog.matchesCountry(item.country, query))
            .toList();
      }

      return items;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<String>>(
      stream: CountriesCatalog.watchOptions(),
      builder: (context, countriesSnapshot) {
        final countryOptions = countriesSnapshot.data ?? _countryOptions;
        if (countriesSnapshot.hasData && countriesSnapshot.data!.isNotEmpty) {
          _countryOptions = countriesSnapshot.data!;
        }
        final chipSelection = _selectedChip != null &&
                countryOptions.contains(_selectedChip)
            ? _selectedChip
            : (_filterQuery.isEmpty
                ? CountriesCatalog.allCountriesLabel
                : _chipSelectionForQuery(_filterQuery, countryOptions));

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
                      Expanded(
                        child: StreamBuilder<String>(
                          stream: UserGreeting.homeSubtitle(),
                          builder: (context, greetingSnapshot) {
                            return BrandHeaderInline(
                              subtitle: greetingSnapshot.data ?? 'Discover markets & shops',
                            );
                          },
                        ),
                      ),
                      _HeaderIcon(icon: Icons.search, onTap: widget.onSearchTap),
                      const SizedBox(width: 8),
                      _HeaderIcon(icon: Icons.receipt_long_outlined, onTap: widget.onOrdersTap),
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
                          onChanged: _onCountryFieldChanged,
                        ),
                        if (_filterQuery.isNotEmpty &&
                            _selectedChip == null &&
                            !CountriesCatalog.isShowAll(_filterQuery)) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Filtering by "$_filterQuery"',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.teal,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          'Quick select',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 8),
                        if (countriesSnapshot.connectionState == ConnectionState.waiting &&
                            _countryOptions.length <= 1)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Center(
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            ),
                          )
                        else
                          FilterChipRow(
                            options: countryOptions,
                            selected: chipSelection,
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
                stream: _marketsStream(countryOptions),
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
                        (context, i) {
                      final market = markets[i];
                      return MarketListTile(
                        market: market,
                        onTap: () => Navigator.of(context).pushNamed(
                          ShoppandaApp.marketDetailRoute,
                          arguments: {
                            'marketId': market.id,
                            'marketName': market.name,
                            'location': market.location,
                          },
                        ),
                      );
                    },
                        childCount: markets.length,
                      ),
                    ),
                  );
                },
              ),
              StreamBuilder<List<ProductItem>>(
                stream: _productsStream(countryOptions),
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
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: CircularProgressIndicator(color: AppColors.teal),
                        ),
                      ),
                    );
                  }

                  final products = snapshot.data!;
                  if (products.isEmpty) {
                    return const SliverPadding(
                      padding: EdgeInsets.symmetric(horizontal: AppTheme.spacingLg),
                      sliver: SliverToBoxAdapter(child: _EmptyProducts()),
                    );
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
                            subtitle: 'Popular picks from markets near you',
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
      },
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

class _EmptyProducts extends StatelessWidget {
  const _EmptyProducts();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          const Icon(Icons.local_fire_department_outlined, size: 40, color: AppColors.teal),
          const SizedBox(height: 12),
          Text(
            'No trending products available right now',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Try a different country filter, or explore markets to discover new items.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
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
          Text(
            'No markets found in this area yet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            'Try another country filter, or check back soon as new markets are added.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
