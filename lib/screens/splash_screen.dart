import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppTheme.bgSecondary,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.accentCyan, width: 2),
                boxShadow: [
                  BoxShadow(color: AppTheme.accentCyan.withOpacity(0.2), blurRadius: 20),
                ],
              ),
              child: const Icon(Icons.code, color: AppTheme.accentCyan, size: 50),
            ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack).rotate(delay: 200.ms),
            const SizedBox(height: 24),
            const Text(
              'SiddhaMux',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),
            const SizedBox(height: 8),
            Text(
              'Professional Development Environment',
              style: TextStyle(
                color: AppTheme.accentCyan.withOpacity(0.7),
                fontSize: 12,
                letterSpacing: 1.5,
              ),
            ).animate().fadeIn(delay: 800.ms),
            const SizedBox(height: 48),
            const SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(strokeWidth: 2),
            ).animate().fadeIn(delay: 1200.ms),
          ],
        ),
      ),
    );
  }
}
