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

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _formKey = GlobalKey<FormState>();

  // Если имя уже сохранено, подставляем его в поле
  final _nameController = TextEditingController(
    text: LocalStorage.userName.value == 'Guest User'
        ? ''
        : LocalStorage.userName.value,
  );
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _acceptTerms = false;
  String _selectedRole = 'Student';

  void _register() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept the Terms and Conditions.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    debugPrint('Full Name: ${_nameController.text.trim()}');
    debugPrint('Email: ${_emailController.text.trim()}');
    debugPrint('Role: $_selectedRole');
    debugPrint('Terms accepted: $_acceptTerms');

    LocalStorage.saveUserName(_nameController.text.trim());

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomePage()),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Registration'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.account_circle,
                  size: 80,
                  color: Colors.deepPurple,
                ),
                const SizedBox(height: 16),

                const Text(
                  'Create Your Account',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),

                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    hintText: 'Enter your full name',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your full name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    hintText: 'name@narxoz.kz',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your email';
                    }

                    final email = value.trim();

                    if (!email.contains('@') ||
                        !email.contains('.') ||
                        email.startsWith('@') ||
                        email.endsWith('.') ||
                        email.indexOf('@') > email.lastIndexOf('.')) {
                      return 'Please enter a valid email';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    hintText: 'At least 6 characters',
                    prefixIcon: Icon(Icons.lock),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }

                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirm Password',
                    hintText: 'Repeat your password',
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please confirm your password';
                    }

                    if (value != _passwordController.text) {
                      return 'Passwords do not match';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  initialValue: _selectedRole,
                  decoration: const InputDecoration(
                    labelText: 'User Role',
                    prefixIcon: Icon(Icons.work),
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Student', child: Text('Student')),
                    DropdownMenuItem(value: 'Teacher', child: Text('Teacher')),
                    DropdownMenuItem(
                      value: 'Developer',
                      child: Text('Developer'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedRole = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),

                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text('I accept the Terms and Conditions'),
                  value: _acceptTerms,
                  onChanged: (value) {
                    setState(() {
                      _acceptTerms = value ?? false;
                    });
                  },
                ),
                const SizedBox(height: 20),

                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text(
                      'Register',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
