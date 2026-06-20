import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shop_pandaa/app.dart';
import 'package:shop_pandaa/data/models.dart';
import 'package:shop_pandaa/services/location_service.dart';
import 'package:shop_pandaa/theme/app_colors.dart';
import 'package:shop_pandaa/theme/app_theme.dart';
import 'package:shop_pandaa/utils/user_greeting.dart';
import 'package:shop_pandaa/widgets/brand_header.dart';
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
  String? _currentCity;
  bool _isLoadingLocation = true;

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
      await _detectLocation();
    }
  }

  Future<void> _detectLocation() async {
    if (mounted) {
      setState(() {
        _isLoadingLocation = true;
      });
    }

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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppTheme.radiusLg)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Select City',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.my_location, color: AppColors.teal),
                  title: const Text('Auto-detect Location'),
                  onTap: () {
                    Navigator.pop(context);
                    _detectLocation();
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.location_city, color: AppColors.teal),
                  title: const Text('Karachi'),
                  onTap: () => _setManualCity('Karachi'),
                ),
                ListTile(
                  leading: const Icon(Icons.location_city, color: AppColors.teal),
                  title: const Text('Lahore'),
                  onTap: () => _setManualCity('Lahore'),
                ),
                ListTile(
                  leading: const Icon(Icons.location_city, color: AppColors.teal),
                  title: const Text('Islamabad'),
                  onTap: () => _setManualCity('Islamabad'),
                ),
                ListTile(
                  leading: const Icon(Icons.location_city, color: AppColors.teal),
                  title: const Text('Multan'),
                  onTap: () => _setManualCity('Multan'),
                ),
                ListTile(
                  leading: const Icon(Icons.map, color: AppColors.teal),
                  title: const Text('Whole Pakistan'),
                  onTap: () => _setManualCity(null),
                ),
              ],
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

  Stream<List<MarketItem>> _marketsStream(String? city) {
    var query = FirebaseFirestore.instance
        .collection('markets')
        .where('country', isEqualTo: 'Pakistan');
    
    if (city != null && city.trim().isNotEmpty && city != 'Pakistan') {
      query = query.where('city', isEqualTo: city);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => MarketItem.fromMap(doc.id, doc.data()))
          .toList();
    });
  }


  @override
  Widget build(BuildContext context) {
    final cityName = _currentCity ?? 'Pakistan';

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
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingLg),
            sliver: SliverToBoxAdapter(
              child: GestureDetector(
                onTap: _showCitySelector,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderInput.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on, color: AppColors.teal, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Showing markets in: $cityName',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down, color: AppColors.textLight, size: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          if (_isLoadingLocation)
            const SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: AppColors.teal),
                    SizedBox(height: 16),
                    Text(
                      'Locating markets in your area...',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingLg),
              sliver: SliverToBoxAdapter(
                child: SectionHead(
                  icon: Icons.storefront_outlined,
                  title: 'Markets in $cityName',
                  subtitle: 'Tap a card to see shops, categories, and products.',
                ),
              ),
            ),
            StreamBuilder<List<MarketItem>>(
              stream: _marketsStream(_currentCity),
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
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingLg),
                    sliver: SliverToBoxAdapter(
                      child: _EmptyMarkets(city: cityName),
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
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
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
      color: AppColors.surface,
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
  const _EmptyMarkets({required this.city});

  final String city;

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
            'Check back soon as new markets are added in $city.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
