import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class BillScreen extends StatelessWidget {
  final List<Map<String, dynamic>> items;
  final double total;
  final String orderId;

  const BillScreen({
    super.key,
    required this.items,
    required this.total,
    required this.orderId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        title: const Text("Order Success", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 20),
          child: Column(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 90),
              const SizedBox(height: 16),
              Text(
                "Payment Successful!",
                style: AppText.displayLarge.copyWith(color: Colors.white, fontSize: 22),
              ),
              const SizedBox(height: 35),
              _buildReceipt(context),
              const SizedBox(height: 50),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                ),
                onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
                child: const Text("BACK TO HOME"),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReceipt(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(25.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(child: Text("CORPOFRESH", style: TextStyle(fontSize: 24, color: AppColors.primary, fontWeight: FontWeight.w900, letterSpacing: 4))),
                const Center(child: Text("PREMIUM FOOD DELIVERY", style: TextStyle(letterSpacing: 2, fontSize: 10, color: AppColors.textSecondary))),
                const SizedBox(height: 25),
                const Divider(thickness: 1, color: AppColors.border),
                const SizedBox(height: 15),
                _receiptRow("Order ID", "#${orderId.substring(0, 8).toUpperCase()}", isBold: true),
                _receiptRow("Date", "May 03, 2026", isBold: false),
                const SizedBox(height: 25),
                Text("ORDER SUMMARY", style: AppText.labelSmall.copyWith(letterSpacing: 1)),
                const SizedBox(height: 12),
                ...items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text("${item['name']} x${item['qty']}", style: AppText.bodyMedium)),
                      Text("₹${(item['price'] as num) * (item['qty'] as num)}", style: AppText.titleMedium),
                    ],
                  ),
                )).toList(),
                const SizedBox(height: 25),
                const _DottedDivider(),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("TOTAL PAID", style: AppText.titleMedium.copyWith(color: AppColors.textSecondary)),
                    Text("₹${total.toStringAsFixed(2)}", style: AppText.priceLarge.copyWith(fontSize: 26)),
                  ],
                ),
              ],
            ),
          ),
          CustomPaint(size: const Size(double.infinity, 20), painter: _ReceiptBottomPainter(color: AppColors.primary)),
        ],
      ),
    );
  }

  Widget _receiptRow(String label, String value, {required bool isBold}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppText.labelSmall),
          Text(value, style: isBold ? AppText.labelLarge.copyWith(color: AppColors.primary) : AppText.labelLarge),
        ],
      ),
    );
  }
}

class _DottedDivider extends StatelessWidget {
  const _DottedDivider();
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final boxWidth = constraints.constrainWidth();
      const dashWidth = 5.0;
      final dashCount = (boxWidth / (2 * dashWidth)).floor();
      return Flex(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        direction: Axis.horizontal,
        children: List.generate(dashCount, (_) => const SizedBox(width: dashWidth, height: 1, child: DecoratedBox(decoration: BoxDecoration(color: AppColors.border)))),
      );
    });
  }
}

class _ReceiptBottomPainter extends CustomPainter {
  final Color color;
  _ReceiptBottomPainter({required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    var paint = Paint()..color = color..style = PaintingStyle.fill;
    var path = Path()..moveTo(0, 0);
    double x = 0;
    double triangleWidth = size.width / 24;
    while (x < size.width) {
      path.lineTo(x + (triangleWidth / 2), size.height);
      path.lineTo(x + triangleWidth, 0);
      x += triangleWidth;
    }
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }
  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}