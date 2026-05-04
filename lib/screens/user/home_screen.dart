import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_components.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            _buildHeader(),
            _buildSearchBar(),
            _buildBanner(),
            _buildSectionTitle('Categories'),
            _buildCategories(),
            _buildSectionTitle('Popular Restaurants'),
            _buildRestaurantList(context),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return SliverPadding(
      padding: const EdgeInsets.all(AppDim.page),
      sliver: SliverToBoxAdapter(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Deliver to', style: AppText.labelSmall),
                Row(
                  children: [
                    const Icon(Icons.location_on, color: AppColors.primary, size: 18),
                    const SizedBox(width: 4),
                    Text('Current Location', style: AppText.titleMedium),
                    const Icon(Icons.keyboard_arrow_down, color: AppColors.primary),
                  ],
                ),
              ],
            ),

          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppDim.page),
      sliver: SliverToBoxAdapter(
        child: AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search for food or restaurants',
              prefixIcon: const Icon(Icons.search, color: AppColors.primary),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              fillColor: Colors.transparent,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return SliverPadding(
      padding: const EdgeInsets.all(AppDim.page),
      sliver: SliverToBoxAdapter(
        child: Container(
          height: 150,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryDark]),
            borderRadius: BorderRadius.circular(AppDim.cardRadius),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -20,
                bottom: -20,
                child: Icon(Icons.fastfood, size: 150, color: Colors.white.withOpacity(0.2)),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Get 50% OFF', style: AppText.displayLarge.copyWith(color: Colors.white, fontSize: 24)),
                    const SizedBox(height: 4),
                    Text('On your first order!', style: AppText.bodyMedium.copyWith(color: Colors.white70)),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        minimumSize: const Size(100, 36),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: const Text('Order Now'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(AppDim.page, 12, AppDim.page, 8),
      sliver: SliverToBoxAdapter(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: AppText.titleLarge),
            Text('View All', style: AppText.labelSmall.copyWith(color: AppColors.primary)),
          ],
        ),
      ),
    );
  }

  Widget _buildCategories() {
    final cats = [
      {'name': 'Pizza', 'icon': Icons.local_pizza},
      {'name': 'Burgers', 'icon': Icons.lunch_dining},
      {'name': 'Drinks', 'icon': Icons.local_bar},
      {'name': 'Sushi', 'icon': Icons.set_meal},
      {'name': 'Snacks', 'icon': Icons.icecream},
    ];
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 100,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: cats.length,
          itemBuilder: (context, index) => Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: appCardShadow),
                  child: Icon(cats[index]['icon'] as IconData, color: AppColors.primary),
                ),
                const SizedBox(height: 8),
                Text(cats[index]['name'] as String, style: AppText.labelSmall),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRestaurantList(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.all(AppDim.page),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/restaurant'),
              child: AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(AppDim.cardRadius)),
                      child: Container(
                        height: 150,
                        width: double.infinity,
                        color: AppColors.primaryLight,
                        child: const Icon(Icons.restaurant, size: 50, color: AppColors.primary),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Continental • Italian • Drinks', style: AppText.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          childCount: 1, // Currently just one featured restaurant
        ),
      ),
    );
  }
}
