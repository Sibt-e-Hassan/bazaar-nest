import 'package:flutter/material.dart';
import 'package:shop_pandaa/app.dart';
import 'package:shop_pandaa/data/mock_data.dart';
import 'package:shop_pandaa/theme/app_colors.dart';
import 'package:shop_pandaa/theme/app_theme.dart';
import 'package:shop_pandaa/widgets/app_card.dart';
import 'package:shop_pandaa/widgets/filter_chip.dart';
import 'package:shop_pandaa/widgets/gradient_scaffold.dart';
import 'package:shop_pandaa/widgets/product_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _scope = MockData.scopeFilters.first;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final hasQuery = _query.trim().isNotEmpty;

    return GradientScaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {},
        ),
        title: const Text('Search'),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () => setState(() {
              _scope = MockData.scopeFilters.first;
              _query = '';
            }),
            child: Text('Clear filters', style: AppTheme.link.copyWith(fontSize: 13)),
          ),
        ],
      ),
      floatingActionButton: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.buttonGradient,
          boxShadow: [
            BoxShadow(
              color: AppColors.navy.withValues(alpha: 0.28),
              blurRadius: 28,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () {},
            child: const Icon(Icons.manage_search, color: Colors.white),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTheme.spacingLg,
          0,
          AppTheme.spacingLg,
          100,
        ),
        children: [
          _SearchBar(
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 10),
          Text(
            '0 shops · 0 products indexed',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Filters', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 14),
                Text(
                  'Scope',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                FilterChipRow(
                  options: MockData.scopeFilters,
                  selected: _scope,
                  onSelected: (s) => setState(() => _scope = s),
                ),
                const SizedBox(height: 8),
                _dropdown('Country', 'All countries'),
                _dropdown('Market', 'All markets'),
                _dropdown('Shop category', 'All categories'),
                const SizedBox(height: 8),
                Text(
                  'Price (products)',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _priceField('Min')),
                    const SizedBox(width: 10),
                    Expanded(child: _priceField('Max')),
                  ],
                ),
              ],
            ),
          ),
          if (!hasQuery) ...[
            const SizedBox(height: 32),
            _EmptySearch(),
          ] else ...[
            const SizedBox(height: 24),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.52,
              ),
              itemCount: MockData.products.length,
              itemBuilder: (context, i) {
                final p = MockData.products[i];
                return ProductCard(
                  product: p,
                  onTap: () => Navigator.of(context).pushNamed(
                    ShoppandaApp.productRoute,
                    arguments: p.id,
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _dropdown(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderInput),
            ),
            child: Row(
              children: [
                Expanded(child: Text(value, style: const TextStyle(fontSize: 15))),
                const Icon(Icons.keyboard_arrow_down, color: AppColors.textLight),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceField(String hint) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderInput),
      ),
      child: Row(
        children: [
          const Icon(Icons.payments_outlined, size: 20, color: AppColors.textLight),
          const SizedBox(width: 12),
          Text(hint, style: const TextStyle(color: AppColors.textLight, fontSize: 14)),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.borderInput.withValues(alpha: 0.6)),
        boxShadow: AppColors.cardShadow,
      ),
      child: TextField(
        onChanged: onChanged,
        decoration: const InputDecoration(
          hintText: 'Search by shop or product name,...',
          border: InputBorder.none,
          icon: Icon(Icons.search, color: AppColors.textLight),
        ),
      ),
    );
  }
}

class _EmptySearch extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: AppColors.primarySoft.withValues(alpha: 0.5),
            shape: BoxShape.circle,
            boxShadow: AppColors.cardShadow,
          ),
          child: const Icon(Icons.manage_search, size: 36, color: AppColors.teal),
        ),
        const SizedBox(height: 20),
        Text('Search or filter', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 18)),
        const SizedBox(height: 8),
        Text(
          'Type keywords above and/or set filters to find shops and products that match what you need.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
