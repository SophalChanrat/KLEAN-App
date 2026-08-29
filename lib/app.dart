import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/core/auth/auth_status.dart';
import 'package:klean_app/router/router.dart';
import 'package:klean_app/ui/screens/favourite/viewmodels/favourite_viewmodel.dart';
import 'package:klean_app/ui/screens/restaurant_list/viewmodels/restaurant_list_viewmodel.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:provider/provider.dart';

class KleanApp extends StatefulWidget {
  const KleanApp({super.key});

  @override
  State<KleanApp> createState() => _KleanAppState();
}

class _KleanAppState extends State<KleanApp> {
  late final AuthStatusNotifier _authStatus;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authStatus = AuthStatusNotifier();
    _router = createRouter(authStatus: _authStatus);
  }

  @override
  void dispose() {
    _router.dispose();
    _authStatus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Exposed so the verification screen can force a recompute after
        // User.reload(); the guard reads it on every navigation.
        ChangeNotifierProvider<AuthStatusNotifier>.value(value: _authStatus),
        ChangeNotifierProvider(create: (_) => RestaurantListViewModel()),
        ChangeNotifierProvider(create: (_) => FavouriteViewModel()),
      ],
      child: MaterialApp.router(
        theme: kleanTheme,
        routerConfig: _router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
