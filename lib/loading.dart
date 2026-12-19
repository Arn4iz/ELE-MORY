import 'package:flutter/material.dart';

import 'login.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 2700),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              Navigator.of(context).pushReplacement(
                PageRouteBuilder<void>(
                  pageBuilder: (_, _, _) => const LoginScreen(),
                  transitionDuration: const Duration(milliseconds: 450),
                  transitionsBuilder: (_, animation, _, child) =>
                      FadeTransition(opacity: animation, child: child),
                ),
              );
            });
          }
        });
    _logoFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.25, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.9, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.4, curve: Curves.easeOutBack),
      ),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020A45),
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/home_screen/Picture10.png',
              fit: BoxFit.cover,
              semanticLabel: 'Futuristic science laboratory',
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x88000650),
                    Color(0x66000972),
                    Color(0xCC010747),
                  ],
                ),
              ),
            ),
            SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: 660,
                  height: 450,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 210,
                        top: 36,
                        width: 240,
                        height: 240,
                        child: FadeTransition(
                          opacity: _logoFade,
                          child: ScaleTransition(
                            scale: _logoScale,
                            child: Image.asset(
                              'assets/home_screen/Picture1_HD.png',
                              fit: BoxFit.contain,
                              semanticLabel: 'Elemory',
                            ),
                          ),
                        ),
                      ),
                      const Positioned(
                        left: 80,
                        top: 282,
                        width: 500,
                        child: Text(
                          'ENTERING ELEMORY',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 3,
                            shadows: [
                              Shadow(color: Color(0xFF00CFFF), blurRadius: 18),
                              Shadow(color: Color(0xFF0056EF), blurRadius: 8),
                            ],
                          ),
                        ),
                      ),
                      const Positioned(
                        left: 80,
                        top: 316,
                        width: 500,
                        child: Text(
                          'EXPLORE  •  LEARN  •  MASTER',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFBDEEFF),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 145,
                        top: 350,
                        width: 370,
                        height: 18,
                        child: AnimatedBuilder(
                          animation: _controller,
                          builder: (context, _) => Semantics(
                            label: 'Loading Elemory',
                            value: '${(_controller.value * 100).round()}%',
                            child: Container(
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: const Color(0xDD001448),
                                border: Border.all(
                                  color: const Color(0xFF2ADEFF),
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0xFF00CFFF),
                                    blurRadius: 14,
                                  ),
                                ],
                              ),
                              child: Container(
                                width: 362 * _controller.value,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF006CFF),
                                      Color(0xFF00E8FF),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Positioned(
                        left: 80,
                        top: 381,
                        width: 500,
                        child: Text(
                          'Preparing your science lab...',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFE8F7FF),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            shadows: [
                              Shadow(color: Color(0xFF00175D), blurRadius: 6),
                            ],
                          ),
                        ),
                      ),
                    ],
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
