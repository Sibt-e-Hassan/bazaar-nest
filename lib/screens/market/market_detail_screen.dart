import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shop_pandaa/app.dart';
import 'package:shop_pandaa/data/models.dart';
import 'package:shop_pandaa/theme/app_colors.dart';
import 'package:shop_pandaa/theme/app_theme.dart';
import 'package:shop_pandaa/widgets/app_card.dart';
import 'package:shop_pandaa/widgets/gradient_scaffold.dart';
import 'package:shop_pandaa/widgets/section_head.dart';

class MarketDetailScreen extends StatelessWidget {
  const MarketDetailScreen({
    super.key,
    required this.marketId,
    required this.marketName,
    this.location,
  });

  final String marketId;
  final String marketName;
  final String? location;

  Stream<List<ShopItem>> _shopsStream() {
    return FirebaseFirestore.instance
        .collection('shops')
        .where('marketId', isEqualTo: marketId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ShopItem.fromMap(doc.id, doc.data()))
              .toList()
            ..sort((a, b) {
              final categoryCompare = a.category.compareTo(b.category);
              if (categoryCompare != 0) {
                return categoryCompare;
              }
              return a.name.compareTo(b.name);
            }),
        );
  }

  Map<String, List<ShopItem>> _groupByCategory(List<ShopItem> shops) {
    final grouped = <String, List<ShopItem>>{};
    for (final shop in shops) {
      grouped.putIfAbsent(shop.category, () => []).add(shop);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(marketName),
        centerTitle: true,
      ),
      body: StreamBuilder<List<ShopItem>>(
        stream: _shopsStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(AppTheme.spacingLg),
                child: Text('Failed to load shops from Firestore.'),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: AppColors.teal));
          }

          final shops = snapshot.data!;
          if (shops.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacingLg),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.storefront_outlined, size: 48, color: AppColors.teal),
                    const SizedBox(height: 16),
                    Text(
                      'No shops in this market yet',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No shops are listed for this market yet. Check back soon as new sellers join Shop Panda.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            );
          }

          final grouped = _groupByCategory(shops);
          final categories = grouped.keys.toList()..sort();

          return ListView(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHead(
                      icon: Icons.store_mall_directory_outlined,
                      title: 'Shops & categories',
                      subtitle: 'Browse vendors inside this market by category.',
                    ),
                    if (location != null && location!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        location!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      '${shops.length} shops · ${categories.length} categories',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.teal,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              for (final category in categories) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    category.toUpperCase(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: AppColors.teal,
                        ),
                  ),
                ),
                ...grouped[category]!.map(
                  (shop) => _ShopListTile(
                    shop: shop,
                    marketName: marketName,
                    onTap: () => Navigator.of(context).pushNamed(
                      ShoppandaApp.shopDetailRoute,
                      arguments: {
                        'shopId': shop.id,
                        'shopName': shop.name,
                        'category': shop.category,
                        'marketName': marketName,
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ShopListTile extends StatelessWidget {
  const _ShopListTile({
    required this.shop,
    this.marketName,
    this.onTap,
  });

  final ShopItem shop;
  final String? marketName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          child: AppCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: shop.imageUrl != null && shop.imageUrl!.isNotEmpty
                  ? Image.network(
                      shop.imageUrl!,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _imagePlaceholder(),
                    )
                  : _imagePlaceholder(),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    shop.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    shop.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
                const Icon(Icons.chevron_right, color: AppColors.textLight),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          colors: [
            AppColors.primarySoft.withValues(alpha: 0.6),
            AppColors.bgMid.withValues(alpha: 0.8),
          ],
        ),
      ),
      child: const Icon(Icons.storefront, color: AppColors.teal, size: 28),
    );
  }
}
