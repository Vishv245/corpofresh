import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../providers/cart_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final cartItems = cart.items.values.toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('My Cart')),
      body: cartItems.isEmpty ? _buildEmptyCart(context) : _buildCartList(context, cart, cartItems),
      bottomNavigationBar: cartItems.isEmpty ? null : _buildCheckoutBar(context, cart),
    );
  }

  Widget _buildEmptyCart(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 80, color: AppColors.textHint),
          const SizedBox(height: 16),
          Text('Your cart is empty', style: AppText.titleLarge),
          const SizedBox(height: 8),
          Text('Add some delicious items to get started!', style: AppText.bodyMedium),
          const SizedBox(height: 32),
          SizedBox(
            width: 200,
            child: ElevatedButton(
              onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false),
              child: const Text('GO SHOPPING'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartList(BuildContext context, CartProvider cart, List<CartItem> items) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppDim.page),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDim.cardRadius),
            boxShadow: appCardShadow,
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  item.imageUrl,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(width: 80, height: 80, color: AppColors.primaryLight, child: const Icon(Icons.fastfood, color: AppColors.primary)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name, style: AppText.titleMedium),
                    const SizedBox(height: 4),
                    Text('₹${item.price}', style: AppText.price),
                  ],
                ),
              ),
              _buildQtyControl(item, cart),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQtyControl(CartItem item, CartProvider cart) {
    return Container(
      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          IconButton(onPressed: () => cart.decrementItem(item.id), icon: const Icon(Icons.remove, size: 18, color: AppColors.primary)),
          Text(item.quantity.toString(), style: AppText.labelLarge),
          IconButton(onPressed: () => cart.addItem(item.id, item.name, item.price, item.imageUrl), icon: const Icon(Icons.add, size: 18, color: AppColors.primary)),
        ],
      ),
    );
  }

  Widget _buildCheckoutBar(BuildContext context, CartProvider cart) {
    return Container(
      padding: const EdgeInsets.all(AppDim.page),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Amount', style: AppText.bodyLarge),
              Text('₹${cart.totalAmount.toStringAsFixed(2)}', style: AppText.priceLarge),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/payment_method'),
            child: const Text('PROCEED TO CHECKOUT'),
          ),
        ],
      ),
    );
  }
}