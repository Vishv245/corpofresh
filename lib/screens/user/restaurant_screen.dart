import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/app_components.dart';

class RestaurantScreen extends StatefulWidget {
  const RestaurantScreen({super.key});

  @override
  State<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends State<RestaurantScreen> {
  String _selectedCategory = "All";
  String _searchQuery = "";

  void _handleLogout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              _buildAppBar(),
              _buildInfoSection(),
              _buildCategories(),
              _buildMenuTitle(),
              _buildProductList(),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
          _buildFloatingCart(),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      automaticallyImplyLeading: false, // Removes the back button
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Container(color: AppColors.primary),
            const Icon(Icons.restaurant, size: 80, color: Colors.white24),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.logout, color: Colors.white),
          onPressed: _handleLogout,
        ),
      ],
    );
  }

  Widget _buildInfoSection() {
    return const SliverToBoxAdapter(
      child: SizedBox(height: AppDim.page),
    );
  }

  Widget _buildInfoTag(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(label, style: AppText.labelSmall),
      ],
    );
  }

  Widget _buildCategories() {
    return SliverToBoxAdapter(
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('categories').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const SizedBox(height: 45);
          
          final categories = ["All"];
          categories.addAll(snapshot.data!.docs.map((doc) => doc['name'] as String));

          return SizedBox(
            height: 45,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final cat = categories[index];
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    onSelected: (val) => setState(() => _selectedCategory = cat),
                    selectedColor: AppColors.primary,
                    backgroundColor: Colors.white,
                    labelStyle: AppText.labelLarge.copyWith(color: isSelected ? Colors.white : AppColors.textSecondary),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border)),
                    showCheckmark: false,
                  ),
                );
              },
            ),
          );
        }
      ),
    );
  }

  Widget _buildMenuTitle() {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(AppDim.page, 24, AppDim.page, 12),
      sliver: SliverToBoxAdapter(child: Text('Menu Items', style: AppText.titleLarge)),
    );
  }

  Widget _buildProductList() {
    final productsRef = FirebaseFirestore.instance.collection('products');
    return StreamBuilder<QuerySnapshot>(
      stream: (_selectedCategory == "All")
          ? productsRef.where("isAvailable", isEqualTo: true).snapshots()
          : productsRef.where("isAvailable", isEqualTo: true).where("categoryName", isEqualTo: _selectedCategory).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()));
        final docs = snapshot.data!.docs;

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppDim.page),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildProductCard(docs[index]),
              childCount: docs.length,
            ),
          ),
        );
      },
    );
  }

  Widget _buildProductCard(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final cart = Provider.of<CartProvider>(context);
    final qty = cart.items[doc.id]?.quantity ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.radio_button_checked, color: AppColors.success, size: 16),
                const SizedBox(height: 4),
                Text(data['name'], style: AppText.titleMedium),
                const SizedBox(height: 4),
                Text('₹${data['price']}', style: AppText.price),
                const SizedBox(height: 8),
                Text(data['description'] ?? "Freshly prepared and delicious.", style: AppText.bodyMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  data['imageUrl'] ?? "",
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(width: 100, height: 100, color: AppColors.primaryLight, child: const Icon(Icons.fastfood, color: AppColors.primary)),
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -15),
                child: Container(
                  height: 36,
                  width: 80,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.primary), boxShadow: appCardShadow),
                  child: qty == 0
                      ? TextButton(
                          onPressed: () => cart.addItem(doc.id, data['name'], (data['price'] as num).toDouble(), data['imageUrl'] ?? ""),
                          child: Text('ADD', style: AppText.labelLarge.copyWith(color: AppColors.primary)),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            GestureDetector(onTap: () => cart.decrementItem(doc.id), child: const Icon(Icons.remove, size: 16, color: AppColors.primary)),
                            Text(qty.toString(), style: AppText.labelLarge.copyWith(color: AppColors.primary)),
                            GestureDetector(onTap: () => cart.addItem(doc.id, data['name'], (data['price'] as num).toDouble(), data['imageUrl'] ?? ""), child: const Icon(Icons.add, size: 16, color: AppColors.primary)),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingCart() {
    final cart = Provider.of<CartProvider>(context);
    if (cart.itemCount == 0) return const SizedBox.shrink();

    return Positioned(
      bottom: 20,
      left: 16,
      right: 16,
      child: GestureDetector(
        onTap: () => Navigator.pushNamed(context, '/cart'),
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(16), boxShadow: appCardShadow),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${cart.itemCount} Items | ₹${cart.totalAmount.toStringAsFixed(2)}', style: AppText.labelLarge.copyWith(color: Colors.white)),
              Row(
                children: [
                  Text('View Cart', style: AppText.labelLarge.copyWith(color: Colors.white)),
                  const SizedBox(width: 8),
                  const Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
