import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bazaarnest/app.dart';
import 'package:bazaarnest/data/models.dart';
import 'package:bazaarnest/services/location_service.dart';
import 'package:bazaarnest/theme/app_colors.dart';
import 'package:bazaarnest/theme/app_theme.dart';
import 'package:bazaarnest/widgets/brand_header.dart';
import 'package:bazaarnest/widgets/product_card.dart';
import 'package:bazaarnest/widgets/section_head.dart';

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
  String? _currentCity;
  bool _isLoadingLocation = true;

  static const _quickCategories = [
    _Category('All', Icons.grid_view_rounded),
    _Category('Electronics', Icons.devices_other_rounded),
    _Category('Clothing', Icons.checkroom_rounded),
    _Category('Food & Spices', Icons.restaurant_rounded),
    _Category('Gems', Icons.diamond_outlined),
    _Category('Fragrances', Icons.air_rounded),
    _Category('Home & Decor', Icons.weekend_outlined),
  ];

  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _loadCachedLocationAndDetect();
  }

  Future<void> _loadCachedLocationAndDetect() async {
    final cached = await LocationService.getCachedCity();
    if (cached != null) {
      if (mounted) {
        setState(() {
          _currentCity = cached;
          _isLoadingLocation = false;
        });
      }
    } else {
      if (mounted) setState(() => _isLoadingLocation = false);
    }
  }

  Future<void> _detectLocation() async {
    if (mounted) { setState(() => _isLoadingLocation = true); }
    final city = await LocationService.detectCurrentCity();
    if (mounted) {
      setState(() {
        _currentCity = city;
        _isLoadingLocation = false;
      });
    }
  }

  void _showCitySelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        final bottomPadding = MediaQuery.of(context).viewInsets.bottom +
            MediaQuery.of(context).padding.bottom;
        return Padding(
          padding: EdgeInsets.only(bottom: bottomPadding),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Choose City', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  for (final city in ['Karachi', 'Lahore', 'Islamabad', 'Multan', 'Dubai', 'Doha'])
                    ListTile(
                      leading: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.location_city_rounded,
                            size: 18, color: AppColors.primary),
                      ),
                      title: Text(city,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w500,
                              )),
                      onTap: () => _setManualCity(city),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ListTile(
                    leading: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.amberSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.my_location_rounded,
                          size: 18, color: AppColors.amber),
                    ),
                    title: Text('Auto-detect',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w500,
                            )),
                    onTap: () {
                      Navigator.pop(context);
                      _detectLocation();
                    },
                    shape:
                        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  ListTile(
                    leading: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.public_rounded,
                          size: 18, color: AppColors.primary),
                    ),
                    title: Text('All countries',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w500,
                            )),
                    onTap: () => _setManualCity(null),
                    shape:
                        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _setManualCity(String? city) async {
    Navigator.pop(context);
    setState(() {
      _currentCity = city;
      _isLoadingLocation = false;
    });
    if (city != null) {
      await LocationService.cacheCity(city);
    } else {
      await LocationService.clearCachedCity();
    }
  }

  Stream<List<MarketItem>> _marketsStream() {
    var query = FirebaseFirestore.instance.collection('markets').limit(20);
    if (_currentCity != null &&
        _currentCity!.trim().isNotEmpty &&
        _currentCity != 'All') {
      query = FirebaseFirestore.instance
          .collection('markets')
          .where('city', isEqualTo: _currentCity)
          .limit(20);
    }
    return query.snapshots().map((s) =>
        s.docs.map((d) => MarketItem.fromMap(d.id, d.data())).toList());
  }

  Stream<List<ProductItem>> _trendingStream() {
    Query<Map<String, dynamic>> query = FirebaseFirestore.instance
        .collection('products')
        .limit(8);
    if (_currentCity != null && _currentCity!.trim().isNotEmpty) {
      query = FirebaseFirestore.instance
          .collection('products')
          .where('city', isEqualTo: _currentCity)
          .limit(8);
    }
    return query.snapshots().map((s) =>
        s.docs.map((d) => ProductItem.fromMap(d.id, d.data())).toList());
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName?.split(' ').first ?? '';
    final greet = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    return name.isNotEmpty ? '$greet, $name!' : '$greet!';
  }

  @override
  Widget build(BuildContext context) {
    final cityLabel = _currentCity ?? 'All Cities';

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // ── Top App Bar ─────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  const Expanded(child: BrandHeaderInline()),
                  const SizedBox(width: 8),
                  _IconBtn(icon: Icons.search_rounded, onTap: widget.onSearchTap),
                  const SizedBox(width: 8),
                  _IconBtn(
                      icon: Icons.receipt_long_outlined, onTap: widget.onOrdersTap),
                  const SizedBox(width: 8),
                  _IconBtn(
                      icon: Icons.person_outline_rounded, onTap: widget.onProfileTap),
                ],
              ),
            ),
          ),

          // ── Hero Banner ─────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Container(
                constraints: const BoxConstraints(minHeight: 150),
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                  boxShadow: AppColors.buttonShadow,
                ),
                padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _greeting,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Find markets &\nshops near you',
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 10),
                          GestureDetector(
                            onTap: _showCitySelector,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.location_on_rounded,
                                      size: 13, color: Colors.white),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      cityLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(Icons.keyboard_arrow_down_rounded,
                                      size: 15, color: Colors.white),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Decorative market icon
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(Icons.storefront_rounded,
                          size: 42, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Quick Category Filters ───────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 0, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 16, bottom: 12),
                    child: Text('Browse by Category',
                        style: Theme.of(context).textTheme.titleMedium),
                  ),
                  SizedBox(
                    height: 80,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _quickCategories.length,
                      itemBuilder: (context, i) {
                        final cat = _quickCategories[i];
                        final isSelected = _selectedCategory == cat.label;
                        return GestureDetector(
                          onTap: () =>
                              setState(() => _selectedCategory = cat.label),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 10),
                            width: 72,
                            child: Column(
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.primarySoft,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: isSelected
                                        ? AppColors.buttonShadow
                                        : null,
                                  ),
                                  child: Icon(
                                    cat.icon,
                                    size: 22,
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.primary,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  cat.label,
                                  maxLines: 2,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(
                                    fontSize: 9,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.textMuted,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Trending Products ────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
              child: SectionHead(
                icon: Icons.local_fire_department_rounded,
                title: 'Trending Products',
                subtitle: 'Hot picks from nearby shops',
                trailing: 'See all',
                onTrailingTap: widget.onSearchTap,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: StreamBuilder<List<ProductItem>>(
                stream: _trendingStream(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const SizedBox(
                      height: 220,
                      child: Center(
                        child: CircularProgressIndicator(color: AppColors.primary),
                      ),
                    );
                  }
                  final products = snapshot.data!;
                  if (products.isEmpty) {
                    return const SizedBox(
                      height: 80,
                      child: Center(
                          child: Text('No trending products yet.',
                              style:
                                  TextStyle(color: AppColors.textLight))),
                    );
                  }
                  return SizedBox(
                    height: 230,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: products.length,
                      itemBuilder: (context, i) {
                        final product = products[i];
                        return Padding(
                          padding: const EdgeInsets.only(right: 14),
                          child: SizedBox(
                            width: 160,
                            child: ProductCard(
                              product: product,
                              onTap: () => Navigator.of(context).pushNamed(
                                BazaarNestApp.productRoute,
                                arguments: product.id,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),

          // ── Markets section ──────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
            sliver: SliverToBoxAdapter(
              child: SectionHead(
                icon: Icons.storefront_rounded,
                title: 'Markets in $cityLabel',
                subtitle: 'Tap a market to explore shops',
              ),
            ),
          ),

          if (_isLoadingLocation)
            const SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: AppColors.primary),
                    SizedBox(height: 16),
                    Text('Finding markets in your area...',
                        style: TextStyle(color: AppColors.textLight)),
                  ],
                ),
              ),
            )
          else
            StreamBuilder<List<MarketItem>>(
              stream: _marketsStream(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return SliverPadding(
                    padding: const EdgeInsets.all(AppTheme.spacingLg),
                    sliver: SliverToBoxAdapter(
                      child: _ErrorState(
                          message:
                              'Could not load markets. Please try again.'),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(AppTheme.spacingLg),
                      child: Center(
                          child: CircularProgressIndicator(
                              color: AppColors.primary)),
                    ),
                  );
                }

                var markets = snapshot.data!;
                if (_selectedCategory != 'All') {
                  // Filter by tag match
                }

                if (markets.isEmpty) {
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spacingLg),
                    sliver: SliverToBoxAdapter(
                        child: _EmptyMarkets(city: cityLabel)),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => MarketListTile(
                        market: markets[i],
                        onTap: () => Navigator.of(context).pushNamed(
                          BazaarNestApp.marketDetailRoute,
                          arguments: {
                            'marketId': markets[i].id,
                            'marketName': markets[i].name,
                            'location': markets[i].location,
                          },
                        ),
                      ),
                      childCount: markets.length,
                    ),
                  ),
                );
              },
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 16)),
        ],
      ),
    );
  }
}

class _Category {
  const _Category(this.label, this.icon);
  final String label;
  final IconData icon;
}

class _IconBtn extends StatelessWidget {
  const _IconBtn({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
          boxShadow: AppColors.cardShadow,
        ),
        child: Icon(icon, size: 20, color: AppColors.textMuted),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.dangerSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.error_outline_rounded,
                size: 32, color: AppColors.danger),
          ),
          const SizedBox(height: 16),
          Text(message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _EmptyMarkets extends StatelessWidget {
  const _EmptyMarkets({required this.city});
  final String city;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.storefront_outlined,
                size: 40, color: AppColors.primary),
          ),
          const SizedBox(height: 20),
          Text('No markets in $city yet',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            'New markets are being added. Try selecting a different city.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
