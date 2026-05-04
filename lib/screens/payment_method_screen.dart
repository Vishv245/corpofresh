import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/cart_provider.dart';

class PaymentMethodScreen extends StatefulWidget {
  const PaymentMethodScreen({super.key});

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  String _selectedMethod = 'online';

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Payment Method')),
      body: Padding(
        padding: const EdgeInsets.all(AppDim.page),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Choose how you want to pay', style: AppText.titleLarge),
            const SizedBox(height: 24),
            _buildMethodCard(
              id: 'online',
              title: 'Online Payment',
              subtitle: 'Pay via Razorpay (UPI, Card, Wallet)',
              icon: Icons.account_balance_wallet_outlined,
            ),
            const SizedBox(height: 16),
            _buildMethodCard(
              id: 'cod',
              title: 'Cash on Delivery',
              subtitle: 'Pay when your food arrives',
              icon: Icons.payments_outlined,
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Grand Total:', style: AppText.bodyLarge),
                  Text('₹${cart.totalAmount.toStringAsFixed(2)}', style: AppText.priceLarge),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '/checkout',
                  arguments: {
                    'totalAmount': cart.totalAmount,
                    'paymentMethod': _selectedMethod,
                  },
                );
              },
              child: const Text('CONTINUE'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodCard({required String id, required String title, required String subtitle, required IconData icon}) {
    final isSelected = _selectedMethod == id;
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = id),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDim.cardRadius),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border, width: 2),
          boxShadow: isSelected ? appCardShadow : [],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: AppColors.primary),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.titleMedium),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppText.labelSmall),
                ],
              ),
            ),
            if (isSelected) const Icon(Icons.check_circle, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}
