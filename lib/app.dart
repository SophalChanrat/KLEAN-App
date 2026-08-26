import 'package:flutter/material.dart';
import 'package:klean_app/router/router.dart';
import 'package:klean_app/ui/screens/favourite/viewmodel/favourite_viewmodel.dart';
import 'package:klean_app/ui/screens/restaurant_list/viewmodels/restaurant_list_viewmodel.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:provider/provider.dart';

/// The application widget.
///
/// Split out of `main()` so the tree is a widget rather than an expression
/// built inline in `runApp`. That keeps bootstrap (Firebase, dotenv, error
/// handlers) separate from composition, and is what makes the app
/// constructible from a test once the Firebase harness exists.
///
/// Only genuinely app-wide state belongs in this provider list. Screen-scoped
/// view models are provided at their own route.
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
