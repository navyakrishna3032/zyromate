import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zyromate/core/constants/app_constants.dart';
import 'package:zyromate/presentation/providers/auth_provider.dart';
import 'package:zyromate/presentation/widgets/responsive_screen.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
  
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;

    final authProvider = context.read<AuthProvider>();
    final isLoggedIn = await authProvider.checkSession();

    if (!mounted) return;

    if (isLoggedIn) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScreen(
      backgroundColor: AppColors.white,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
        
            RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontFamily: 'sans-serif',
                  fontWeight: FontWeight.w900,
                  fontSize: 48,
                  letterSpacing: -1,
                  color: AppColors.primary,
                ),
                children: [
                  TextSpan(text: 'zyro'),
                  TextSpan(text: 'mate'),
                ],
              ),
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(
              color: AppColors.primary,
              strokeWidth: 2,
            ),
          ],
        ),
      ),
    );
  }
}
