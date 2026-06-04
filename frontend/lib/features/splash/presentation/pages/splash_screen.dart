import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/presentation/widgets/vault_logo_painter.dart';

/// Splash Screen Page
/// Displays the VAULT logo and app name with fade-in animations
/// Automatically navigates to Welcome Screen after 3 seconds
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoAnimationController;
  late AnimationController _textAnimationController;
  late Animation<double> _logoFadeAnimation;
  late Animation<double> _textFadeAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _navigateToWelcome();
  }

  /// Initialize fade-in animations for logo and text
  void _initializeAnimations() {
    // Logo fade-in animation
    _logoAnimationController = AnimationController(
      duration: const Duration(milliseconds: AppConstants.fadeInDurationLogo),
      vsync: this,
    );

    _logoFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoAnimationController, curve: Curves.easeIn),
    );

    // Text fade-in animation (starts after logo)
    _textAnimationController = AnimationController(
      duration: const Duration(milliseconds: AppConstants.fadeInDurationText),
      vsync: this,
    );

    _textFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textAnimationController, curve: Curves.easeIn),
    );

    // Start logo animation immediately
    _logoAnimationController.forward();

    // Start text animation after logo begins (staggered effect)
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _textAnimationController.forward();
      }
    });
  }

  /// Navigate to Welcome Screen after splash display duration
  void _navigateToWelcome() {
    Future.delayed(
      const Duration(milliseconds: AppConstants.splashDisplayDuration),
      () {
        if (mounted) {
          // Use WillPopScope replacement to prevent back navigation
          Navigator.of(context).pushReplacementNamed(AppRoutes.welcome);
        }
      },
    );
  }

  @override
  void dispose() {
    _logoAnimationController.dispose();
    _textAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get screen size for responsive sizing
    final screenWidth = MediaQuery.of(context).size.width;
    final logoSize = screenWidth * 0.30; // 30% of screen width

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Fade-in Logo
            FadeTransition(
              opacity: _logoFadeAnimation,
              child: SizedBox(
                width: logoSize,
                height: logoSize,
                child: SvgPicture.asset(
                  AppAssets.vaultLogo,
                  fit: BoxFit.contain,
                  semanticsLabel: 'VAULT logo',
                  placeholderBuilder: (context) {
                    return CustomPaint(
                      painter: VaultLogoPainter(
                        primaryColor: AppColors.primaryNavy,
                        accentColor: AppColors.backgroundWhite,
                      ),
                      size: Size(logoSize, logoSize),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Fade-in App Name and caption
            FadeTransition(
              opacity: _textFadeAnimation,
              child: Column(
                children: [
                  Text(
                    AppConstants.appName,
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: AppColors.primaryNavy,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.0,
                      fontFamily: 'HoboBT',
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Secure steganography for your data',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
