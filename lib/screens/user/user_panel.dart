import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../providers/cart_provider.dart';

class UserPanel extends StatefulWidget {
  const UserPanel({super.key});

  @override
  State<UserPanel> createState() => _UserPanelState();
}

class _UserPanelState extends State<UserPanel> {
  int _currentIndex = 0;
  String _selectedCategory = "All";
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == 1) {
            Navigator.pushNamed(context, '/cart');
          } else {
            setState(() => _currentIndex = index);
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Cart'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              _buildAppBar(),
              _buildSearchBox(),
              _buildCategories(),
              _buildProductList(),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
          _buildFloatingCart(),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 100,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
        title: Text('Corpofresh', style: AppText.headlineMedium),
        background: Container(color: AppColors.surface),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none, color: AppColors.textPrimary),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildSearchBox() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(AppDim.page),
        child: TextField(
          onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
          decoration: InputDecoration(
            hintText: 'Search delicious food...',
            prefixIcon: const Icon(Icons.search, color: AppColors.primary),
            fillColor: Colors.white,
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategories() {
    final categories = ["All", "Breakfast", "Lunch", "Drinks", "Snacks"];
    return SliverToBoxAdapter(
      child: SizedBox(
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
                labelStyle: AppText.labelLarge.copyWith(
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
                ),
                showCheckmark: false,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProductList() {
    final productsRef = FirebaseFirestore.instance.collection('products');
    return StreamBuilder<QuerySnapshot>(
      stream: (_selectedCategory == "All")
          ? productsRef.where("isAvailable", isEqualTo: true).snapshots()
          : productsRef.where("isAvailable", isEqualTo: true).where("category", isEqualTo: _selectedCategory).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SliverToBoxAdapter(child: Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator())));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return SliverToBoxAdapter(child: Center(child: Padding(padding: const EdgeInsets.all(40), child: Text("No items found", style: AppText.bodyLarge))));
        }

        final docs = snapshot.data!.docs.where((doc) {
          final name = doc['name'].toString().toLowerCase();
          return name.contains(_searchQuery);
        }).toList();

        return SliverPadding(
          padding: const EdgeInsets.all(AppDim.page),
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
    final cartItem = cart.items[doc.id];
    final qty = cartItem?.quantity ?? 0;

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
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(AppDim.cardRadius)),
                child: Image.network(
                  data['imageUrl'] ?? "",
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(height: 160, color: AppColors.primaryLight, child: const Icon(Icons.restaurant, size: 40, color: AppColors.primary)),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: const Icon(Icons.favorite_border, color: AppColors.error, size: 20),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data['name'] ?? "Food Item", style: AppText.titleLarge),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star, color: AppColors.star, size: 16),
                          const SizedBox(width: 4),
                          Text('4.5', style: AppText.labelLarge),
                          const SizedBox(width: 12),
                          const Icon(Icons.timer_outlined, color: AppColors.textSecondary, size: 16),
                          const SizedBox(width: 4),
                          Text('20-30 min', style: AppText.labelSmall),
                        ],
                      ),
                    ],
                  ),
                ),
                Text('₹${data['price']}', style: AppText.priceLarge),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: qty == 0
                ? ElevatedButton(
                    onPressed: () => cart.addItem(doc.id, data['name'], (data['price'] as num).toDouble(), data['imageUrl'] ?? ""),
                    style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 44)),
                    child: const Text('ADD TO CART'),
                  )
                : _buildQtyControl(qty, () => cart.addItem(doc.id, data['name'], (data['price'] as num).toDouble(), data['imageUrl'] ?? ""), () => cart.decrementItem(doc.id)),
          ),
        ],
      ),
    );
  }

  Widget _buildQtyControl(int qty, VoidCallback onAdd, VoidCallback onRemove) {
    return Container(
      height: 44,
      decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(onPressed: onRemove, icon: const Icon(Icons.remove, color: AppColors.primary, size: 20)),
          Text(qty.toString(), style: AppText.titleMedium.copyWith(color: AppColors.primary)),
          IconButton(onPressed: onAdd, icon: const Icon(Icons.add, color: AppColors.primary, size: 20)),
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
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(16),
            boxShadow: appCardShadow,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${cart.itemCount} Items', style: AppText.labelLarge.copyWith(color: Colors.white)),
                  Text('₹${cart.totalAmount.toStringAsFixed(2)}', style: AppText.titleMedium.copyWith(color: Colors.white)),
                ],
              ),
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