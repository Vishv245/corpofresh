import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_theme.dart';
import '../providers/cart_provider.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final double totalAmount;
  final String paymentMethod;

  const CheckoutScreen({
    super.key,
    required this.totalAmount,
    required this.paymentMethod,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  late Razorpay _razorpay;
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _pincodeController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    _saveOrderAndNavigate(response.paymentId ?? 'PAY-SUCCESS', false);
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Payment Failed: ${response.message}'),
        backgroundColor: AppColors.error,
      ),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('External Wallet: ${response.walletName}')),
    );
  }

  Future<void> _saveOrderAndNavigate(String paymentId, bool isCod) async {
    setState(() => _isLoading = true);
    
    final cart = Provider.of<CartProvider>(context, listen: false);
    final user = FirebaseAuth.instance.currentUser;
    final orderId = 'ORD${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    
    try {
      final orderData = {
        'orderId': orderId,
        'userId': user?.uid ?? 'guest',
        'customerName': _nameController.text,
        'phone': _phoneController.text,
        'address': '${_addressController.text}, ${_cityController.text} - ${_pincodeController.text}',
        'items': cart.items.values.map((item) => {
          'productId': item.id,
          'name': item.name,
          'price': item.price,
          'qty': item.quantity,
          'image': item.imageUrl,
        }).toList(),
        'totalAmount': widget.totalAmount,
        'paymentMethod': widget.paymentMethod,
        'paymentId': paymentId,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance.collection('orders').doc(orderId).set(orderData);
      
      cart.clear();
      
      if (!mounted) return;
      
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => OrderSuccessScreen(
            paymentId: paymentId,
            orderId: orderId,
            amount: widget.totalAmount,
            isCod: isCod,
          ),
        ),
        (route) => false,
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to place order: $e'), backgroundColor: AppColors.error),
      );
    }
  }

  void _processOrder() {
    if (!_formKey.currentState!.validate()) return;

    if (widget.paymentMethod == 'online') {
      _openRazorpay();
    } else {
      _processCod();
    }
  }

  void _openRazorpay() {
    setState(() => _isLoading = true);
    var options = {
      'key': 'rzp_test_YOUR_KEY_HERE', // REPLACE WITH REAL KEY
      'amount': (widget.totalAmount * 100).toInt(),
      'name': 'Corpofresh',
      'description': 'Food Order Payment',
      'prefill': {
        'contact': _phoneController.text,
        'name': _nameController.text,
      },
      'theme': {'color': '#FF6B35'},
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      setState(() => _isLoading = false);
      debugPrint('Error: $e');
    }
  }

  void _processCod() async {
    await _saveOrderAndNavigate('CASH_ON_DELIVERY', true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(AppDim.page),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Delivery Details', style: AppText.titleLarge),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline)),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Phone Number', prefixIcon: Icon(Icons.phone_outlined)),
                    validator: (v) => v!.length < 10 ? 'Invalid phone' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _addressController,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Street Address', prefixIcon: Icon(Icons.home_outlined)),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _cityController,
                          decoration: const InputDecoration(labelText: 'City'),
                          validator: (v) => v!.isEmpty ? 'Required' : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _pincodeController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Pincode'),
                          validator: (v) => v!.length != 6 ? 'Invalid' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text('Order Summary', style: AppText.titleLarge),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: appCardShadow,
                    ),
                    child: Column(
                      children: [
                        _buildSummaryRow('Subtotal', '₹${widget.totalAmount.toStringAsFixed(2)}'),
                        _buildSummaryRow('Delivery Fee', 'FREE', isSuccess: true),
                        const Divider(height: 32),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Grand Total', style: AppText.titleMedium),
                            Text('₹${widget.totalAmount.toStringAsFixed(2)}', style: AppText.priceLarge),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(AppDim.page),
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))],
        ),
        child: ElevatedButton(
          onPressed: _isLoading ? null : _processOrder,
          child: Text(widget.paymentMethod == 'online' ? 'PAY NOW' : 'PLACE ORDER'),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isSuccess = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppText.bodyMedium),
          Text(value, style: AppText.labelLarge.copyWith(color: isSuccess ? AppColors.success : AppColors.textPrimary)),
        ],
      ),
    );
  }
}
