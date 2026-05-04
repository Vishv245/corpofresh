import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_theme.dart';

class OrderManagementScreen extends StatefulWidget {
  const OrderManagementScreen({super.key});

  @override
  State<OrderManagementScreen> createState() => _OrderManagementScreenState();
}

class _OrderManagementScreenState extends State<OrderManagementScreen> {
  final CollectionReference orders = FirebaseFirestore.instance.collection('orders');

  Future<void> updateStatus(String docId, String newStatus) async {
    try {
      await orders.doc(docId).update({"status": newStatus});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to update status"), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text("Order Management"),
          bottom: TabBar(
            indicatorColor: Colors.white,
            tabs: const [
              Tab(text: "Incoming"),
              Tab(text: "Preparing"),
              Tab(text: "Ready"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            OrderListView(status: "pending", updateFn: updateStatus),
            OrderListView(status: "cooking", updateFn: updateStatus),
            OrderListView(status: "completed", updateFn: updateStatus),
          ],
        ),
      ),
    );
  }
}

class OrderListView extends StatelessWidget {
  final String status;
  final Function(String, String) updateFn;

  const OrderListView({super.key, required this.status, required this.updateFn});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('orders')
          .where("status", isEqualTo: status)
          .orderBy("createdAt", descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.receipt_long_outlined, size: 60, color: AppColors.textHint),
                const SizedBox(height: 12),
                Text("No $status orders", style: AppText.bodyMedium),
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
            return OrderTicketCard(docId: doc.id, data: data, status: status, updateFn: updateFn);
          },
        );
      },
    );
  }
}

class OrderTicketCard extends StatelessWidget {
  final String docId;
  final Map<String, dynamic> data;
  final String status;
  final Function(String, String) updateFn;

  const OrderTicketCard({super.key, required this.docId, required this.data, required this.status, required this.updateFn});

  String _getTimeElapsed(Timestamp? ts) {
    if (ts == null) return "NOW";
    final diff = DateTime.now().difference(ts.toDate());
    if (diff.inMinutes < 1) return "JUST NOW";
    return "${diff.inMinutes}m ago";
  }

  @override
  Widget build(BuildContext context) {
    final List items = data['items'] ?? [];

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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: status == "pending" ? AppColors.primary : AppColors.primaryDark,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppDim.cardRadius)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("#${docId.substring(0, 8).toUpperCase()}", 
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                Text(_getTimeElapsed(data['createdAt'] as Timestamp?), 
                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(data['customerName'] ?? 'Guest', style: AppText.titleMedium),
                    Text('₹${data['totalAmount']}', style: AppText.price),
                  ],
                ),
                const SizedBox(height: 12),
                ...items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Text("${item['qty']}x ", style: AppText.labelLarge.copyWith(color: AppColors.primary)),
                      Expanded(child: Text(item['name'].toString(), style: AppText.bodyMedium)),
                    ],
                  ),
                )).toList(),
                const Divider(height: 24),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Expanded(child: Text(data['address'] ?? 'No address', style: AppText.labelSmall, maxLines: 1, overflow: TextOverflow.ellipsis)),
                    const SizedBox(width: 16),
                    _buildActionButton(),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton() {
    if (status == "pending") {
      return ElevatedButton(
        onPressed: () => updateFn(docId, "cooking"),
        style: ElevatedButton.styleFrom(minimumSize: const Size(80, 36)),
        child: const Text("ACCEPT"),
      );
    }
    if (status == "cooking") {
      return ElevatedButton(
        onPressed: () => updateFn(docId, "completed"),
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.success, minimumSize: const Size(80, 36)),
        child: const Text("FINISH"),
      );
    }
    return const Icon(Icons.check_circle, color: AppColors.success, size: 24);
  }
}