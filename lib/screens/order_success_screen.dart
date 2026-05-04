import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class OrderSuccessScreen extends StatefulWidget {
  final String paymentId;
  final String orderId;
  final double amount;
  final bool isCod;

  const OrderSuccessScreen({
    super.key,
    required this.paymentId,
    required this.orderId,
    required this.amount,
    required this.isCod,
  });

  @override
  State<OrderSuccessScreen> createState() => _OrderSuccessScreenState();
}

class _OrderSuccessScreenState extends State<OrderSuccessScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _scaleAnimation = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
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
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDim.page),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _scaleAnimation,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), shape: BoxShape.circle),
                  child: const Icon(Icons.check_circle, color: AppColors.success, size: 100),
                ),
              ),
              const SizedBox(height: 32),
              Text('Order Successful!', style: AppText.displayLarge),
              const SizedBox(height: 12),
              Text(
                widget.isCod 
                  ? 'Your order has been placed. Please keep ₹${widget.amount.toStringAsFixed(2)} ready for delivery.'
                  : 'We have received your payment. Your food is being prepared!',
                textAlign: TextAlign.center,
                style: AppText.bodyMedium,
              ),
              const SizedBox(height: 48),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    _buildDetailRow('Order ID', widget.orderId),
                    _buildDetailRow('Payment ID', widget.paymentId),
                    _buildDetailRow('Total Amount', '₹${widget.amount.toStringAsFixed(2)}'),
                    _buildDetailRow('Estimated Time', '30-40 mins'),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
                child: const Text('BACK TO HOME'),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () {
                  // Track order logic
                },
                child: const Text('TRACK ORDER'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppText.labelSmall),
          Text(value, style: AppText.labelLarge),
        ],
      ),
    );
  }
}
