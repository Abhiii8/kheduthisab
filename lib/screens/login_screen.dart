import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_theme.dart';
import 'start_screen.dart';
import 'forgot_password_screen.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../utils/web_installer_stub.dart' if (dart.library.html) '../utils/web_installer_web.dart' as web_installer;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  bool _isLogin = true;
  bool _isPasscodeMode = false;
  bool _rememberMe = false;
  bool _isBiometricAvailable = false;
  bool _isPasswordVisible = false;
  String? _errorMessage;
  bool _isLoading = true;
  final FocusNode _pinFocusNode = FocusNode();
  final TextEditingController _pinController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeIn);
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutQuart),
    );
    
    _animationController.forward();
    _checkStatus();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _pinFocusNode.dispose();
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _checkStatus() async {
    final isFirst = await AuthService.isFirstRun();
    final hasPass = await AuthService.hasPassword();
    final hasPasscode = await AuthService.hasPasscode();
    final remember = await AuthService.getRememberMe();
    final biometricSupport = await AuthService.isBiometricAvailable();
    final prefs = await SharedPreferences.getInstance();
    final biometricEnabled = prefs.getBool('biometric_enabled') ?? false;

    setState(() {
      _isLogin = !isFirst;
      _isPasscodeMode = hasPasscode;
      _rememberMe = remember;
      _isBiometricAvailable = biometricSupport && biometricEnabled;
      _isLoading = false;
    });

    if (_isBiometricAvailable && (_isPasscodeMode || (_rememberMe && hasPass))) {
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) _authenticateWithBiometrics();
      });
    }
    
    if (_isPasscodeMode) {
      // Auto-focus PIN field
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) _pinFocusNode.requestFocus();
      });
    } else if (_rememberMe && hasPass && !_isBiometricAvailable) {
      // Auto login if remember me is on and no passcode is set
      _navigateToHome();
      return;
    }
  }

  Future<void> _authenticateWithBiometrics() async {
    final authenticated = await AuthService.authenticateWithBiometrics();
    if (authenticated) {
      _navigateToHome();
    }
  }

  Future<void> _navigateToHome() async {
    setState(() => _isLoading = true);
    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const StartScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    }
  }

  void _toggleAuthMode() {
    setState(() {
      _isLogin = !_isLogin;
      _isPasscodeMode = false;
      _errorMessage = null;
    });
    _animationController.reset();
    _animationController.forward();
  }

  Future<void> _handleAuth() async {
    if (_isPasscodeMode) {
      if (_pinController.text.length < 4) {
        setState(() => _errorMessage = 'auth.enter_pin'.tr());
        return;
      }
    } else if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() => _errorMessage = 'common.required'.tr());
      return;
    }

    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });

    try {
      if (_isPasscodeMode) {
        final success = await AuthService.checkPasscode(_pinController.text);
        if (success) {
          _navigateToHome();
        } else {
          _pinController.clear();
          throw 'auth.invalid_passcode'.tr();
        }
      } else if (!_isLogin) {
        // Signup Logic
        if (_passwordController.text != _confirmPasswordController.text) {
          throw 'auth.password_mismatch'.tr();
        }
        final res = await ApiService.signup(
          _emailController.text.split('@').first,
          _emailController.text, 
          _passwordController.text
        );
        if (res['success'] == true) {
          await AuthService.setUserId(int.parse(res['id'].toString()));
          await AuthService.setPassword(_passwordController.text);
          await AuthService.setRememberMe(_rememberMe);
          _navigateToHome();
        } else {
          throw res['error'] ?? 'auth.signup_failed'.tr();
        }
      } else {
        // Login Logic
        final res = await ApiService.login(_emailController.text, _passwordController.text);
        if (res['success'] == true) {
          await AuthService.setUserId(int.parse(res['user']['id'].toString()));
          await AuthService.setPassword(_passwordController.text);
          await AuthService.setRememberMe(_rememberMe);
          _navigateToHome();
        } else {
          throw res['error'] ?? 'auth.invalid_credentials'.tr();
        }
      }
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          Container(
            color: AppTheme.surfaceColor,
          ),
          
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      children: [
                        // Logo
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.asset(
                            'assets/KhedutHisab.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        Text(
                          _isPasscodeMode ? 'auth.enter_passcode_title'.tr() : (_isLogin ? 'auth.welcome_back'.tr() : 'auth.signup'.tr()),
                          style: GoogleFonts.outfit(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _isPasscodeMode ? 'auth.security_required'.tr() : 'auth.signin_continue'.tr(),
                          style: GoogleFonts.outfit(color: Colors.grey.shade600, fontSize: 15),
                        ),
                        const SizedBox(height: 40),

                        // Form Card
                        Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              )
                            ],
                          ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (_isPasscodeMode) ...[
                                    _buildPinEntry(),
                                    const SizedBox(height: 24),
                                    TextButton(
                                      onPressed: () => setState(() => _isPasscodeMode = false),
                                      child: Text(
                                        'auth.forgot_passcode'.tr(),
                                        style: GoogleFonts.outfit(
                                          color: AppTheme.primaryColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ] else ...[
                                    _buildTextField(
                                      controller: _emailController,
                                      hint: 'auth.email_address'.tr(),
                                      icon: Icons.alternate_email_rounded,
                                    ),
                                    const SizedBox(height: 16),
                                    _buildTextField(
                                      controller: _passwordController,
                                      hint: 'auth.password'.tr(),
                                      icon: Icons.lock_outline_rounded,
                                      isPassword: true,
                                    ),
                                    if (!_isLogin) ...[
                                      const SizedBox(height: 16),
                                      _buildTextField(
                                        controller: _confirmPasswordController,
                                        hint: 'auth.confirm_password'.tr(),
                                        icon: Icons.verified_user_outlined,
                                        isPassword: true,
                                      ),
                                    ],
                                    if (_isLogin) ...[
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: TextButton(
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(builder: (context) => const ForgotPasswordScreen()),
                                            );
                                          },
                                          child: Text(
                                            'auth.forgot_password_action'.tr(),
                                            style: GoogleFonts.outfit(
                                              color: AppTheme.primaryColor,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],

                                  if (_errorMessage != null) ...[
                                    const SizedBox(height: 16),
                                    Text(
                                      _errorMessage!,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.outfit(color: Colors.redAccent, fontSize: 13),
                                    ),
                                  ],

                                  const SizedBox(height: 24),
                                  
                                  Row(
                                    children: [
                                      GestureDetector(
                                        onTap: () => setState(() => _rememberMe = !_rememberMe),
                                        child: AnimatedContainer(
                                          duration: const Duration(milliseconds: 300),
                                          width: 44,
                                          height: 22,
                                          padding: const EdgeInsets.all(3),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(100),
                                            color: _rememberMe ? AppTheme.primaryColor : Colors.grey.shade300,
                                          ),
                                          child: AnimatedAlign(
                                            duration: const Duration(milliseconds: 300),
                                            alignment: _rememberMe ? Alignment.centerRight : Alignment.centerLeft,
                                            child: Container(
                                              width: 16,
                                              height: 16,
                                              decoration: const BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text('auth.remember_me'.tr(), style: GoogleFonts.outfit(color: Colors.grey.shade700, fontSize: 13, fontWeight: FontWeight.w500)),
                                      const Spacer(),
                                      if (_isLogin && _isBiometricAvailable)
                                        GestureDetector(
                                          onTap: _authenticateWithBiometrics,
                                          child: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: AppTheme.primaryColor.withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: const Icon(Icons.fingerprint_rounded, color: AppTheme.primaryColor, size: 28),
                                          ),
                                        ),
                                    ],
                                  ),

                                  const SizedBox(height: 32),
                                  _buildPrimaryButton(),
                                  const SizedBox(height: 24),

                                  GestureDetector(
                                    onTap: _toggleAuthMode,
                                    child: Center(
                                      child: RichText(
                                        text: TextSpan(
                                          text: _isLogin ? "auth.no_account".tr() : "auth.have_account".tr(),
                                          style: GoogleFonts.outfit(color: Colors.grey.shade600, fontSize: 14),
                                          children: [
                                            TextSpan(
                                              text: _isLogin ? 'auth.signup'.tr() : 'auth.login'.tr(),
                                              style: GoogleFonts.outfit(color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  
                                  if (kIsWeb) ...[
                                    const SizedBox(height: 32),
                                    Center(
                                      child: GestureDetector(
                                        onTap: () {
                                          try {
                                            web_installer.triggerInstallPrompt();
                                          } catch (e) {
                                            print("Install prompt not supported: $e");
                                          }
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                                          decoration: BoxDecoration(
                                            color: AppTheme.primaryColor,
                                            borderRadius: BorderRadius.circular(30),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFF075A36), // Darker shade of the primary color
                                                offset: const Offset(3, 4),
                                                blurRadius: 0,
                                              ),
                                            ],
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.download_rounded, color: Colors.white, size: 22),
                                              const SizedBox(width: 8),
                                              Text(
                                                "Install App",
                                                style: GoogleFonts.outfit(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 16,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.6),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withOpacity(0.1)),
                      ),
                      child: const CircularProgressIndicator(
                        color: AppTheme.accentColor,
                        strokeWidth: 3,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'auth.securing_data'.tr(),
                      style: GoogleFonts.outfit(color: Colors.white60, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
  }) {
    // We use a FocusNode to handle the glow effect
    return Focus(
      child: Builder(
        builder: (context) {
          final isFocused = Focus.of(context).hasFocus;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isFocused ? AppTheme.primaryColor : Colors.grey.shade200,
                width: isFocused ? 2 : 1,
              ),
            ),
            child: TextField(
              controller: controller,
              obscureText: isPassword && !_isPasswordVisible,
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
                letterSpacing: 0.5,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.transparent,
                hintText: hint,
                hintStyle: GoogleFonts.outfit(
                  fontSize: 15,
                  color: Colors.grey.shade400,
                  fontWeight: FontWeight.w500,
                ),
                prefixIcon: Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isFocused ? AppTheme.primaryColor.withOpacity(0.1) : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Icon(
                    icon,
                    color: isFocused ? AppTheme.primaryColor : Colors.grey.shade500,
                    size: 20,
                  ),
                ),
                suffixIcon: isPassword ? IconButton(
                  icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off, 
                    color: Colors.grey.shade400, size: 20),
                  onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                ) : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          );
        }
      ),
    );
  }

  Widget _buildPrimaryButton() {
    return Column(
      children: [
        GestureDetector(
          onTap: _handleAuth,
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                (_isPasscodeMode ? 'auth.verify_pin'.tr() : (_isLogin ? 'auth.login'.tr() : 'auth.signup'.tr())).toUpperCase(),
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),
        ),
        if (!_isPasscodeMode && _isLogin) ...[
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () async {
              final hasPasscode = await AuthService.hasPasscode();
              if (hasPasscode) {
                setState(() => _isPasscodeMode = true);
              } else {
                setState(() => _errorMessage = 'auth.no_passcode_set'.tr());
              }
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.dialpad_rounded, color: AppTheme.primaryColor, size: 16),
                const SizedBox(width: 8),
                Text(
                  'auth.login_with_passcode'.tr(),
                  style: GoogleFonts.outfit(
                    color: AppTheme.primaryColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPinEntry() {
    return SizedBox(
      height: 65,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Visual PIN Boxes
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (index) {
              bool active = _pinController.text.length > index;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 52,
                height: 65,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: active ? AppTheme.primaryColor.withOpacity(0.1) : Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: active ? AppTheme.primaryColor : Colors.grey.shade200,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: active 
                      ? Container(
                          width: 14, 
                          height: 14, 
                          decoration: const BoxDecoration(
                            color: AppTheme.primaryColor, 
                            shape: BoxShape.circle,
                          ),
                        )
                      : Text(
                          '-',
                          style: TextStyle(color: Colors.grey.shade400, fontSize: 24),
                        ),
                ),
              );
            }),
          ),
          // Hidden TextField spanning the entire area
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: _pinController,
                focusNode: _pinFocusNode,
                keyboardType: TextInputType.number,
                maxLength: 4,
                autofocus: true,
                cursorColor: Colors.transparent,
                style: const TextStyle(color: Colors.transparent),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  counterText: "",
                ),
                onChanged: (v) {
                  setState(() {});
                  if (v.length == 4) _handleAuth();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}