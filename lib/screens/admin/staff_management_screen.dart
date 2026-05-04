import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/app_theme.dart';

class StaffManagementScreen extends StatefulWidget {
  const StaffManagementScreen({super.key});

  @override
  State<StaffManagementScreen> createState() => _StaffManagementScreenState();
}

class _StaffManagementScreenState extends State<StaffManagementScreen> {
  final usersRef = FirebaseFirestore.instance.collection('users');
  final FirebaseAuth auth = FirebaseAuth.instance;

  String searchText = "";
  String selectedFilter = "all";

  Color getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case "admin": return const Color(0xFF8D6E63);
      case "manager": return const Color(0xFF795548);
      case "chef": return AppColors.accent;
      case "staff": return const Color(0xFFA1887F);
      default: return AppColors.textHint;
    }
  }

  void showAddStaffSheet() {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    String selectedRole = "staff";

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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(10)))),
              const SizedBox(height: 20),
              Text("Add Staff Member", style: AppText.titleLarge),
              const SizedBox(height: 20),
              TextField(controller: nameController, decoration: const InputDecoration(labelText: "Full Name", prefixIcon: Icon(Icons.person_outline))),
              const SizedBox(height: 15),
              TextField(controller: emailController, decoration: const InputDecoration(labelText: "Email Address", prefixIcon: Icon(Icons.alternate_email))),
              const SizedBox(height: 15),
              TextField(controller: passwordController, obscureText: true, decoration: const InputDecoration(labelText: "Password", prefixIcon: Icon(Icons.lock_outline))),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: selectedRole,
                decoration: const InputDecoration(labelText: "Assigned Role", prefixIcon: Icon(Icons.badge_outlined)),
                items: const [
                  DropdownMenuItem(value: "staff", child: Text("Staff")),
                  DropdownMenuItem(value: "chef", child: Text("Chef")),
                  DropdownMenuItem(value: "manager", child: Text("Manager")),
                ],
                onChanged: (value) => setState(() => selectedRole = value!),
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: () async {
                  if (nameController.text.isEmpty || emailController.text.isEmpty || passwordController.text.isEmpty) return;
                  await createUser(nameController.text.trim(), emailController.text.trim(), passwordController.text.trim(), selectedRole);
                  if (!mounted) return;
                  Navigator.pop(context);
                },
                child: const Text("Create Account"),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> createUser(String name, String email, String password, String role) async {
    try {
      UserCredential cred = await auth.createUserWithEmailAndPassword(email: email, password: password);
      await usersRef.doc(cred.user!.uid).set({
        "uid": cred.user!.uid,
        "name": name,
        "email": email,
        "role": role,
        "isActive": true,
        "createdAt": FieldValue.serverTimestamp(),
      });
      _showMessage("Staff account created successfully!");
    } catch (e) {
      _showMessage(e.toString());
    }
  }

  void deleteUser(String uid, String name) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Remove Staff?", style: AppText.titleLarge),
        content: Text("Are you sure you want to remove $name?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              usersRef.doc(uid).delete();
              Navigator.pop(context);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: showAddStaffSheet,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text("Add Member"),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(25, 30, 25, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(Icons.arrow_back_ios, size: 20)
                      ),
                      const SizedBox(width: 10),
                      const Text("Staff Directory", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary)),
                    ],
                  ),
                  Container(width: 45, height: 3, color: AppColors.primary, margin: const EdgeInsets.only(top: 4, left: 30)),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                children: [
                  TextField(
                    onChanged: (v) => setState(() => searchText = v.toLowerCase()),
                    decoration: const InputDecoration(
                      hintText: "Search by name...",
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: 15),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ["all", "admin", "manager", "chef", "staff"].map((role) {
                        bool isSelected = selectedFilter == role;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(role.toUpperCase(),
                                style: TextStyle(
                                    fontSize: 10,
                                    color: isSelected ? Colors.white : AppColors.primary,
                                    fontWeight: FontWeight.bold
                                )),
                            selected: isSelected,
                            onSelected: (val) => setState(() => selectedFilter = role),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: usersRef.snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                  var docs = snapshot.data!.docs.where((doc) {
                    var data = doc.data() as Map<String, dynamic>;
                    String name = data['name']?.toLowerCase() ?? "";
                    String role = data['role'] ?? "";
                    bool matchesSearch = name.contains(searchText);
                    bool matchesFilter = selectedFilter == "all" || role == selectedFilter;
                    return matchesSearch && matchesFilter;
                  }).toList();

                  if (docs.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.people_outline, size: 80, color: AppColors.primary.withOpacity(0.1)), const Text("No members found", style: TextStyle(color: Colors.grey))]));

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      var data = docs[index].data() as Map<String, dynamic>;
                      String role = data['role'] ?? "staff";

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppDim.cardRadius),
                          boxShadow: appCardShadow,
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: CircleAvatar(
                            radius: 28,
                            backgroundColor: getRoleColor(role).withOpacity(0.1),
                            child: Text(data['name'][0].toUpperCase(), style: TextStyle(color: getRoleColor(role), fontWeight: FontWeight.bold, fontSize: 20)),
                          ),
                          title: Text(data['name'], style: AppText.labelLarge),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(data['email'], style: AppText.labelSmall),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(color: getRoleColor(role).withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
                                child: Text(role.toUpperCase(), style: TextStyle(fontSize: 10, color: getRoleColor(role), fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.remove_circle_outline, color: AppColors.error, size: 22),
                            onPressed: () => deleteUser(docs[index].id, data['name']),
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
      ),
    );
  }
}