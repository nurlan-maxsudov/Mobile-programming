import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/products_cubit.dart';
import 'cubit/categories_cubit.dart';
import 'data/product_cache.dart';
import 'data/product_api.dart';
import 'screens/products_screen.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => ProductApi(),
      dispose: (api) => api.close(),
      child: MaterialApp(
        title: 'Products',
        home: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => ProductsCubit(
                context.read<ProductApi>(),
                cache: PreferencesProductCache(),
              )..load(),
            ),
            BlocProvider(
              create: (context) =>
                  CategoriesCubit(context.read<ProductApi>())..load(),
            ),
          ],
          child: const ProductsScreen(),
        ),
      ),
    );
  }
}
