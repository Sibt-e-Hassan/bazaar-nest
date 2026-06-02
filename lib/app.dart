import 'package:flutter/material.dart';
import 'package:shop_pandaa/screens/auth/create_account_screen.dart';
import 'package:shop_pandaa/screens/auth/sign_in_screen.dart';
import 'package:shop_pandaa/screens/product/product_detail_screen.dart';
import 'package:shop_pandaa/screens/shell/main_shell.dart';
import 'package:shop_pandaa/theme/app_theme.dart';

class ShoppandaApp extends StatelessWidget {
  const ShoppandaApp({super.key});

  static const signInRoute = '/';
  static const createAccountRoute = '/create-account';
  static const mainRoute = '/main';
  static const productRoute = '/product';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shop Panda',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: signInRoute,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case signInRoute:
            return MaterialPageRoute(builder: (_) => const SignInScreen());
          case createAccountRoute:
            return MaterialPageRoute(builder: (_) => const CreateAccountScreen());
          case mainRoute:
            return MaterialPageRoute(builder: (_) => const MainShell());
          case productRoute:
            final id = settings.arguments as String?;
            return MaterialPageRoute(
              builder: (_) => ProductDetailScreen(productId: id ?? ''),
            );
          default:
            return MaterialPageRoute(builder: (_) => const SignInScreen());
        }
      },
    );
  }
}
