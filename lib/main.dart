import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'blocs/auth_cubit.dart';
import 'blocs/cart_bloc.dart';

import 'providers/cart_provider.dart';

import 'screens/home_page.dart';
import 'screens/recipe_detail_page.dart';

import 'services/local_storage.dart';
import 'services/secure_session.dart';
import 'services/deep_links.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final links = AppLinks();

  await LocalStorage.init();
  await SecureSession.init();

  runApp(MyApp(links: links));
}

class MyApp extends StatefulWidget {
  final AppLinks? links;

  const MyApp({super.key, this.links});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  StreamSubscription<Uri>? _subscription;

  Uri? _lastLink;
  DateTime? _lastLinkTime;

  @override
  void initState() {
    super.initState();

    final links = widget.links;

    if (links != null) {
      _subscription = links.uriLinkStream.listen(
        _handleLink,

        onError: (Object error) {
          debugPrint('Deep link error: $error');
        },
      );

      _readInitialLink(links);
    }
  }

  Future<void> _readInitialLink(AppLinks links) async {
    try {
      final uri = await links.getInitialLink();

      if (uri != null) {
        _handleLink(uri);
      }
    } catch (_) {}
  }

  void _handleLink(Uri uri) {
    if (!mounted) return;

    final now = DateTime.now();

    if (_lastLink == uri &&
        _lastLinkTime != null &&
        now.difference(_lastLinkTime!).inSeconds < 3) {
      return;
    }

    _lastLink = uri;
    _lastLinkTime = now;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _openLink(uri);
    });

    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _openLink(Uri uri) async {
    final recipe = await DeepLinks.resolve(uri);

    if (!mounted) return;

    if (recipe == null) {
      _messengerKey.currentState?.showSnackBar(
        const SnackBar(content: Text('Блюдо не найдено')),
      );

      return;
    }

    final navigator = _navigatorKey.currentState;

    if (navigator == null) return;

    navigator.popUntil((route) => route.isFirst);

    navigator.push(
      MaterialPageRoute(builder: (_) => RecipeDetailPage(recipe: recipe)),
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();

    super.dispose();
  }

  ThemeData _theme(Brightness brightness) {
    return ThemeData(
      useMaterial3: true,

      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF176947),

        brightness: brightness,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()),

        BlocProvider(create: (_) => CartBloc()),
      ],

      child: ChangeNotifierProvider(
        create: (_) => CartProvider(),

        child: ValueListenableBuilder<bool>(
          valueListenable: LocalStorage.isDark,

          builder: (context, isDark, child) {
            return MaterialApp(
              title: 'FoodGo',

              navigatorKey: _navigatorKey,

              scaffoldMessengerKey: _messengerKey,

              debugShowCheckedModeBanner: false,

              theme: _theme(Brightness.light),

              darkTheme: _theme(Brightness.dark),

              themeMode: isDark ? ThemeMode.dark : ThemeMode.light,

              home: const HomePage(),
            );
          },
        ),
      ),
    );
  }
}
