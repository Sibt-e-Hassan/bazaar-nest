import 'package:flutter/material.dart';
import 'package:bazaarnest/app.dart';
import 'package:bazaarnest/screens/account/profile_screen.dart';
import 'package:bazaarnest/widgets/cart_scope.dart';
import 'package:bazaarnest/screens/cart/cart_screen.dart';
import 'package:bazaarnest/screens/home/home_screen.dart';
import 'package:bazaarnest/screens/search/search_screen.dart';
import 'package:bazaarnest/widgets/app_bottom_nav.dart';
import 'package:bazaarnest/widgets/gradient_scaffold.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  bool _openLegal = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      if (args['tab'] is int) {
        _index = args['tab'] as int;
      }
      if (args['legal'] == true) {
        _openLegal = true;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(
            onSearchTap: () => setState(() => _index = 1),
            onProfileTap: () => setState(() => _index = 2),
            onOrdersTap: () => Navigator.of(context).pushNamed(BazaarNestApp.ordersRoute),
          ),
          SearchScreen(onClose: () => setState(() => _index = 0)),
          ProfileScreen(openLegalOnMount: _openLegal),
          const CartScreen(),
        ],
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: CartScope.of(context),
        builder: (context, _) {
          final cart = CartScope.of(context);
          return AppBottomNav(
            currentIndex: _index,
            cartHasBadge: cart.itemCount > 0,
            onTap: (i) => setState(() => _index = i),
          );
        },
      ),
    );
  }
}
