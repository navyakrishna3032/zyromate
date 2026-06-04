import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zyromate/core/constants/app_constants.dart';
import 'package:zyromate/core/utils/validators.dart';
import 'package:zyromate/presentation/providers/auth_provider.dart';
import 'package:zyromate/presentation/screens/auth/register_screen.dart';
import 'package:zyromate/presentation/widgets/common_widgets.dart';
import 'package:zyromate/presentation/widgets/responsive_screen.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mobileController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _mobileController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.login(
      mobileNumber: _mobileController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? 'Login failed'),
          backgroundColor: AppColors.rejected,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScreen(
      backgroundColor: AppColors.white,
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          return LoadingOverlay(
            isLoading: authProvider.isLoading,
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 80),
                    _buildLogo(),
                    const SizedBox(height: 60),
                    AppTextField(
                      placeholder: 'Mobile Number',
                      controller: _mobileController,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      validator: Validators.mobileNumber,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      placeholder: 'Password',
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      validator: Validators.password,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.textSecondary,
                        ),
                        onPressed: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      label: 'Login',
                      onPressed: _handleLogin,
                      backgroundColor: Colors.grey[500],
                    ),
                    const SizedBox(height: 12),
                    AppButton(
                      label: 'Create Account',
                      isOutlined: true,
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const RegisterScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 60),
                    Text(
                      'Powered by Mediezy',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLogo() {
    return RichText(
      text: const TextSpan(
        style: TextStyle(
          fontFamily: 'sans-serif',
          fontWeight: FontWeight.w900,
          fontSize: 42,
          letterSpacing: -1,
        ),
        children: [
          TextSpan(text: 'zy', style: TextStyle(color: AppColors.primary)),
          TextSpan(text: 'ro', style: TextStyle(color: AppColors.primary)),
          TextSpan(text: 'm', style: TextStyle(color: AppColors.primary)),
          TextSpan(text: 'ate', style: TextStyle(color: AppColors.primary)),
        ],
      ),
    );
  }
}