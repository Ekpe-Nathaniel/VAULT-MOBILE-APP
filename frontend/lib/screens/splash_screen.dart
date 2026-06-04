import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../features/auth/providers/auth_provider.dart';
import 'welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoAnimationController;
  late final AnimationController _textAnimationController;
  late final Animation<double> _logoFadeAnimation;
  late final Animation<double> _textFadeAnimation;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _configureFullscreen();
    _initializeAnimations();
    _initializeAuth();
  }

  void _configureFullscreen() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  void _initializeAnimations() {
    _logoAnimationController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    _logoFadeAnimation = CurvedAnimation(
      parent: _logoAnimationController,
      curve: Curves.easeIn,
    );

    _textAnimationController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    _textFadeAnimation = CurvedAnimation(
      parent: _textAnimationController,
      curve: Curves.easeIn,
    );

    _logoAnimationController.forward();
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) {
        _textAnimationController.forward();
      }
    });
  }

  Future<void> _initializeAuth() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    _navigationTimer = Timer(const Duration(seconds: 3), () async {
      if (!mounted) return;

      await authProvider.initialize();

      if (!mounted) return;

      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

      if (authProvider.status == AuthStatus.authenticated) {
        Navigator.of(
          context,
        ).pushReplacement(_buildFadeRoute(const _HomeScreen()));
      } else {
        Navigator.of(
          context,
        ).pushReplacement(_buildFadeRoute(const WelcomeScreen()));
      }
    });
  }

  Route _buildFadeRoute(Widget child) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionDuration: const Duration(milliseconds: 450),
      transitionsBuilder: (context, animation, secondaryAnimation, widget) {
        return FadeTransition(opacity: animation, child: widget);
      },
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _logoAnimationController.dispose();
    _textAnimationController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color vaultBlue = Color(0xFF1E3A5F);
    const double baseLogoSize = 140;
    final screenWidth = MediaQuery.of(context).size.width;
    final double logoSize = min(baseLogoSize * 3.5, screenWidth * 0.72);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeTransition(
                opacity: _logoFadeAnimation,
                child: SvgPicture.asset(
                  'assets/icons/vault_logo.svg',
                  width: logoSize,
                  height: logoSize,
                  colorFilter: const ColorFilter.mode(
                    vaultBlue,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              FadeTransition(
                opacity: _textFadeAnimation,
                child: Text(
                  'VAULT',
                  style: const TextStyle(
                    fontFamily: 'HoboBT',
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2.0,
                    color: vaultBlue,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeScreen extends StatelessWidget {
  const _HomeScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('VAULT'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: Center(
        child: Consumer<AuthProvider>(
          builder: (context, auth, _) {
            if (auth.user == null) {
              return const CircularProgressIndicator();
            }
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle, size: 80, color: Colors.green),
                const SizedBox(height: 24),
                Text(
                  'Welcome, ${auth.user!.fullName ?? auth.user!.username}!',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  auth.user!.email,
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
