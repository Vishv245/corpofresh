import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/app_theme.dart';
import '../auth/login_screen.dart';

class ChefPanel extends StatefulWidget {
  const ChefPanel({super.key});

  @override
  State<ChefPanel> createState() => _ChefPanelState();
}

class _ChefPanelState extends State<ChefPanel> {
  final CollectionReference orders = FirebaseFirestore.instance.collection('orders');

  String getChefName() {
    final user = FirebaseAuth.instance.currentUser;
    return user?.email?.split('@')[0].toUpperCase() ?? "CHEF";
  }

  Future<void> updateStatus(String orderId, String newStatus) async {
    await orders.doc(orderId).update({
      "status": newStatus,
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Chef Terminal: ${getChefName()}'),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => _handleLogout(),
            ),
          ],
          bottom: const TabBar(
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: "NEW ORDERS"),
              Tab(text: "PREPARING"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildOrderList("pending"),
            _buildOrderList("cooking"),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderList(String status) {
    return StreamBuilder<QuerySnapshot>(
      stream: orders.where("status", isEqualTo: status).orderBy("createdAt", descending: true).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.restaurant_menu, size: 80, color: AppColors.textHint),
                const SizedBox(height: 16),
                Text('No $status orders', style: AppText.titleLarge),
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
            final items = data["items"] as List;

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppDim.cardRadius),
                boxShadow: appCardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: status == "pending" ? AppColors.primary : Colors.blue,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(AppDim.cardRadius)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('TICKET #${doc.id.substring(0, 6).toUpperCase()}', 
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ElevatedButton(
                          onPressed: () => updateStatus(doc.id, status == "pending" ? "cooking" : "ready"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: status == "pending" ? AppColors.primary : Colors.blue,
                            minimumSize: const Size(80, 36),
                          ),
                          child: Text(status == "pending" ? "START" : "FINISH"),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: items.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text('${item['qty']}x', style: AppText.labelLarge),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(item['name'].toString().toUpperCase(), style: AppText.bodyLarge)),
                          ],
                        ),
                      )).toList(),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _handleLogout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
  }
}