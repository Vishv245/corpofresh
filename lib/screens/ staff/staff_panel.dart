import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_theme.dart';
import '../auth/login_screen.dart';

class StaffPanel extends StatefulWidget {
  const StaffPanel({super.key});

  @override
  State<StaffPanel> createState() => _StaffPanelState();
}

class _StaffPanelState extends State<StaffPanel> {
  final CollectionReference orders = FirebaseFirestore.instance.collection('orders');

  Future<void> _handleLogout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
  }

  Future<void> markDelivered(String orderId) async {
    await orders.doc(orderId).update({
      "status": "completed",
      "deliveredAt": FieldValue.serverTimestamp(),
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Order Delivered!")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Service Hub'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: orders.where("status", isEqualTo: "ready").orderBy("createdAt", descending: true).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.delivery_dining, size: 80, color: AppColors.textHint),
                  const SizedBox(height: 16),
                  Text('Queue is empty', style: AppText.titleLarge),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppDim.page),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final List items = data['items'] ?? [];

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDim.cardRadius),
                  boxShadow: appCardShadow,
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Order #${doc.id.substring(0, 6).toUpperCase()}', style: AppText.labelLarge),
                              Text('Ready for Handover', style: AppText.labelSmall.copyWith(color: AppColors.success)),
                            ],
                          ),
                          Text('₹${data['totalAmount']}', style: AppText.priceLarge),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          ...items.map((item) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              children: [
                                Text('${item['qty']}x ', style: AppText.labelLarge.copyWith(color: AppColors.primary)),
                                Expanded(child: Text('${item['name']}', style: AppText.bodyMedium)),
                              ],
                            ),
                          )).toList(),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => markDelivered(doc.id),
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                            child: const Text('HANDOVER / DELIVER'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}