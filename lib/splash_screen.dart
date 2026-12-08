import 'dart:async';
import 'package:flutter/material.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  // =====================================================
  // PREMIUM JEWELLERY COLORS
  // =====================================================

  static const Color ivory = Color(0xFFF8F4EE);
  static const Color softIvory = Color(0xFFF1EAE1);

  static const Color burgundy = Color(0xFF5A1725);
  static const Color darkBurgundy = Color(0xFF3E0D18);

  static const Color champagneGold = Color(0xFFC6A15B);
  static const Color lightGold = Color(0xFFD8BC82);

  static const Color mutedText = Color(0xFF80766D);

  @override
  void initState() {
    super.initState();

    // =====================================================
    // LOGO ANIMATION
    // =====================================================

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.88,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    _controller.forward();

    // =====================================================
    // GO TO LOGIN AFTER 3 SECONDS
    // =====================================================

    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,

      body: SafeArea(
        child: Stack(
          children: [

            // =================================================
            // TOP DECORATIVE LINE
            // =================================================

            Positioned(
              top: 30,
              left: 35,
              right: 35,
              child: Container(
                height: 1,
                color: champagneGold.withValues(alpha: 0.45),
              ),
            ),

            // =================================================
            // BOTTOM DECORATIVE LINE
            // =================================================

            Positioned(
              bottom: 30,
              left: 35,
              right: 35,
              child: Container(
                height: 1,
                color: champagneGold.withValues(alpha: 0.45),
              ),
            ),

            // =================================================
            // MAIN CONTENT
            // =================================================

            Center(
              child: FadeTransition(
                opacity: _fadeAnimation,

                child: ScaleTransition(
                  scale: _scaleAnimation,

                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                    ),

                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 730,
                      ),

                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,

                        children: [

                          // =================================================
                          // BACK DARK CARD
                          // =================================================

                          Positioned(
                            left: -10,
                            right: -10,
                            top: -10,
                            bottom: -10,

                            child: IgnorePointer(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: darkBurgundy,

                                  borderRadius:
                                  BorderRadius.circular(36),

                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                      darkBurgundy.withValues(
                                        alpha: 0.18,
                                      ),
                                      blurRadius: 22,
                                      spreadRadius: 1,
                                      offset: const Offset(0, 7),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // =================================================
                          // MAIN WHITE CARD
                          // =================================================

                          Container(
                            width: double.infinity,

                            padding: const EdgeInsets.fromLTRB(
                              28,
                              42,
                              28,
                              42,
                            ),

                            decoration: BoxDecoration(
                              color: Colors.white,

                              borderRadius:
                              BorderRadius.circular(29),

                              border: Border.all(
                                color:
                                champagneGold.withValues(
                                  alpha: 0.45,
                                ),
                                width: 1,
                              ),

                              boxShadow: [
                                BoxShadow(
                                  color:
                                  darkBurgundy.withValues(
                                    alpha: 0.10,
                                  ),
                                  blurRadius: 30,
                                  offset: const Offset(0, 14),
                                ),

                                BoxShadow(
                                  color:
                                  champagneGold.withValues(
                                    alpha: 0.08,
                                  ),
                                  blurRadius: 20,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),

                            child: Column(
                              mainAxisSize: MainAxisSize.min,

                              children: [

                                // =================================================
                                // ESTABLISHED
                                // =================================================

                                const Text(
                                  'EST. 2024',

                                  style: TextStyle(
                                    color: champagneGold,
                                    fontSize: 10,
                                    fontWeight:
                                    FontWeight.w600,
                                    letterSpacing: 4,
                                  ),
                                ),

                                const SizedBox(height: 25),

                                // =================================================
                                // LOGO
                                // =================================================

                                Image.asset(
                                  'assets/jewells_logo.png',

                                  width: 240,
                                  height: 195,

                                  fit: BoxFit.contain,
                                ),

                                const SizedBox(height: 10),

                                // =================================================
                                // DECORATIVE GOLD LINE
                                // =================================================

                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.center,

                                  children: [

                                    Container(
                                      width: 48,
                                      height: 1,
                                      color: champagneGold,
                                    ),

                                    const Padding(
                                      padding:
                                      EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),

                                      child: Icon(
                                        Icons.diamond_outlined,
                                        color: champagneGold,
                                        size: 13,
                                      ),
                                    ),

                                    Container(
                                      width: 48,
                                      height: 1,
                                      color: champagneGold,
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 18),

                                // =================================================
                                // TAGLINE
                                // =================================================

                                const Text(
                                  'JEWELS MADE WITH LOVE',

                                  textAlign: TextAlign.center,

                                  style: TextStyle(
                                    color: burgundy,
                                    fontSize: 11,
                                    fontWeight:
                                    FontWeight.w500,
                                    letterSpacing: 3,
                                  ),
                                ),

                                const SizedBox(height: 8),

                                // =================================================
                                // SUB TAGLINE
                                // =================================================

                                const Text(
                                  'JUST FOR YOU',

                                  style: TextStyle(
                                    color: mutedText,
                                    fontSize: 9,
                                    letterSpacing: 4,
                                    fontWeight:
                                    FontWeight.w500,
                                  ),
                                ),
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

            // =================================================
            // BOTTOM TEXT
            // =================================================

            Positioned(
              bottom: 48,
              left: 0,
              right: 0,

              child: const Center(
                child: Text(
                  'LUXURY • ELEGANCE • TIMELESS',

                  style: TextStyle(
                    color: champagneGold,
                    fontSize: 8,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}