import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_theme.dart';
import 'category_management_screen.dart';
import 'product_management_screen.dart';
import 'staff_management_screen.dart';
import 'order_management_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final ordersRef = FirebaseFirestore.instance.collection('orders');
  final usersRef = FirebaseFirestore.instance.collection('users');

  Stream<int> getCompletedOrdersCount() => ordersRef
      .where("status", isEqualTo: "completed")
      .snapshots()
      .map((s) => s.docs.length);

  Stream<int> getTotalRevenue() => ordersRef
      .where("status", isEqualTo: "completed")
      .snapshots()
      .map((s) => s.docs.fold<int>(0, (p, d) => p + ((d.data()['totalAmount'] as num?)?.toInt() ?? 0)));

  Stream<int> getStaffCount() => usersRef
      .where("role", whereIn: ["staff", "chef", "manager", "admin"])
      .snapshots()
      .map((s) => s.docs.length);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDim.page),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Admin Panel', style: AppText.displayLarge.copyWith(fontSize: 28)),
                      Container(width: 45, height: 3, color: AppColors.primary, margin: const EdgeInsets.only(top: 4)),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout, color: AppColors.primary),
                    onPressed: () => _handleLogout(),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              
              Text('Overview', style: AppText.titleLarge),
              const SizedBox(height: 16),
              
              Row(
                children: [
                  _buildStatCard(getCompletedOrdersCount(), "Orders", Icons.shopping_cart_outlined),
                  const SizedBox(width: 12),
                  _buildStatCard(getStaffCount(), "Staff", Icons.people_outline),
                ],
              ),
              const SizedBox(height: 12),
              _buildRevenueCard(getTotalRevenue()),
              
              const SizedBox(height: 40),
              Text('Management', style: AppText.titleLarge),
              const SizedBox(height: 16),
              
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.2,
                children: [
                  _buildActionCard("Categories", Icons.category_outlined, const CategoryManagementScreen()),
                  _buildActionCard("Products", Icons.restaurant_menu, const ProductManagementScreen()),
                  _buildActionCard("Staff", Icons.badge_outlined, const StaffManagementScreen()),
                  _buildActionCard("Orders", Icons.receipt_long, const OrderManagementScreen()),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(Stream<int> stream, String title, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDim.cardRadius),
          boxShadow: appCardShadow,
        ),
        child: StreamBuilder<int>(
          stream: stream,
          builder: (context, snapshot) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: AppColors.primary, size: 28),
                const SizedBox(height: 12),
                Text('${snapshot.data ?? 0}', style: AppText.headlineMedium),
                Text(title, style: AppText.labelSmall),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildRevenueCard(Stream<int> stream) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryDark]),
        borderRadius: BorderRadius.circular(AppDim.cardRadius),
        boxShadow: appCardShadow,
      ),
      child: StreamBuilder<int>(
        stream: stream,
        builder: (context, snapshot) {
          return Row(
            children: [
              const CircleAvatar(
                backgroundColor: Colors.white24,
                radius: 28,
                child: Icon(Icons.account_balance_wallet, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Revenue', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
                  Text('₹${snapshot.data ?? 0}', style: AppText.headlineMedium.copyWith(color: Colors.white, fontSize: 28)),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildActionCard(String title, IconData icon, Widget page) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDim.cardRadius),
          boxShadow: appCardShadow,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primary, size: 36),
            const SizedBox(height: 12),
            Text(title, style: AppText.labelLarge),
          ],
        ),
      ),
    );
  }

  Future<void> _handleLogout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }
}