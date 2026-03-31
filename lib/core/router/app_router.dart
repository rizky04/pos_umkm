import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/product/presentation/pages/category_list_page.dart';
import '../../features/product/presentation/pages/product_list_page.dart';
import '../../features/product/presentation/pages/product_form_page.dart';
import '../../features/product/data/models/product_model.dart';
import '../../features/transaction/presentation/pages/checkout_page.dart';
import '../../features/settings/presentation/pages/printer_settings_page.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const DashboardPage(),
      ),
      GoRoute(
        path: '/categories',
        builder: (context, state) => const CategoryListPage(),
      ),
      GoRoute(
        path: '/products',
        builder: (context, state) => const ProductListPage(),
      ),
      GoRoute(
        path: '/products/form',
        builder: (context, state) {
          final product = state.extra as ProductModel?;
          return ProductFormPage(existingProduct: product);
        },
      ),
      GoRoute(
        path: '/checkout',
        builder: (context, state) => const CheckoutPage(),
      ),
      GoRoute(
        path: '/settings/printer',
        builder: (context, state) => const PrinterSettingsPage(),
      ),
    ],
  );
}
