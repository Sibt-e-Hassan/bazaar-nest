import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:bazaarnest/screens/auth/create_account_screen.dart';
import 'package:bazaarnest/screens/auth/forgot_password_screen.dart';
import 'package:bazaarnest/screens/auth/sign_in_screen.dart';
import 'package:bazaarnest/screens/market/market_detail_screen.dart';
import 'package:bazaarnest/screens/shop/shop_detail_screen.dart';
import 'package:bazaarnest/screens/orders/orders_screen.dart';
import 'package:bazaarnest/screens/product/product_detail_screen.dart';
import 'package:bazaarnest/screens/shell/main_shell.dart';
import 'package:bazaarnest/theme/app_theme.dart';
import 'package:bazaarnest/widgets/auth_gate.dart';
import 'package:bazaarnest/widgets/cart_scope.dart';

class BazaarNestApp extends StatelessWidget {
  const BazaarNestApp({super.key});

  static const signInRoute = '/';
  static const createAccountRoute = '/create-account';
  static const forgotPasswordRoute = '/forgot-password';
  static const mainRoute = '/main';
  static const productRoute = '/product';
  static const marketDetailRoute = '/market';
  static const shopDetailRoute = '/shop';
  static const ordersRoute = '/orders';

  @override
  Widget build(BuildContext context) {
    return CartScope(
      child: MaterialApp(
      title: 'BazaarNest',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AuthGate(),
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case signInRoute:
            return MaterialPageRoute(builder: (_) => const SignInScreen());
          case createAccountRoute:
            return MaterialPageRoute(builder: (_) => const CreateAccountScreen());
          case forgotPasswordRoute:
            final initialEmail = settings.arguments as String? ?? '';
            return MaterialPageRoute(
              builder: (_) => ForgotPasswordScreen(initialEmail: initialEmail),
            );
          case mainRoute:
            if (FirebaseAuth.instance.currentUser != null) {
              return MaterialPageRoute(builder: (_) => const MainShell());
            }
            return MaterialPageRoute(builder: (_) => const SignInScreen());
          case productRoute:
            final id = settings.arguments as String?;
            return MaterialPageRoute(
              builder: (_) => ProductDetailScreen(productId: id ?? ''),
            );
          case shopDetailRoute:
            final args = settings.arguments;
            if (args is Map<String, dynamic>) {
              return MaterialPageRoute(
                builder: (_) => ShopDetailScreen(
                  shopId: args['shopId'] as String? ?? '',
                  shopName: args['shopName'] as String? ?? 'Shop',
                  category: args['category'] as String?,
                  marketName: args['marketName'] as String?,
                ),
              );
            }
            return MaterialPageRoute(
              builder: (_) => const ShopDetailScreen(
                shopId: '',
                shopName: 'Shop',
              ),
            );
          case marketDetailRoute:
            final args = settings.arguments;
            if (args is Map<String, dynamic>) {
              return MaterialPageRoute(
                builder: (_) => MarketDetailScreen(
                  marketId: args['marketId'] as String? ?? '',
                  marketName: args['marketName'] as String? ?? 'Market',
                  location: args['location'] as String?,
                ),
              );
            }
            return MaterialPageRoute(
              builder: (_) => const MarketDetailScreen(
                marketId: '',
                marketName: 'Market',
              ),
            );
          case ordersRoute:
            return MaterialPageRoute(builder: (_) => const OrdersScreen());
          default:
            return null;
        }
      },
      ),
    );
  }
}
