import 'package:flutter/material.dart';
import 'package:food_delivery/screens/address/address_list_screen.dart';
import 'package:food_delivery/screens/utils/storage_helper.dart';
import '../../services/profile_service.dart';


import '../auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<Map<String, dynamic>> profileFuture;

  @override
  void initState() {
    super.initState();
    profileFuture = ProfileService.getProfile();
  }


  Future<void> logout() async {
    await StorageHelper.clearToken();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  void openEditProfile(Map<String, dynamic> user) {
    final nameController = TextEditingController(text: user['name'] ?? '');
    final phoneController = TextEditingController(text: user['phone'] ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(labelText: 'Phone'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await ProfileService.updateProfile(
                name: nameController.text,
                phone: phoneController.text,
              );

              if (!mounted) return;

              Navigator.pop(context);

              setState(() {
                profileFuture = ProfileService.getProfile();
              });
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Widget infoTile(IconData icon, String title, String subtitle) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Colors.deepPurple),
        title: Text(title),
        subtitle: Text(subtitle),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F4FA),
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          final user = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const CircleAvatar(
                radius: 45,
                backgroundColor: Colors.deepPurple,
                child: Icon(Icons.person, size: 50, color: Colors.white),
              ),
              const SizedBox(height: 20),

              infoTile(Icons.badge, 'User ID', user['id'].toString()),
              infoTile(Icons.person, 'Name', user['name'] ?? ''),
              infoTile(Icons.email, 'Email', user['email'] ?? ''),
              infoTile(Icons.phone, 'Phone', user['phone'] ?? ''),
              infoTile(Icons.verified_user, 'Role', user['role'] ?? ''),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: () => openEditProfile(user),
                icon: const Icon(Icons.edit),
                label: const Text('Edit Profile'),
              ),

              const SizedBox(height: 10),

              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddressListScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.location_on),
                label: const Text('My Addresses'),
              ),

              const SizedBox(height: 10),

              ElevatedButton.icon(
                onPressed: logout,
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
              ),
            ],
          );
        },
      ),
    );
  }
}