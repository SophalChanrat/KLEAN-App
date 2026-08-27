import 'package:flutter/material.dart';
import 'package:klean_app/router/router.dart';
import 'package:klean_app/ui/screens/favourite/viewmodel/favourite_viewmodel.dart';
import 'package:klean_app/ui/screens/restaurant_list/viewmodels/restaurant_list_viewmodel.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:provider/provider.dart';


class KleanApp extends StatelessWidget {
  const KleanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RestaurantListViewModel()),
        ChangeNotifierProvider(create: (_) => FavouriteViewModel()),
      ],
      child: MaterialApp.router(
        theme: kleanTheme,
        routerConfig: router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
