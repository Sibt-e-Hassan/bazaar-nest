import 'package:flutter/material.dart';
import 'package:shop_pandaa/app.dart';
import 'package:shop_pandaa/data/mock_data.dart';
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
  String _country = MockData.countries.first;
  bool _showProducts = true;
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
      _showProducts = c == 'All countries' || c == 'India';
      _countryController.text = c == 'All countries' ? '' : c;
    });
  }

  @override
  Widget build(BuildContext context) {
    final emptyMarkets = _country != 'All countries' && _country == 'Qatar';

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
                      options: MockData.countries,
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
          if (emptyMarkets)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingLg),
              sliver: SliverToBoxAdapter(
                child: _EmptyMarkets(),
              ),
            )
          else ...[
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingLg),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => MarketListTile(market: MockData.markets[i]),
                  childCount: MockData.markets.length,
                ),
              ),
            ),
            if (_showProducts) ...[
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
                    subtitle: 'Curated picks from top markets',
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
                      final p = MockData.products[i];
                      return ProductCard(
                        product: p,
                        onTap: () => Navigator.of(context).pushNamed(
                          ShoppandaApp.productRoute,
                          arguments: p.id,
                        ),
                      );
                    },
                    childCount: MockData.products.length,
                  ),
                ),
              ),
            ],
          ],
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
