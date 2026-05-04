import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_components.dart';

class CategoryManagementScreen extends StatefulWidget {
  const CategoryManagementScreen({super.key});

  @override
  State<CategoryManagementScreen> createState() => _CategoryManagementScreenState();
}

class _CategoryManagementScreenState extends State<CategoryManagementScreen> {
  final CollectionReference categories = FirebaseFirestore.instance.collection('categories');
  String searchQuery = "";
  final TextEditingController searchController = TextEditingController();

  void showCategoryDialog({String? existingId, String? existingName}) {
    TextEditingController controller = TextEditingController(text: existingName);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20, right: 20, top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(10)))),
            const SizedBox(height: 20),
            Text(
              existingId == null ? "Add New Category" : "Rename Category",
              style: AppText.titleLarge,
            ),
            const SizedBox(height: 15),
            TextField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(
                hintText: "e.g. Beverages",
                prefixIcon: const Icon(Icons.category_rounded),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                if (controller.text.isEmpty) return;
                if (existingId == null) {
                  await categories.add({
                    'name': controller.text.trim(),
                    'isActive': true,
                    'createdAt': FieldValue.serverTimestamp()
                  });
                } else {
                  await categories.doc(existingId).update({'name': controller.text.trim()});
                }
                if (!mounted) return;
                Navigator.pop(context);
              },
              child: Text(existingId == null ? "Create Category" : "Update Name"),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(String docId, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Delete Category?", style: AppText.titleLarge),
        content: Text("Are you sure you want to remove '$name'?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, minimumSize: const Size(100, 45)),
            onPressed: () {
              categories.doc(docId).delete();
              Navigator.pop(context);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Categories")),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showCategoryDialog(),
        icon: const Icon(Icons.add),
        label: const Text("New Category"),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppDim.page),
            child: TextField(
              controller: searchController,
              onChanged: (val) => setState(() => searchQuery = val.toLowerCase()),
              decoration: const InputDecoration(
                hintText: "Search categories...",
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: categories.orderBy('name').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                var docs = snapshot.data!.docs.where((doc) {
                  return doc['name'].toString().toLowerCase().contains(searchQuery);
                }).toList();

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: AppDim.page),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    var doc = docs[index];
                    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
                    bool isActive = data['isActive'] ?? true;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppDim.cardRadius),
                        boxShadow: appCardShadow,
                      ),
                      child: ListTile(
                        onTap: () => showCategoryDialog(existingId: doc.id, existingName: data['name']),
                        leading: CircleAvatar(
                          backgroundColor: isActive ? AppColors.primaryLight : AppColors.background,
                          child: Icon(Icons.restaurant_menu, color: isActive ? AppColors.primary : AppColors.textHint, size: 20),
                        ),
                        title: Text(data['name'], style: AppText.labelLarge.copyWith(color: isActive ? AppColors.textPrimary : AppColors.textHint)),
                        subtitle: Text(isActive ? "Active Category" : "Hidden", style: AppText.labelSmall),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Switch(
                              value: isActive,
                              onChanged: (val) => categories.doc(doc.id).update({'isActive': val}),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: AppColors.error),
                              onPressed: () => _confirmDelete(doc.id, data['name']),
                            ),
                          ],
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
}