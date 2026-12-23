import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_localization/easy_localization.dart';
import 'login_screen.dart';
import 'start_screen.dart';
import '../services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math' as math;

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeController,
        curve: Curves.easeOut,
      ),
    );

    _fadeController.forward();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Hold splash screen for 3 seconds
    await Future.delayed(const Duration(milliseconds: 3000));
    
    bool autoLoginSuccess = false;
    
    try {
      final isFirst = await AuthService.isFirstRun();
      final hasPass = await AuthService.hasPassword();
      final hasPasscode = await AuthService.hasPasscode();
      final remember = await AuthService.getRememberMe();
      final userId = await AuthService.getUserId();
      
      final biometricSupport = await AuthService.isBiometricAvailable();
      final prefs = await SharedPreferences.getInstance();
      final biometricEnabled = prefs.getBool('biometric_enabled') ?? false;

      if (remember && hasPass && userId != null) {
        if (biometricSupport && biometricEnabled) {
          final authResult = await AuthService.authenticateWithBiometrics();
          if (authResult) {
            autoLoginSuccess = true;
          }
        } else if (!hasPasscode) {
          autoLoginSuccess = true;
        }
      }
    } catch (e) {
      print("Splash initialization error: $e");
      autoLoginSuccess = false;
    }

    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, anim, secAnim) => autoLoginSuccess ? const StartScreen() : const LoginScreen(),
          transitionsBuilder: (context, anim, secAnim, child) => FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(height: 40),
              
              // Center Branding
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Hero(
                    tag: 'app_logo',
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryColor.withOpacity(0.08),
                            blurRadius: 40,
                            offset: const Offset(0, 15),
                          ),
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                        border: Border.all(color: Colors.grey.shade50, width: 2),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: Image.asset(
                          'assets/KhedutHisab.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                  
                  Text(
                    'app_title'.tr().toUpperCase(),
                    style: GoogleFonts.outfit(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textPrimary,
                      letterSpacing: 3,
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  Text(
                    'SECURE ACCOUNTING',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryColor.withOpacity(0.7),
                      letterSpacing: 4,
                    ),
                  ),
                ],
              ),
              
              // Animated Dot Loader & Footer
              Padding(
                padding: const EdgeInsets.only(bottom: 48.0),
                child: Column(
                  children: [
                    // Sleek Bouncing Dot Loader
                    const PremiumDotLoader(),
                    
                    const SizedBox(height: 24),
                    
                    Text(
                      'Authenticating workspace',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade500,
                        letterSpacing: 0.5,
                      ),
                    ),
                    
                    const SizedBox(height: 64),
                    
                    Text(
                      'BY ARCENIX',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.grey.shade300,
                        letterSpacing: 4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Custom Professional Dot Loader Widget
class PremiumDotLoader extends StatefulWidget {
  const PremiumDotLoader({super.key});

  @override
  State<PremiumDotLoader> createState() => _PremiumDotLoaderState();
}

class _PremiumDotLoaderState extends State<PremiumDotLoader> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            // Calculate a sine wave offset for each dot based on its index
            final offset = math.sin((_controller.value * 2 * math.pi) - (index * math.pi / 4));
            
            // Map the sine wave (-1 to 1) to a scale (0.5 to 1.0) and opacity (0.3 to 1.0)
            final scale = 0.75 + (offset * 0.25);
            final opacity = 0.65 + (offset * 0.35);

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6.0),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(opacity),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
