import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_theme.dart';

class ProductManagementScreen extends StatefulWidget {
  const ProductManagementScreen({super.key});

  @override
  State<ProductManagementScreen> createState() => _ProductManagementScreenState();
}

class _ProductManagementScreenState extends State<ProductManagementScreen> {
  final productsRef = FirebaseFirestore.instance.collection('products');
  final categoriesRef = FirebaseFirestore.instance.collection('categories');

  String searchQuery = "";
  final TextEditingController searchController = TextEditingController();

  void showProductSheet({DocumentSnapshot? existingDoc}) {
    final data = existingDoc?.data() as Map<String, dynamic>?;

    final nameController = TextEditingController(text: data?['name']);
    final priceController = TextEditingController(text: data?['price']?.toString());
    final descController = TextEditingController(text: data?['description'] ?? '');
    String? selectedCategoryId = data?['categoryId'];
    String? selectedCategoryName = data?['categoryName'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20, right: 20, top: 20,
        ),
        child: StatefulBuilder(
          builder: (context, setSheetState) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(10)))),
                const SizedBox(height: 20),
                Text(existingDoc == null ? "Add New Product" : "Edit Product", style: AppText.titleLarge),
                const SizedBox(height: 20),

                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "Product Name", prefixIcon: Icon(Icons.fastfood_rounded)),
                ),
                const SizedBox(height: 15),

                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Price (₹)", prefixIcon: Icon(Icons.currency_rupee_rounded)),
                ),
                const SizedBox(height: 15),

                TextField(
                  controller: descController,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: "Description", prefixIcon: Icon(Icons.description_outlined)),
                ),
                const SizedBox(height: 15),

                StreamBuilder<QuerySnapshot>(
                  stream: categoriesRef.snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const LinearProgressIndicator();
                    return DropdownButtonFormField<String>(
                      value: selectedCategoryId,
                      decoration: const InputDecoration(labelText: "Select Category", prefixIcon: Icon(Icons.category_rounded)),
                      items: snapshot.data!.docs.map((doc) => DropdownMenuItem(
                        value: doc.id,
                        child: Text(doc['name']),
                      )).toList(),
                      onChanged: (value) {
                        setSheetState(() {
                          selectedCategoryId = value;
                          selectedCategoryName = snapshot.data!.docs.firstWhere((doc) => doc.id == value)['name'];
                        });
                      },
                    );
                  },
                ),

                const SizedBox(height: 25),
                ElevatedButton(
                  onPressed: () async {
                    if (nameController.text.isEmpty || priceController.text.isEmpty || selectedCategoryId == null) return;

                    final productData = {
                      "name": nameController.text.trim(),
                      "price": double.parse(priceController.text),
                      "description": descController.text.trim(),
                      "categoryId": selectedCategoryId,
                      "categoryName": selectedCategoryName,
                      "isAvailable": data?['isAvailable'] ?? true,
                      "updatedAt": FieldValue.serverTimestamp(),
                    };

                    if (existingDoc == null) {
                      await productsRef.add({...productData, "createdAt": FieldValue.serverTimestamp()});
                    } else {
                      await existingDoc.reference.update(productData);
                    }
                    if (!mounted) return;
                    Navigator.pop(context);
                  },
                  child: Text(existingDoc == null ? "Save Product" : "Update Product"),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Products")),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showProductSheet(),
        icon: const Icon(Icons.add),
        label: const Text("Add Product"),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppDim.page),
            child: TextField(
              controller: searchController,
              onChanged: (val) => setState(() => searchQuery = val.toLowerCase()),
              decoration: const InputDecoration(
                hintText: "Search dishes...",
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: productsRef.orderBy("createdAt", descending: true).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                var docs = snapshot.data!.docs.where((doc) {
                  return doc['name'].toString().toLowerCase().contains(searchQuery);
                }).toList();

                if (docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.fastfood_outlined, size: 80, color: AppColors.textHint),
                        Text("No products found", style: AppText.bodyMedium),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: AppDim.page),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    var doc = docs[index];
                    var data = doc.data() as Map<String, dynamic>;
                    bool isLive = data['isAvailable'] ?? true;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppDim.cardRadius),
                        boxShadow: appCardShadow,
                      ),
                      child: ListTile(
                        onTap: () => showProductSheet(existingDoc: doc),
                        contentPadding: const EdgeInsets.all(12),
                        leading: CircleAvatar(
                          backgroundColor: isLive ? AppColors.primaryLight : AppColors.background,
                          child: Icon(Icons.restaurant_menu, color: isLive ? AppColors.primary : AppColors.textHint),
                        ),
                        title: Row(
                          children: [
                            Expanded(child: Text(data['name'], style: AppText.labelLarge)),
                            _statusBadge(isLive),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("₹${data['price']}", style: AppText.price.copyWith(fontSize: 16)),
                            const SizedBox(height: 4),
                            Text(data['categoryName'] ?? 'Uncategorized', style: AppText.labelSmall),
                          ],
                        ),
                        trailing: Switch(
                          value: isLive,
                          onChanged: (val) => productsRef.doc(doc.id).update({"isAvailable": val}),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(bool isLive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isLive ? AppColors.success.withOpacity(0.1) : AppColors.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isLive ? "LIVE" : "HIDDEN",
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isLive ? AppColors.success : AppColors.error),
      ),
    );
  }
}