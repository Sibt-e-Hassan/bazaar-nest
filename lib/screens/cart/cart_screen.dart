import 'package:flutter/material.dart';
import 'package:shop_pandaa/app.dart';
import 'package:shop_pandaa/data/models.dart';
import 'package:shop_pandaa/services/cart_service.dart';
import 'package:shop_pandaa/theme/app_colors.dart';
import 'package:shop_pandaa/theme/app_theme.dart';
import 'package:shop_pandaa/widgets/cart_scope.dart';
import 'package:shop_pandaa/widgets/primary_button.dart';
import 'package:shop_pandaa/widgets/product_network_image.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _isSubmitting = false;

  Future<void> _submitInquiry(CartService cart) async {
    setState(() => _isSubmitting = true);
    try {
      final orderId = await cart.submitInquiry();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Inquiry sent successfully (#${orderId.substring(0, 6)}).')),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('StateError: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartScope.of(context);

    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) {
        final items = cart.items;
        final isBusy = _isSubmitting || cart.isSubmitting;

        return SafeArea(
          child: items.isEmpty
              ? const _EmptyCart()
              : ListView(
                  padding: const EdgeInsets.all(AppTheme.spacingLg),
                  children: [
                    Text('Cart', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(
                      'Saved products ready for a non-binding shop inquiry',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    ...items.map(
                      (line) => _CartLineTile(
                        line: line,
                        onRemove: () => cart.removeItem(line.productId),
                        onOpenProduct: () => Navigator.of(context).pushNamed(
                          ShoppandaApp.productRoute,
                          arguments: line.productId,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${cart.itemCount} items · ${CartService.formatOrderTotal(items)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      label: 'Send inquiry',
                      isLoading: isBusy,
                      onPressed: isBusy ? () {} : () => _submitInquiry(cart),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Inquiries are non-binding. Shops will follow up outside the app.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _CartLineTile extends StatelessWidget {
  const _CartLineTile({
    required this.line,
    required this.onRemove,
    required this.onOpenProduct,
  });

  final CartLineItem line;
  final VoidCallback onRemove;
  final VoidCallback onOpenProduct;

  @override
  Widget build(BuildContext context) {
    final product = line.product;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onOpenProduct,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 72,
                height: 72,
                child: ProductNetworkImage(
                  imageUrl: product.imageUrl,
                  borderRadius: BorderRadius.circular(12),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: onOpenProduct,
                  child: Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${product.shopName} · ${product.priceLabel}${line.quantity > 1 ? ' · Qty ${line.quantity}' : ''}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Remove'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.55,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.shopping_cart_outlined, size: 56, color: AppColors.textLight),
            const SizedBox(height: 16),
            Text('Your cart is empty', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Browse products and tap Add to cart to build an inquiry.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
