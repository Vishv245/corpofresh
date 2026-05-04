import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  
  int _step = 0; // 0: Email, 1: OTP & Password
  bool _isLoading = false;
  String _generatedOTP = "";

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSendOTP() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    // Simulate sending OTP
    await Future.delayed(const Duration(seconds: 1));
    _generatedOTP = (100000 + (DateTime.now().millisecondsSinceEpoch % 900000)).toString();
    
    setState(() {
      _isLoading = false;
      _step = 1;
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('SIMULATED OTP: $_generatedOTP (Check your email)'),
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 10),
      ),
    );
  }

  void _handleResetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    if (_otpController.text != _generatedOTP) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid OTP'), backgroundColor: AppColors.error),
      );
      return;
    }

    setState(() => _isLoading = true);
    // Simulate password reset
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isLoading = false);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Password reset successfully!'), backgroundColor: AppColors.success),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset Password')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDim.page),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 32),
                Text(_step == 0 ? 'Forgot Password?' : 'Enter OTP', style: AppText.displayLarge),
                const SizedBox(height: 12),
                Text(
                  _step == 0 
                    ? "Enter your email address and we'll send you an OTP to reset your password."
                    : "An OTP has been sent to ${_emailController.text}. Enter it below with your new password.",
                  style: AppText.bodyMedium,
                ),
                const SizedBox(height: 40),
                
                if (_step == 0) ...[
                  Text('Email Address', style: AppText.labelLarge),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'user@example.com',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Please enter email';
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v)) return 'Invalid email';
                      return null;
                    },
                  ),
                ] else ...[
                  Text('6-Digit OTP', style: AppText.labelLarge),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: const InputDecoration(
                      hintText: '123456',
                      prefixIcon: Icon(Icons.lock_clock_outlined),
                    ),
                    validator: (v) => v!.length != 6 ? 'Enter 6 digits' : null,
                  ),
                  const SizedBox(height: 20),
                  Text('New Password', style: AppText.labelLarge),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      hintText: 'Min 6 characters',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    validator: (v) => v!.length < 6 ? 'Password too short' : null,
                  ),
                ],
                
                const SizedBox(height: 40),
                ElevatedButton(
                  onPressed: _isLoading ? null : (_step == 0 ? _handleSendOTP : _handleResetPassword),
                  child: _isLoading 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(_step == 0 ? 'SEND OTP' : 'RESET PASSWORD'),
                ),
                if (_step == 1)
                  Center(
                    child: TextButton(
                      onPressed: () => setState(() => _step = 0),
                      child: Text('Change Email', style: AppText.labelLarge.copyWith(color: AppColors.primary)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
