import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> with TickerProviderStateMixin {
  late AnimationController _buttonController;
  late AnimationController _containerController;
  late AnimationController _logoController;
  
  late Animation<double> _buttonScaleAnimation;
  late Animation<double> _logoOpacityAnimation;
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _containerHeightAnimation;
  late Animation<Offset> _containerSlideAnimation;

  double _initialContainerHeight = 400;
  bool _animationStarted = false;
  bool _isExiting = false;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _checkLoginStatus();
    
    // Start entrance animation after a short delay
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startEntranceAnimation();
    });
  }

  void _setupAnimations() {
    // Button press animation
    _buttonController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    // Container movement animation
    _containerController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Logo fade animation
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Button scale animation
    _buttonScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.92,
    ).animate(CurvedAnimation(
      parent: _buttonController,
      curve: Curves.easeInOut,
    ));

    // Logo animations
    _logoOpacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    ));

    _logoScaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
    ));

    // Container animations
    _containerHeightAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _containerController,
      curve: const Interval(0.0, 0.7, curve: Curves.elasticOut),
    ));

    _containerSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _containerController,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic),
    ));
  }

  void _startEntranceAnimation() async {
    if (!mounted) return;
    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted) _logoController.forward();
    await Future.delayed(const Duration(milliseconds: 200));
    if (mounted) _containerController.forward();
  }

  void _goToDashboardAsGuest(BuildContext context) async {
    if (_animationStarted || _isExiting || !mounted) return;
    
    setState(() {
      _animationStarted = true;
      _isExiting = true;
    });

    // Button press animation
    await _buttonController.forward();
    if (mounted) _buttonController.reverse();

    // Start exit animations with smooth transitions
    if (mounted) {
      await _logoController.reverse();
    }
    
    if (mounted) {
      await _containerController.reverse();
    }

    // Save preferences and navigate
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('role');
      await prefs.remove('token');
      await prefs.setBool('isGuest', true);

      if (mounted && context.mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false);
      }
    } catch (e) {
      // Handle error gracefully
      if (mounted) {
        setState(() {
          _animationStarted = false;
          _isExiting = false;
        });
      }
    }
  }

  Future<void> _checkLoginStatus() async {
    if (!mounted) return;
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final role = prefs.getString('role');
      final isGuest = prefs.getBool('isGuest') ?? false;

      if (token != null && role != null && !isGuest && mounted && context.mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false);
      }
    } catch (e) {
      // Handle error gracefully
    }
  }

  double _clampOpacity(double value) {
    return value.clamp(0.0, 1.0);
  }

  @override
  void dispose() {
    _buttonController.dispose();
    _containerController.dispose();
    _logoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.fromARGB(255, 220, 132, 1),
                  Color.fromRGBO(255, 87, 34, 1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // Logo with smooth fade and scale animation
          Align(
            alignment: const Alignment(0, -0.7),
            child: AnimatedBuilder(
              animation: _logoController,
              builder: (context, child) {
                return Transform.scale(
                  scale: _logoScaleAnimation.value,
                  child: Opacity(
                    opacity: _clampOpacity(_logoOpacityAnimation.value),
                    child: Image.asset(
                      'assets/welcome_logo.png',
                      width: size.width * 0.8,
                    ),
                  ),
                );
              },
            ),
          ),

          // Container with smooth slide and height animation
          AnimatedBuilder(
            animation: _containerController,
            builder: (context, child) {
              final heightValue = _clampOpacity(_containerHeightAnimation.value);
              return Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: _initialContainerHeight * heightValue,
                child: SlideTransition(
                  position: _containerSlideAnimation,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 240, 240, 240).withOpacity(0.98),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26.withOpacity(0.1 * heightValue),
                          blurRadius: 12,
                          offset: const Offset(0, -5),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      child: Opacity(
                        opacity: _clampOpacity(heightValue),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(Icons.hotel_class_rounded, size: 48, color: Colors.orange.shade700),
                            const SizedBox(height: 16),

                            // Title
                            AnimatedBuilder(
                              animation: _containerController,
                              builder: (context, child) {
                                final value = _clampOpacity(_containerHeightAnimation.value);
                                return Transform.translate(
                                  offset: Offset(0, 32 * (1 - value)),
                                  child: Opacity(
                                    opacity: value,
                                    child: Text(
                                      "Selamat Datang",
                                      style: GoogleFonts.poppins(
                                        fontSize: 32,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.black87,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 6),

                            // Subtitle branding
                            AnimatedBuilder(
                              animation: _containerController,
                              builder: (context, child) {
                                final value = _clampOpacity(_containerHeightAnimation.value);
                                return Opacity(
                                  opacity: value,
                                  child: Text(
                                    "di Deep Sleep Hotel",
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey.shade600,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                );
                              },
                            ),

                            // Divider elegan
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Container(
                                height: 4,
                                width: 80,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.orange.shade300,
                                      Colors.deepOrange.shade600,
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            // Deskripsi
                            AnimatedBuilder(
                              animation: _containerController,
                              builder: (context, child) {
                                final value = _clampOpacity(_containerHeightAnimation.value);
                                final delayedValue = _clampOpacity((value - 0.2).clamp(0.0, 1.0) / 0.8);
                                return Transform.translate(
                                  offset: Offset(0, 20 * (1 - delayedValue)),
                                  child: Opacity(
                                    opacity: delayedValue,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      child: Text(
                                        "Deep Sleep, tempat kenyamanan dimulai Masuk atau lanjut sebagai tamu.",
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.poppins(
                                          fontSize: 13.5,
                                          color: Colors.grey.shade700,
                                          height: 1.2,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 36),

                            // Tombol masuk
                            AnimatedBuilder(
                              animation: Listenable.merge([_containerController, _buttonController]),
                              builder: (context, child) {
                                final value = _clampOpacity(_containerHeightAnimation.value);
                                final buttonDelayedValue = _clampOpacity((value - 0.4).clamp(0.0, 1.0) / 0.6);
                                return Transform.translate(
                                  offset: Offset(0, 14 * (1 - buttonDelayedValue)),
                                  child: Opacity(
                                    opacity: buttonDelayedValue,
                                    child: Transform.scale(
                                      scale: _buttonScaleAnimation.value,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(15),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.07 * buttonDelayedValue),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: ElevatedButton.icon(
                                          icon: const Icon(Icons.arrow_forward_ios, size: 16),
                                          onPressed: _isExiting ? null : () => _goToDashboardAsGuest(context),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.black,
                                            foregroundColor: Colors.white,
                                            minimumSize: const Size(double.infinity, 48),
                                            elevation: 0,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(15),
                                            ),
                                          ),
                                          label: Text(
                                            "Tamu Saja Dulu",
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w500,
                                              fontSize: 15,
                                              letterSpacing: 0.3,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 16),

                            // Info tambahan
                            AnimatedBuilder(
                              animation: _containerController,
                              builder: (context, child) {
                                final value = _clampOpacity(_containerHeightAnimation.value);
                                final infoDelay = _clampOpacity((value - 0.6).clamp(0.0, 1.0) / 0.4);
                                return Opacity(
                                  opacity: infoDelay,
                                  child: Text(
                                    "Anda bisa login kapan saja nanti.",
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: const Color.fromARGB(255, 137, 137, 137),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}